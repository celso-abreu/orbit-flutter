import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'models/conversation.dart';
import 'models/google_connector.dart';
import 'orbit_apple_tokens.dart';
import 'services/conversation_store.dart';
import 'services/orbit_auth_service.dart';
import 'ui/components/orbit_account_menu.dart';
import 'ui/components/orbit_animated_size.dart';
import 'ui/components/orbit_composer.dart';
import 'ui/components/orbit_mark.dart';
import 'ui/components/orbit_starter_list.dart';
import 'ui/components/orbit_status.dart';
import 'ui/navigation/orbit_page.dart';
import 'ui/screens/archive/orbit_archive_page.dart';
import 'ui/screens/connectors/orbit_connectors_page.dart';
import 'ui/screens/home/orbit_conversation_view.dart';
import 'ui/screens/home/orbit_welcome.dart';
import 'ui/screens/shell/orbit_rail.dart';
import 'ui/screens/shell/orbit_sidebar.dart';
import 'ui/theme/orbit_theme.dart';

export 'ui/navigation/orbit_page.dart' show OrbitPage;
export 'ui/screens/shell/orbit_sidebar.dart' show OrbitSidebar;


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final authService = await createOrbitAuthService();
  runApp(
    OrbitApp(
      store: SharedPreferencesConversationStore(),
      authService: authService,
      storeForUser: (user) =>
          SharedPreferencesConversationStore(userId: user?.uid),
    ),
  );
}

class OrbitApp extends StatelessWidget {
  const OrbitApp({
    super.key,
    required this.store,
    this.authService,
    this.storeForUser,
  });

  final ConversationStore store;
  final OrbitAuthService? authService;
  final ConversationStore Function(OrbitAuthUser? user)? storeForUser;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Orbit',
      debugShowCheckedModeBanner: false,
      // Só tema escuro por enquanto; OrbitColors já comporta um claro.
      theme: buildOrbitTheme(),
      home: authService == null
          ? OrbitShell(store: store)
          : _OrbitAuthGate(
              store: store,
              authService: authService!,
              storeForUser: storeForUser,
            ),
    );
  }
}

class _OrbitAuthGate extends StatefulWidget {
  const _OrbitAuthGate({
    required this.store,
    required this.authService,
    this.storeForUser,
  });

  final ConversationStore store;
  final OrbitAuthService authService;
  final ConversationStore Function(OrbitAuthUser? user)? storeForUser;

  @override
  State<_OrbitAuthGate> createState() => _OrbitAuthGateState();
}

class _OrbitAuthGateState extends State<_OrbitAuthGate> {
  late final Stream<OrbitAuthUser?> _authStateChanges;
  bool _guestMode = false;

  @override
  void initState() {
    super.initState();
    _authStateChanges = widget.authService.authStateChanges;
  }

  ConversationStore _storeForUser(OrbitAuthUser? user) {
    return widget.storeForUser?.call(user) ?? widget.store;
  }

  Widget _workspace(OrbitAuthUser? user) => OrbitShell(
        key: ValueKey<String>(user?.uid ?? 'guest'),
        store: _storeForUser(user),
        authService: widget.authService,
        authUser: user,
        isGuest: user == null,
      );

  @override
  Widget build(BuildContext context) => StreamBuilder<OrbitAuthUser?>(
        stream: _authStateChanges,
        builder: (context, snapshot) {
          if (!_guestMode &&
              snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasError) {
            return const _AuthLoadingScreen();
          }
          final user = snapshot.hasError ? null : snapshot.data;
          if (user != null) return _workspace(user);
          if (_guestMode) return _workspace(null);
          return _GoogleSignInScreen(
            authService: widget.authService,
            sessionError: snapshot.hasError
                ? 'Não foi possível verificar a sessão. Tente entrar novamente.'
                : null,
            onContinueAsGuest: !kReleaseMode
                ? () => setState(() => _guestMode = true)
                : null,
          );
        },
      );
}

class _AuthLoadingScreen extends StatelessWidget {
  const _AuthLoadingScreen();

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Semantics(
            liveRegion: true,
            label: 'Verificando sessão',
            child: const CircularProgressIndicator(),
          ),
        ),
      );
}

class _GoogleSignInScreen extends StatefulWidget {
  const _GoogleSignInScreen({
    required this.authService,
    required this.onContinueAsGuest,
    this.sessionError,
  });

  final OrbitAuthService authService;
  final VoidCallback? onContinueAsGuest;
  final String? sessionError;

  @override
  State<_GoogleSignInScreen> createState() => _GoogleSignInScreenState();
}

class _GoogleSignInScreenState extends State<_GoogleSignInScreen> {
  bool _isSigningIn = false;
  String? _errorMessage;

  Future<void> _signIn() async {
    if (_isSigningIn || widget.authService.signInUnavailableReason != null) {
      return;
    }
    setState(() {
      _isSigningIn = true;
      _errorMessage = null;
    });
    try {
      await widget.authService.signInWithGoogle();
    } catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = _loginErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isSigningIn = false);
    }
  }

  /// Retorna `null` quando a pessoa cancelou o login: cancelar não é erro.
  String? _loginErrorMessage(Object error) {
    if (error is OrbitAuthException) return error.message;
    if (error is GoogleSignInException) return googleSignInErrorMessage(error);
    if (error is PlatformException) {
      return error.message ?? 'Erro na autenticação Google: ${error.code}';
    }
    return 'Não foi possível entrar com Google. Tente novamente.';
  }

  @override
  Widget build(BuildContext context) {
    final unavailableReason = widget.authService.signInUnavailableReason;
    final message = _errorMessage ?? widget.sessionError;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(OrbitAppleTokens.screenMargin),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight > 40
                    ? constraints.maxHeight - 40
                    : 0.0,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const ExcludeSemantics(
                        child: Icon(
                          Icons.blur_circular,
                          color: OrbitAppleTokens.primaryLabel,
                          size: 44,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Semantics(
                        header: true,
                        child: Text(
                          'Entrar no Orbit',
                          textAlign: TextAlign.center,
                          style: OrbitAppleTokens.largeTitle,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Continue com sua conta Google. No primeiro acesso, '
                        'sua conta Orbit será criada automaticamente.',
                        textAlign: TextAlign.center,
                        style: OrbitAppleTokens.secondaryBody,
                      ),
                      const SizedBox(height: 28),
                      FilledButton.icon(
                        key: const Key('google-sign-in-button'),
                        onPressed: _isSigningIn || unavailableReason != null
                            ? null
                            : _signIn,
                        icon: _isSigningIn
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: OrbitAppleTokens.pageBackground,
                                ),
                              )
                            : const Icon(Icons.account_circle_outlined),
                        label: Text(
                          _isSigningIn
                              ? 'Conectando…'
                              : 'Continuar com Google',
                        ),
                      ),
                      if (unavailableReason != null) ...[
                        const SizedBox(height: 16),
                        _AuthMessage(unavailableReason),
                      ],
                      if (message != null) ...[
                        const SizedBox(height: 12),
                        _AuthMessage(message, isError: true),
                      ],
                      const SizedBox(height: 16),
                      Text(
                        'As permissões de Drive, Gmail e outros serviços são '
                        'solicitadas separadamente, somente quando você conectar cada serviço.',
                        textAlign: TextAlign.center,
                        style: OrbitAppleTokens.footnote,
                      ),
                      if (widget.onContinueAsGuest != null) ...[
                        const SizedBox(height: 20),
                        TextButton(
                          key: const Key('continue-as-guest-button'),
                          onPressed: widget.onContinueAsGuest,
                          child: const Text('Continuar como convidado'),
                        ),
                        Text(
                          'Acesso de convidado disponível durante o desenvolvimento.',
                          textAlign: TextAlign.center,
                          style: OrbitAppleTokens.caption,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthMessage extends StatelessWidget {
  const _AuthMessage(this.message, {this.isError = false});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) => Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: OrbitAppleTokens.groupedSurface,
            borderRadius: BorderRadius.circular(OrbitAppleTokens.controlRadius),
            border: Border.all(color: OrbitAppleTokens.separatorFor(context)),
          ),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: OrbitAppleTokens.subhead.copyWith(
              color: isError
                  ? OrbitAppleTokens.destructive
                  : OrbitAppleTokens.secondaryLabel,
            ),
          ),
        ),
      );
}


class _NavigationSnapshot {
  const _NavigationSnapshot({
    required this.page,
    required this.selectedConversationId,
  });

  final OrbitPage page;
  final String? selectedConversationId;
}

class OrbitShell extends StatefulWidget {
  const OrbitShell({
    super.key,
    required this.store,
    this.authService,
    this.authUser,
    this.isGuest = false,
  });

  final ConversationStore store;
  final OrbitAuthService? authService;
  final OrbitAuthUser? authUser;
  final bool isGuest;

  @override
  State<OrbitShell> createState() => _OrbitShellState();
}

class _OrbitShellState extends State<OrbitShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _composerController = TextEditingController();
  final _composerFocusNode = FocusNode();
  final List<String> _pendingAttachments = [];
  List<Conversation> _conversations = [];
  late Future<void> _ready;
  OrbitPage _page = OrbitPage.home;
  String? _selectedConversationId;
  final List<_NavigationSnapshot> _navigationHistory = [];
  bool _sidebarVisible = true;
  bool _isGenerating = false;
  bool _isAnonymousChat = false;
  int _generationToken = 0;
  String? _activeTurnId;
  GoogleSignInAccount? _googleAccount;
  final Set<String> _connectedGoogleServices = {};
  String? _connectingGoogleService;
  bool _isOrbitAuthActionRunning = false;

  @override
  void initState() {
    super.initState();
    _googleAccount = widget.authService?.googleSignIn?.currentAccount;
    _ready = _loadConversations();
  }

  @override
  void dispose() {
    _composerController.dispose();
    _composerFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadConversations() async {
    _conversations = await widget.store.load();
  }

  Conversation? get _selectedConversation {
    final id = _selectedConversationId;
    if (id == null) return null;
    for (final conversation in _conversations) {
      if (conversation.id == id && !conversation.isArchived) return conversation;
    }
    return null;
  }

  Future<void> _saveHistory() async {
    try {
      final persistent =
          _conversations.where((c) => !c.id.startsWith('anon-')).toList();
      await widget.store.save(persistent);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Não foi possível salvar o histórico neste aparelho. '
            'A conversa continua aberta; tente de novo em instantes.',
          ),
        ),
      );
    }
  }

  _NavigationSnapshot get _currentNavigationSnapshot => _NavigationSnapshot(
        page: _page,
        selectedConversationId: _selectedConversationId,
      );

  void _rememberCurrentScreen() {
    final snapshot = _currentNavigationSnapshot;
    if (_navigationHistory.isNotEmpty) {
      final last = _navigationHistory.last;
      if (last.page == snapshot.page &&
          last.selectedConversationId == snapshot.selectedConversationId) {
        return;
      }
    }
    _navigationHistory.add(snapshot);
  }

  void _newChat() {
    final alreadyOnNewChat =
        _page == OrbitPage.home && _selectedConversationId == null;
    if (!alreadyOnNewChat) _rememberCurrentScreen();
    setState(() {
      _page = OrbitPage.home;
      _selectedConversationId = null;
      _pendingAttachments.clear();
      _composerController.clear();
    });
  }

  void _selectConversation(Conversation conversation) {
    if (_page == OrbitPage.home && _selectedConversationId == conversation.id) return;
    _composerFocusNode.unfocus();
    _rememberCurrentScreen();
    setState(() {
      _page = OrbitPage.home;
      _selectedConversationId = conversation.id;
    });
  }

  void _selectPage(OrbitPage page) {
    if (_page == page) return;
    _composerFocusNode.unfocus();
    _rememberCurrentScreen();
    setState(() => _page = page);
  }

  void _goBackOrHome() {
    if (_navigationHistory.isNotEmpty) {
      final previous = _navigationHistory.removeLast();
      setState(() {
        _page = previous.page;
        _selectedConversationId = previous.selectedConversationId;
      });
      return;
    }
    setState(() {
      _page = OrbitPage.home;
      _selectedConversationId = null;
    });
  }

  void _handleSystemBack() {
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      _scaffoldKey.currentState?.closeDrawer();
      return;
    }

    if (_composerFocusNode.hasFocus) {
      _composerFocusNode.unfocus();
      return;
    }

    if (_navigationHistory.isNotEmpty ||
        _page != OrbitPage.home ||
        _selectedConversationId != null) {
      _goBackOrHome();
      return;
    }
    unawaited(SystemNavigator.pop());
  }

  /// Ponto de partida: só preenche o composer e coloca o cursor no fim.
  void _applyStarter(OrbitStarter starter) {
    _composerController.value = TextEditingValue(
      text: starter.prompt,
      selection: TextSelection.collapsed(offset: starter.prompt.length),
    );
    _composerFocusNode.requestFocus();
  }

  void _toggleAnonymous() =>
      setState(() => _isAnonymousChat = !_isAnonymousChat);

  void _upsertConversation(Conversation updated) {
    final index = _conversations.indexWhere((item) => item.id == updated.id);
    if (index == -1) {
      _conversations = [updated, ..._conversations];
    } else {
      final copy = List<Conversation>.of(_conversations);
      copy[index] = updated;
      _conversations = copy;
    }
  }

  Future<void> _sendMessage() async {
    final prompt = _composerController.text.trim();
    if ((prompt.isEmpty && _pendingAttachments.isEmpty) || _isGenerating) return;

    final now = DateTime.now();
    final existing = _selectedConversation;
    final isAnon = _isAnonymousChat && existing == null;
    final conversation = existing ??
        Conversation(
          id: isAnon
              ? 'anon-${now.microsecondsSinceEpoch}'
              : now.microsecondsSinceEpoch.toString(),
          title: Conversation.titleFor(prompt, _pendingAttachments.length),
          createdAt: now,
          updatedAt: now,
          turns: const [],
        );
    final turn = ChatTurn(
      id: '${now.microsecondsSinceEpoch}-turn',
      prompt: prompt,
      response: '',
      createdAt: now,
      attachments: List<String>.of(_pendingAttachments),
    );
    final updated = conversation.copyWith(
      updatedAt: now,
      turns: [...conversation.turns, turn],
    );
    final token = ++_generationToken;
    if (existing == null) _rememberCurrentScreen();

    final isAnonymous = updated.id.startsWith('anon-');

    setState(() {
      _upsertConversation(updated);
      _selectedConversationId = updated.id;
      _page = OrbitPage.home;
      _pendingAttachments.clear();
      _composerController.clear();
      _isGenerating = true;
      _activeTurnId = turn.id;
    });
    if (!isAnonymous) {
      await _saveHistory();
    }

    final summary = prompt.isEmpty
        ? '${turn.attachments.length} arquivo(s) anexado(s)'
        : prompt.length > 160
            ? '${prompt.substring(0, 160)}…'
            : prompt;
    final response =
        'Entendi o pedido sobre “$summary”. Esta é uma resposta progressiva de demonstração do Orbit. O histórico foi salvo localmente e a interface está pronta para receber uma integração real de inteligência artificial.';
    final words = response.split(' ');
    final generated = StringBuffer();
    final responseDelay = OrbitAppleTokens.motionDuration(
      context,
      const Duration(milliseconds: 24),
    );

    for (final word in words) {
      if (!mounted || token != _generationToken) return;
      if (generated.length > 0) generated.write(' ');
      generated.write(word);
      await Future<void>.delayed(responseDelay);
      if (!mounted || token != _generationToken) return;
      _replaceTurnResponse(updated.id, turn.id, generated.toString());
    }

    if (!mounted || token != _generationToken) return;
    setState(() {
      _isGenerating = false;
      _activeTurnId = null;
    });
    if (!isAnonymous) {
      await _saveHistory();
    }
  }

  void _replaceTurnResponse(String conversationId, String turnId, String text) {
    final index = _conversations.indexWhere((item) => item.id == conversationId);
    if (index == -1) return;
    final conversation = _conversations[index];
    final turns = conversation.turns.map((turn) {
      return turn.id == turnId ? turn.copyWith(response: text) : turn;
    }).toList();
    setState(() {
      _upsertConversation(conversation.copyWith(turns: turns));
    });
  }

  Future<void> _stopGeneration() async {
    if (!_isGenerating) return;
    ++_generationToken;
    setState(() {
      _isGenerating = false;
      _activeTurnId = null;
    });
    await _saveHistory();
  }

  void _showGoogleUnavailable() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'A conexão com serviços Google ainda não está disponível neste '
          'aparelho.',
        ),
      ),
    );
  }

  Future<void> _connectGoogleService(GoogleConnector connector) async {
    if (_connectingGoogleService != null) return;
    final googleSignIn = widget.authService?.googleSignIn;
    if (googleSignIn == null) {
      _showGoogleUnavailable();
      return;
    }
    final unavailableReason = googleSignIn.unavailableReason;
    if (unavailableReason != null) {
      // O motivo é técnico (configuração do OAuth); vai só para o log.
      debugPrint('Google indisponível: $unavailableReason');
      _showGoogleUnavailable();
      return;
    }

    setState(() => _connectingGoogleService = connector.id);
    try {
      final account = _googleAccount ?? await googleSignIn.authenticate();
      await googleSignIn.authorizeScopes(account, connector.scopes);
      if (!mounted) return;
      setState(() {
        _googleAccount = account;
        _connectedGoogleServices.add(connector.id);
      });
    } on GoogleSignInException catch (error) {
      if (!mounted) return;
      final message = googleSignInErrorMessage(error);
      if (message == null) return; // Consentimento cancelado: não é erro.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Não foi possível conectar ${connector.name}. $message'),
        ),
      );
    } catch (error) {
      // PlatformException e demais falhas: detalhe técnico só no log.
      debugPrint('Falha ao conectar ${connector.id}: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Não foi possível conectar ${connector.name}. '
            'Verifique sua conexão com a internet e tente novamente.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _connectingGoogleService = null);
    }
  }

  Future<void> _disconnectGoogle() async {
    if (_connectingGoogleService != null) return;
    final googleSignIn = widget.authService?.googleSignIn;
    if (googleSignIn == null) return;
    try {
      await googleSignIn.disconnect();
      if (!mounted) return;
      setState(() {
        _googleAccount = null;
        _connectedGoogleServices.clear();
      });
    } on GoogleSignInException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Não foi possível desconectar a conta Google. '
            '${googleSignInErrorMessage(error) ?? ''}',
          ),
        ),
      );
    } catch (error) {
      debugPrint('Falha ao desconectar Google: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Não foi possível desconectar a conta Google. '
            'Verifique sua conexão e tente novamente.',
          ),
        ),
      );
    }
  }

  Future<void> _signInToOrbit() async {
    final authService = widget.authService;
    if (authService == null || _isOrbitAuthActionRunning) return;
    setState(() => _isOrbitAuthActionRunning = true);
    try {
      await authService.signInWithGoogle();
    } catch (error) {
      if (!mounted) return;
      final message = error is OrbitAuthException
          ? error.message
          : 'Não foi possível entrar com Google. Tente novamente.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _isOrbitAuthActionRunning = false);
    }
  }

  Future<void> _signOutOfOrbit() async {
    final authService = widget.authService;
    if (authService == null || _isOrbitAuthActionRunning) return;
    setState(() => _isOrbitAuthActionRunning = true);
    try {
      await authService.signOut();
    } catch (error) {
      debugPrint('Falha ao sair da conta: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível sair da conta. Tente novamente.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _isOrbitAuthActionRunning = false);
    }
  }

  Future<void> _renameConversation(Conversation conversation) async {
    final controller = TextEditingController(text: conversation.title);
    final title = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Renomear conversa'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 60,
          decoration: const InputDecoration(labelText: 'Nome da conversa'),
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    controller.dispose();
    final cleanTitle = title?.trim();
    if (cleanTitle == null || cleanTitle.isEmpty || !mounted) return;
    final uniqueTitle = _uniqueTitle(cleanTitle, conversation.id);
    final updated = conversation.copyWith(
      title: uniqueTitle,
      updatedAt: DateTime.now(),
    );
    setState(() => _upsertConversation(updated));
    await _saveHistory();
  }

  String _uniqueTitle(String requested, String currentId) {
    final normalized = requested.toLowerCase();
    final exists = _conversations.any((item) =>
        item.id != currentId && item.title.trim().toLowerCase() == normalized);
    if (!exists) return requested;
    var suffix = 2;
    while (_conversations.any((item) =>
        item.id != currentId &&
        item.title.trim().toLowerCase() == '$normalized ($suffix)')) {
      suffix++;
    }
    return '$requested ($suffix)';
  }

  Future<void> _archiveConversation(Conversation conversation) async {
    setState(() {
      _upsertConversation(conversation.copyWith(isArchived: true));
      if (_selectedConversationId == conversation.id) {
        _selectedConversationId = null;
        _page = OrbitPage.home;
      }
    });
    _showUndoableSnackBar(
      'Conversa arquivada.',
      actionLabel: 'Desfazer',
      onAction: () => unawaited(_setArchived(conversation.id, false)),
    );
    await _saveHistory();
  }

  /// Restaurar não tira a pessoa de Arquivadas (ela pode restaurar várias);
  /// o snackbar oferece abrir a conversa restaurada.
  Future<void> _restoreConversation(Conversation conversation) async {
    await _setArchived(conversation.id, false);
    if (!mounted) return;
    _showUndoableSnackBar(
      'Conversa restaurada.',
      actionLabel: 'Abrir',
      onAction: () {
        final restored = _conversations
            .where((item) => item.id == conversation.id && !item.isArchived);
        if (restored.isNotEmpty) _selectConversation(restored.first);
      },
    );
  }

  Future<void> _restoreAndOpen(Conversation conversation) async {
    await _setArchived(conversation.id, false);
    if (!mounted) return;
    final restored =
        _conversations.where((item) => item.id == conversation.id);
    if (restored.isNotEmpty) _selectConversation(restored.first);
  }

  Future<void> _setArchived(String id, bool archived) async {
    final index = _conversations.indexWhere((item) => item.id == id);
    if (index == -1 || !mounted) return;
    setState(() {
      _upsertConversation(_conversations[index].copyWith(isArchived: archived));
    });
    await _saveHistory();
  }

  void _showUndoableSnackBar(
    String message, {
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(label: actionLabel, onPressed: onAction),
        ),
      );
  }

  Future<void> _deleteConversation(Conversation conversation) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir conversa?'),
        content: Text(
          '“${conversation.title}” será removida deste aparelho. '
          'Não é possível desfazer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: OrbitColors.of(context).danger,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _conversations.removeWhere((item) => item.id == conversation.id);
      if (_selectedConversationId == conversation.id) {
        _selectedConversationId = null;
        _page = OrbitPage.home;
      }
    });
    await _saveHistory();
  }

  void _handleConversationAction(Conversation conversation, String action) {
    switch (action) {
      case 'rename':
        unawaited(_renameConversation(conversation));
        return;
      case 'archive':
        unawaited(_archiveConversation(conversation));
        return;
      case 'restore':
        unawaited(_restoreConversation(conversation));
        return;
      case 'delete':
        unawaited(_deleteConversation(conversation));
        return;
    }
  }

  Widget _loadingView() => Semantics(
        liveRegion: true,
        label: 'Carregando histórico',
        child: const Center(child: OrbitActivity(size: 28)),
      );

  Widget _errorView(Object error) {
    final colors = OrbitColors.of(context);
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 440),
        margin: const EdgeInsets.all(OrbitSpace.xxl),
        padding: const EdgeInsets.all(OrbitSpace.xxl),
        decoration: BoxDecoration(
          color: colors.surfaceRaised,
          borderRadius: BorderRadius.circular(OrbitRadius.lg),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Icon(Icons.error_outline, size: 28, color: colors.danger),
            ),
            const SizedBox(height: OrbitSpace.lg),
            Semantics(
              header: true,
              child: Text(
                'Não foi possível abrir o histórico local.',
                style: OrbitType.title.copyWith(color: colors.contentPrimary),
              ),
            ),
            const SizedBox(height: OrbitSpace.sm),
            Text(
              'Os dados das conversas neste aparelho não puderam ser lidos. '
              'Nada foi apagado. Tente novamente; se o problema continuar, '
              'reinicie o app.',
              style: OrbitType.body.copyWith(color: colors.contentSecondary),
            ),
            const SizedBox(height: OrbitSpace.xl),
            FilledButton(
              onPressed: () => setState(() => _ready = _loadConversations()),
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _conversationActions(Conversation conversation) {
    return PopupMenuButton<String>(
      tooltip: 'Ações da conversa',
      icon: const Icon(Icons.more_horiz),
      onSelected: (action) => _handleConversationAction(conversation, action),
      itemBuilder: (context) => orbitConversationMenu,
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final windowClass = OrbitBreakpoints.classify(width);
    final isCompact = windowClass == OrbitWindowClass.compact;
    final isDesktop = windowClass == OrbitWindowClass.expanded;
    // Celular: gaveta. Tablet: rail + gaveta. Desktop: painel fixo, que
    // recolhe para o rail.
    final showSidebarPanel = isDesktop && _sidebarVisible;
    final showRail = windowClass == OrbitWindowClass.medium ||
        (isDesktop && !_sidebarVisible);
    final usesDrawer = !isDesktop;

    return FutureBuilder<void>(
      future: _ready,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(body: _errorView(snapshot.error!));
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(body: _loadingView());
        }

        // Calculado aqui dentro: quando o histórico termina de carregar, só o
        // builder do FutureBuilder roda de novo. Fora dele, as listas ficavam
        // vazias até a próxima interação.
        final selected = _selectedConversation;
        final activeConversations = _conversations
            .where((item) => !item.isArchived && !item.id.startsWith('anon-'))
            .toList()
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        final archivedConversations = _conversations
            .where((item) => item.isArchived && !item.id.startsWith('anon-'))
            .toList()
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

        final isWorkspaceScreen = _page == OrbitPage.home;
        final showComposer = isWorkspaceScreen;
        final isNewChat = isWorkspaceScreen && selected == null;
        // O modo anônimo vale para conversas novas; uma conversa salva aberta
        // pela barra lateral continua salva.
        final anonymousContext = isWorkspaceScreen &&
            ((selected == null && _isAnonymousChat) ||
                (selected?.id.startsWith('anon-') ?? false));
        final largeText = OrbitType.usesLargeText(context);

        // A conta mora em um lugar só (auditoria N2): rodapé da barra lateral
        // ou base do rail.
        final user = widget.authUser;
        final accountLabel = user?.email ??
            user?.displayName ??
            (widget.isGuest
                ? 'Convidado'
                : widget.authService == null
                    ? 'Demonstração local'
                    : 'Conta Orbit');
        Widget account({required bool compact}) {
          if (widget.authService == null) {
            return compact
                ? const SizedBox.shrink()
                : OrbitSidebarStaticFooter(label: accountLabel);
          }
          return OrbitAccountMenu(
            label: accountLabel,
            signedIn: user != null,
            onSignIn: _signInToOrbit,
            onSignOut: _signOutOfOrbit,
            compact: compact,
          );
        }

        final sidebar = OrbitSidebar(
          conversations: activeConversations,
          selectedConversationId: _selectedConversationId,
          page: _page,
          onNewChat: _newChat,
          onSelectConversation: _selectConversation,
          onSelectPage: _selectPage,
          onConversationAction: _handleConversationAction,
          footer: account(compact: false),
        );
        final pageTitle = switch (_page) {
          OrbitPage.connectors => 'Conectores',
          OrbitPage.archives => 'Arquivadas',
          OrbitPage.home => selected?.title,
        };

        final composer = SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: OrbitSize.composerMax,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  OrbitSpace.md,
                  OrbitSpace.xs,
                  OrbitSpace.md,
                  OrbitSpace.md,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OrbitAnimatedSize(
                      duration: OrbitMotion.of(context, OrbitMotion.base),
                      curve: OrbitMotion.emphasized,
                      child: anonymousContext
                          ? const OrbitAnonymousBanner()
                          : const SizedBox(width: double.infinity),
                    ),
                    OrbitComposer(
                      controller: _composerController,
                      focusNode: _composerFocusNode,
                      attachments: _pendingAttachments,
                      isGenerating: _isGenerating,
                      anonymous: anonymousContext,
                      onAttach: _attachFiles,
                      onOpenConnectors: () =>
                          _selectPage(OrbitPage.connectors),
                      onRemoveAttachment: (name) => setState(
                        () => _pendingAttachments.remove(name),
                      ),
                      onSend: _sendMessage,
                      onStop: _stopGeneration,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        final content = Column(
          children: [
            if (!isCompact)
              _WorkspaceHeader(
                title: pageTitle ?? '',
                conversation: selected,
                isWorkspaceScreen: isWorkspaceScreen,
                showSidebarToggle: showSidebarPanel,
                isAnonymousChat: _isAnonymousChat,
                onToggleSidebar: () =>
                    setState(() => _sidebarVisible = !_sidebarVisible),
                onToggleAnonymous: _toggleAnonymous,
                onBack: _goBackOrHome,
                onConversationAction: _handleConversationAction,
              ),
            Expanded(
              child: AnimatedSwitcher(
                duration: OrbitMotion.of(context, OrbitMotion.base),
                switchInCurve: OrbitMotion.emphasized,
                switchOutCurve: OrbitMotion.emphasized,
                layoutBuilder: (current, previous) => Stack(
                  fit: StackFit.expand,
                  children: [
                    ...previous,
                    if (current != null) current,
                  ],
                ),
                child: KeyedSubtree(
                  key: ValueKey(
                    '${_page.name}:${selected?.id}:$anonymousContext',
                  ),
                  child: _buildContent(selected, archivedConversations),
                ),
              ),
            ),
            if (showComposer) composer,
          ],
        );

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) {
              _handleSystemBack();
            }
          },
          child: Scaffold(
            key: _scaffoldKey,
            drawerEnableOpenDragGesture: false,
            drawer: usesDrawer
                ? Drawer(
                    width: width - 56 > 320 ? 320 : width - 56,
                    child: SafeArea(child: sidebar),
                  )
                : null,
            appBar: isCompact
                ? AppBar(
                    toolbarHeight: largeText ? 72 : 56,
                    titleSpacing: 0,
                    title: pageTitle == null
                        ? null
                        : Semantics(
                            header: true,
                            child: Text(
                              pageTitle,
                              maxLines: largeText ? 2 : 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                    leading: IconButton(
                      tooltip:
                          isWorkspaceScreen ? 'Abrir navegação' : 'Voltar',
                      onPressed: isWorkspaceScreen
                          ? () => _scaffoldKey.currentState?.openDrawer()
                          : _goBackOrHome,
                      icon: Icon(
                        isWorkspaceScreen ? Icons.menu : Icons.arrow_back,
                      ),
                    ),
                    actions: [
                      if (isNewChat)
                        OrbitAnonymousToggle(
                          key: const Key('anonymous-chat-button'),
                          active: _isAnonymousChat,
                          onPressed: _toggleAnonymous,
                        ),
                      if (isWorkspaceScreen && selected != null)
                        _conversationActions(selected),
                      const SizedBox(width: OrbitSpace.xs),
                    ],
                  )
                : null,
            body: Stack(
              children: [
                // Barra e rail pintam por baixo da barra de status (cada um
                // aplica o próprio SafeArea); só o conteúdo recua.
                Row(
                    children: [
                      // Separação por tom (surfaceRaised × base), sem linha.
                      if (showSidebarPanel)
                        ColoredBox(
                          color: OrbitColors.of(context).surfaceRaised,
                          child: SafeArea(
                            right: false,
                            child: SizedBox(
                              width: OrbitSize.sidebarWidth,
                              child: sidebar,
                            ),
                          ),
                        ),
                      if (showRail)
                        OrbitRail(
                          page: _page,
                          menuTooltip: isDesktop
                              ? 'Mostrar barra lateral'
                              : 'Abrir navegação',
                          onMenu: isDesktop
                              ? () => setState(() => _sidebarVisible = true)
                              : () => _scaffoldKey.currentState?.openDrawer(),
                          onNewChat: _newChat,
                          onSelectPage: _selectPage,
                          account: account(compact: true),
                        ),
                      Expanded(
                        child: SafeArea(
                          top: !isCompact,
                          bottom: false,
                          left: !showRail && !showSidebarPanel,
                          child: content,
                        ),
                      ),
                    ],
                  ),
                if (isCompact && isWorkspaceScreen)
                  _SidebarDragArea(
                    systemGestureInset:
                        MediaQuery.systemGestureInsetsOf(context).left,
                    onOpen: () => _scaffoldKey.currentState?.openDrawer(),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildContent(Conversation? selected, List<Conversation> archived) {
    switch (_page) {
      case OrbitPage.connectors:
        return OrbitConnectorsPage(
          connectors: googleConnectors,
          connectedServices: _connectedGoogleServices,
          accountEmail: _googleAccount?.email,
          connectingServiceId: _connectingGoogleService,
          onConnect: _connectGoogleService,
          onDisconnect: _disconnectGoogle,
        );
      case OrbitPage.archives:
        return OrbitArchivePage(
          conversations: archived,
          onRestore: _restoreConversation,
          onRestoreAndOpen: _restoreAndOpen,
          onDelete: _deleteConversation,
        );
      case OrbitPage.home:
        if (selected != null) {
          return OrbitConversationView(
            conversation: selected,
            generatingTurnId: _isGenerating ? _activeTurnId : null,
          );
        }
        return OrbitWelcome(
          anonymous: _isAnonymousChat,
          connectedServices: _connectedGoogleServices.length,
          onStarter: _applyStarter,
        );
    }
  }

  Future<void> _attachFiles() async {
    try {
      final result = await FilePicker.platform.pickFiles(allowMultiple: true);
      if (result == null || !mounted) return;
      final merged = {..._pendingAttachments, ...result.files.map((file) => file.name)};
      final next = merged.take(10).toList();
      setState(() {
        _pendingAttachments
          ..clear()
          ..addAll(next);
      });
      if (merged.length > 10) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('O limite é de 10 anexos por mensagem.')),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Não foi possível abrir os arquivos. '
            'Verifique a permissão de acesso e tente de novo.',
          ),
        ),
      );
    }
  }
}

/// Barra superior do tablet e do desktop (o celular usa a AppBar).
class _WorkspaceHeader extends StatelessWidget {
  const _WorkspaceHeader({
    required this.title,
    required this.conversation,
    required this.isWorkspaceScreen,
    required this.showSidebarToggle,
    required this.onToggleSidebar,
    required this.onBack,
    required this.onConversationAction,
    this.isAnonymousChat = false,
    this.onToggleAnonymous,
  });

  final String title;
  final Conversation? conversation;
  final bool isWorkspaceScreen;

  /// Desktop com a barra aberta: o primeiro botão recolhe a barra para o rail.
  final bool showSidebarToggle;
  final VoidCallback onToggleSidebar;
  final VoidCallback onBack;
  final void Function(Conversation, String) onConversationAction;
  final bool isAnonymousChat;
  final VoidCallback? onToggleAnonymous;

  @override
  Widget build(BuildContext context) {
    final largeText = OrbitType.usesLargeText(context);
    final Widget? leading = !isWorkspaceScreen
        ? IconButton(
            tooltip: 'Voltar',
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back),
          )
        : showSidebarToggle
            ? IconButton(
                tooltip: 'Recolher barra lateral',
                onPressed: onToggleSidebar,
                icon: const Icon(Icons.view_sidebar_outlined),
              )
            : null;
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: EdgeInsets.fromLTRB(
        leading == null ? OrbitSpace.xl : OrbitSpace.md,
        OrbitSpace.sm,
        OrbitSpace.md,
        OrbitSpace.sm,
      ),
      child: Row(
        children: [
          if (leading != null) ...[
            leading,
            const SizedBox(width: OrbitSpace.sm),
          ],
          Expanded(
            child: title.isEmpty
                ? const SizedBox.shrink()
                : Semantics(
                    header: true,
                    child: Text(
                      title,
                      maxLines: largeText ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                      style: OrbitType.headline.copyWith(
                        color: OrbitColors.of(context).contentPrimary,
                      ),
                    ),
                  ),
          ),
          if (conversation == null &&
              isWorkspaceScreen &&
              onToggleAnonymous != null)
            OrbitAnonymousToggle(
              key: const Key('anonymous-chat-button-desktop'),
              active: isAnonymousChat,
              onPressed: onToggleAnonymous!,
            ),
          if (conversation != null)
            PopupMenuButton<String>(
              tooltip: 'Ações da conversa',
              icon: const Icon(Icons.more_horiz),
              onSelected: (action) =>
                  onConversationAction(conversation!, action),
              itemBuilder: (context) => orbitConversationMenu,
            ),
        ],
      ),
    );
  }
}

class _SidebarDragArea extends StatefulWidget {
  const _SidebarDragArea({
    required this.systemGestureInset,
    required this.onOpen,
  });

  final double systemGestureInset;
  final VoidCallback onOpen;

  @override
  State<_SidebarDragArea> createState() => _SidebarDragAreaState();
}

class _SidebarDragAreaState extends State<_SidebarDragArea> {
  static const _minimumDragDistance = 24.0;
  static const _minimumFlingVelocity = 250.0;
  double _dragDistance = 0;
  bool _opened = false;

  void _openIfNeeded() {
    if (_opened) return;
    _opened = true;
    widget.onOpen();
  }

  void _resetDrag() {
    _dragDistance = 0;
    _opened = false;
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      bottom: 0,
      left: 0,
      width: 56,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        excludeFromSemantics: true,
        onHorizontalDragStart: (_) => _resetDrag(),
        onHorizontalDragUpdate: (details) {
          _dragDistance += details.primaryDelta ?? 0;
          if (_dragDistance >= _minimumDragDistance) _openIfNeeded();
        },
        onHorizontalDragEnd: (details) {
          if (details.velocity.pixelsPerSecond.dx >= _minimumFlingVelocity) {
            _openIfNeeded();
          }
          _resetDrag();
        },
        onHorizontalDragCancel: _resetDrag,
      ),
    );
  }
}
