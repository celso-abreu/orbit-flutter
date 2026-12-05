import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/conversation.dart';
import '../models/google_connector.dart';
import '../models/llm_model.dart';
import '../models/google_service.dart';
import '../navigation/conversation_action.dart';
import '../navigation/orbit_destination.dart';
import '../orbit_apple_tokens.dart';
import '../orbit_icons.dart';
import '../services/conversation_store.dart';
import '../services/local_inference.dart';
import '../services/model_downloads.dart';
import '../services/model_settings_store.dart';
import '../services/orbit_auth_service.dart';
import '../widgets/orbit_account_menu.dart';
import '../widgets/orbit_loading_indicator.dart';
import '../widgets/orbit_sidebar.dart';
import '../widgets/orbit_sidebar_drag_handle.dart';
import '../widgets/orbit_surface_card.dart';
import '../widgets/workspace_header.dart';
import 'archive_page.dart';
import 'connectors_page.dart';
import 'conversation_view.dart';
import 'models_page.dart';
import 'welcome_panel.dart';
import 'widgets/composer.dart';

/// Conversas anônimas existem só em memória e nunca entram no histórico.
bool isAnonymousConversation(Conversation conversation) =>
    conversation.id.startsWith('anon-');

class OrbitShell extends StatefulWidget {
  const OrbitShell({
    super.key,
    required this.store,
    this.authService,
    this.authUser,
    this.isGuest = false,
    this.modelStore,
  });

  final ConversationStore store;
  final OrbitAuthService? authService;
  final OrbitAuthUser? authUser;
  final bool isGuest;
  final ModelSettingsStore? modelStore;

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
  OrbitDestination _page = OrbitDestination.home;
  String? _selectedConversationId;
  final List<NavigationSnapshot> _navigationHistory = [];
  bool _sidebarVisible = true;
  bool _isGenerating = false;
  bool _isAnonymousChat = false;
  int _generationToken = 0;
  String? _activeTurnId;
  GoogleSignInAccount? _googleAccount;
  final Set<String> _connectedGoogleServices = {};
  String? _connectingGoogleService;
  List<Conversation>? _lastSavedConversations;
  bool _isOrbitAuthActionRunning = false;
  String _selectedModelId = kDefaultLlmModelId;
  bool _selectedModelDownloaded = false;
  ValueNotifier<ModelDownloadState>? _downloadListener;

  @override
  void initState() {
    super.initState();
    _googleAccount = widget.authService?.googleSignIn?.currentAccount;
    _ready = _loadInitialState();
  }

  @override
  void dispose() {
    _composerController.dispose();
    _composerFocusNode.dispose();
    _downloadListener?.removeListener(_onDownloadStateChanged);
    super.dispose();
  }

  Future<void> _loadInitialState() async {
    _conversations = await widget.store.load();
    await _loadModelSettings();
    // O prefetch confere o disco sem bloquear a abertura do app; se o
    // armazenamento não responder, os cartões seguem em idle.
    ModelDownloadManager.instance.prefetch();
    _refreshModelReadiness();
  }

  /// Acompanha o download do modelo escolhido para alternar entre inferência
  /// real e o aviso de "baixe um modelo". O estado observável do cartão
  /// (atualizado por `prefetch`, `start` e `remove`) é a fonte da verdade —
  /// sem tocar no disco aqui.
  void _refreshModelReadiness() {
    _downloadListener?.removeListener(_onDownloadStateChanged);
    final model = _selectedModel;
    if (model == null) {
      _downloadListener = null;
      if (mounted && _selectedModelDownloaded) {
        setState(() => _selectedModelDownloaded = false);
      }
      return;
    }
    final listener = ModelDownloadManager.instance.listenable(model.id);
    _downloadListener = listener;
    listener.addListener(_onDownloadStateChanged);
    _onDownloadStateChanged();
  }

  void _onDownloadStateChanged() {
    final listener = _downloadListener;
    if (listener == null || !mounted) return;
    final downloaded = listener.value.status == ModelDownloadStatus.completed;
    if (downloaded != _selectedModelDownloaded) {
      if (downloaded) HapticFeedback.mediumImpact();
      setState(() => _selectedModelDownloaded = downloaded);
    }
  }

  Future<void> _loadModelSettings() async {
    final store = widget.modelStore;
    if (store == null) return;
    try {
      final saved = llmModelById(await store.loadSelectedModelId());
      if (saved != null) {
        _selectedModelId = saved.id;
      }
    } catch (_) {
      // Mantém o modelo padrão se a preferência não puder ser lida.
    }
  }

  LlmModel? get _selectedModel => llmModelById(_selectedModelId);

  void _selectModel(LlmModel model) {
    if (_selectedModelId == model.id) return;
    setState(() => _selectedModelId = model.id);
    unawaited(_saveModelSettings(model.id));
    _refreshModelReadiness();
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Modelo selecionado: ${model.name}.'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _saveModelSettings(String modelId) async {
    try {
      await widget.modelStore?.saveSelectedModelId(modelId);
    } catch (_) {
      // A escolha vale para a sessão mesmo se a preferência não persistir.
    }
  }

  Conversation? get _selectedConversation {
    final id = _selectedConversationId;
    if (id == null) return null;
    for (final conversation in _conversations) {
      if (conversation.id == id && !conversation.isArchived) {
        return conversation;
      }
    }
    return null;
  }

  /// Persiste o histórico local, ignorando conversas anônimas.
  Future<void> _saveHistory() async {
    final persistent = _conversations
        .where((c) => !isAnonymousConversation(c))
        .toList();
    final previous = _lastSavedConversations;
    if (previous != null && _sameConversations(previous, persistent)) {
      return;
    }
    try {
      await widget.store.save(persistent);
      _lastSavedConversations = List.of(persistent);
    } catch (error) {
      if (!mounted) return;
      _showMessage('Não foi possível salvar o histórico: $error');
    }
  }

  /// Compara dois históricos por referência dos itens, que são imutáveis.
  ///
  /// Evita regravar o mesmo JSON quando nada mudou (por exemplo ao parar uma
  /// geração que não produziu novas palavras).
  static bool _sameConversations(
    List<Conversation> previous,
    List<Conversation> next,
  ) {
    if (previous.length != next.length) return false;
    for (var index = 0; index < previous.length; index++) {
      if (!identical(previous[index], next[index])) return false;
    }
    return true;
  }

  /// Conversas visíveis (não anônimas), da mais recente para a mais antiga.
  List<Conversation> _sortedVisible({required bool archived}) {
    final visible = _conversations
        .where(
          (item) =>
              item.isArchived == archived && !isAnonymousConversation(item),
        )
        .toList();
    visible.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return visible;
  }

  NavigationSnapshot get _currentNavigationSnapshot => NavigationSnapshot(
    destination: _page,
    selectedConversationId: _selectedConversationId,
  );

  void _rememberCurrentScreen() {
    final snapshot = _currentNavigationSnapshot;
    if (_navigationHistory.isNotEmpty &&
        _navigationHistory.last.matches(snapshot)) {
      return;
    }
    _navigationHistory.add(snapshot);
  }

  void _newChat() {
    final alreadyOnNewChat =
        _page == OrbitDestination.home && _selectedConversationId == null;
    if (!alreadyOnNewChat) _rememberCurrentScreen();
    setState(() {
      _page = OrbitDestination.home;
      _selectedConversationId = null;
      _pendingAttachments.clear();
      _composerController.clear();
    });
  }

  void _selectConversation(Conversation conversation) {
    if (_page == OrbitDestination.home &&
        _selectedConversationId == conversation.id) {
      return;
    }
    _composerFocusNode.unfocus();
    _rememberCurrentScreen();
    setState(() {
      _page = OrbitDestination.home;
      _selectedConversationId = conversation.id;
    });
  }

  void _selectPage(OrbitDestination page) {
    if (_page == page) return;
    _composerFocusNode.unfocus();
    _rememberCurrentScreen();
    setState(() => _page = page);
  }

  void _goBackOrHome() {
    if (_navigationHistory.isNotEmpty) {
      final previous = _navigationHistory.removeLast();
      setState(() {
        _page = previous.destination;
        _selectedConversationId = previous.selectedConversationId;
      });
      return;
    }
    setState(() {
      _page = OrbitDestination.home;
      _selectedConversationId = null;
    });
  }

  /// Higieniza um nome de arquivo recebido do seletor: remove caminhos e
  /// caracteres de controle, limita o tamanho e ignora entradas vazias.
  static String? _sanitizeAttachmentName(String? name) {
    if (name == null) return null;
    final baseName = name.split(RegExp(r'[/\\]')).last;
    final clean = baseName.replaceAll(RegExp(r'[\x00-\x1F]'), '').trim();
    if (clean.isEmpty) return null;
    return clean.length <= 200 ? clean : '${clean.substring(0, 197)}…';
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
        _page != OrbitDestination.home ||
        _selectedConversationId != null) {
      _goBackOrHome();
      return;
    }
    unawaited(SystemNavigator.pop());
  }

  /// Liga/desliga o modo anônimo e confirma a mudança para quem usa o app.
  ///
  /// Um único ponto de alternância garante que o aviso apareça tanto no
  /// cabeçalho compacto quanto no desktop (antes só o compacto avisava).
  void _toggleAnonymousChat() {
    setState(() => _isAnonymousChat = !_isAnonymousChat);
    _showMessage(
      _isAnonymousChat
          ? 'Modo anônimo ativado: esta conversa não será salva no histórico.'
          : 'Modo anônimo desativado.',
      duration: const Duration(seconds: 2),
    );
  }

  void _showMessage(String message, {Duration? duration}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: duration ?? const Duration(seconds: 4),
      ),
    );
  }

  void _showVoiceInputComingSoon() =>
      _showMessage('A entrada por voz estará disponível em breve.');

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
    if ((prompt.isEmpty && _pendingAttachments.isEmpty) || _isGenerating) {
      return;
    }

    // Sem modelo no aparelho o envio não cria conversa: orienta para o
    // download em vez de responder com demonstração.
    final model = _selectedModel;
    if (model == null || !_selectedModelDownloaded) {
      ScaffoldMessenger.of(context)
        ..removeCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text('O chat precisa de um modelo no aparelho.'),
            action: SnackBarAction(
              label: 'Modelos',
              onPressed: () => _selectPage(OrbitDestination.models),
            ),
          ),
        );
      return;
    }

    final now = DateTime.now();
    final existing = _selectedConversation;
    final isAnon = _isAnonymousChat && existing == null;
    final conversation =
        existing ??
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

    final isAnonymous = isAnonymousConversation(updated);

    setState(() {
      _upsertConversation(updated);
      _selectedConversationId = updated.id;
      _page = OrbitDestination.home;
      _pendingAttachments.clear();
      _composerController.clear();
      _isGenerating = true;
      _activeTurnId = turn.id;
    });
    if (!isAnonymous) {
      await _saveHistory();
    }

    final modelPath = await ModelDownloadManager.instance.downloadedFilePath(
      model,
    );
    if (!mounted || token != _generationToken) return;
    if (modelPath == null) {
      _replaceTurnResponse(
        updated.id,
        turn.id,
        'O modelo ${model.name} não está mais no aparelho. '
        'Baixe-o de novo na tela Modelos.',
        failed: true,
      );
      await _finishGeneration(token, isAnonymous);
      return;
    }

    await _runLocalInference(
      model: model,
      modelPath: modelPath,
      conversation: updated,
      turn: turn,
      prompt: prompt.isEmpty && turn.attachments.isNotEmpty
          ? '(O usuário anexou ${turn.attachments.join(', ')} sem texto.)'
          : prompt,
      token: token,
      isAnonymous: isAnonymous,
    );
  }

  /// Gera a resposta com o modelo GGUF rodando no aparelho (llama.cpp).
  Future<void> _runLocalInference({
    required LlmModel model,
    required String modelPath,
    required Conversation conversation,
    required ChatTurn turn,
    required String prompt,
    required int token,
    required bool isAnonymous,
  }) async {
    final history = buildInferenceHistory(
      turns: conversation.turns,
      prompt: prompt,
    );
    _replaceTurnResponse(
      conversation.id,
      turn.id,
      '⏳ Carregando ${model.name} no aparelho…',
    );
    try {
      await LocalInferenceService.instance.ensureLoaded(model, modelPath);
    } on InferenceException catch (error) {
      if (!mounted || token != _generationToken) return;
      if (error.corruptFile) {
        // Arquivo inválido: apaga para que o próximo toque em Baixar na tela
        // Modelos comece do zero, sem ação manual.
        await ModelDownloadManager.instance.remove(model);
        if (!mounted || token != _generationToken) return;
      }
      _replaceTurnResponse(
        conversation.id,
        turn.id,
        'Não consegui carregar o modelo ${model.name}: ${error.message}',
      );
      await _finishGeneration(token, isAnonymous);
      return;
    }
    if (!mounted || token != _generationToken) return;

    final generated = StringBuffer();
    try {
      await for (final delta
          in LocalInferenceService.instance.respond(history)) {
        if (!mounted || token != _generationToken) return;
        generated.write(delta);
        _replaceTurnResponse(
          conversation.id,
          turn.id,
          generated.toString(),
        );
      }
    } catch (error) {
      if (!mounted || token != _generationToken) return;
      final text = generated.toString();
      _replaceTurnResponse(
        conversation.id,
        turn.id,
        text.isEmpty
            ? 'Falha ao gerar a resposta com ${model.name}. Tente novamente.'
            : '$text\n\nA resposta falhou ao ser concluída: $error',
        failed: true,
      );
    }
    await _finishGeneration(token, isAnonymous);
  }

  Future<void> _finishGeneration(int token, bool isAnonymous) async {
    if (!mounted || token != _generationToken) return;
    setState(() {
      _isGenerating = false;
      _activeTurnId = null;
    });
    if (!isAnonymous) {
      await _saveHistory();
    }
  }

  void _replaceTurnResponse(
    String conversationId,
    String turnId,
    String text, {
    bool failed = false,
  }) {
    final index = _conversations.indexWhere(
      (item) => item.id == conversationId,
    );
    if (index == -1) return;
    final conversation = _conversations[index];
    final turns = conversation.turns.map((turn) {
      return turn.id == turnId
          ? turn.copyWith(response: text, failed: failed)
          : turn;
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

  Future<void> _connectGoogleService(GoogleConnector connector) async {
    if (_connectingGoogleService != null) return;
    final googleSignIn = widget.authService?.googleSignIn;
    if (googleSignIn == null) {
      _showMessage('A autenticação Google não está configurada.');
      return;
    }
    final unavailableReason = googleSignIn.unavailableReason;
    if (unavailableReason != null) {
      _showMessage(unavailableReason);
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
      _showMessage(
        'Não foi possível conectar ${connector.name}: '
        '${error.description ?? error.code}',
      );
    } on PlatformException catch (error) {
      if (!mounted) return;
      _showMessage(
        'Erro na autenticação Google: ${error.message ?? error.code}',
      );
    } catch (error) {
      if (!mounted) return;
      _showMessage('Não foi possível conectar ${connector.name}: $error');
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
      _showMessage(
        'Não foi possível desconectar a conta Google: '
        '${error.description ?? error.code}',
      );
    } on PlatformException catch (error) {
      if (!mounted) return;
      _showMessage(
        'Erro ao desconectar Google: '
        '${error.message ?? error.code}',
      );
    } catch (error) {
      if (!mounted) return;
      _showMessage('Não foi possível desconectar a conta Google: $error');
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
      _showMessage(message);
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
      if (!mounted) return;
      _showMessage('Não foi possível sair da conta: $error');
    } finally {
      if (mounted) setState(() => _isOrbitAuthActionRunning = false);
    }
  }

  Future<void> _renameConversation(Conversation conversation) async {
    final controller = TextEditingController(text: conversation.title);
    final title = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: OrbitAppleTokens.elevatedSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(OrbitAppleTokens.sheetRadius),
        ),
        title: const Text('Renomear conversa', style: OrbitAppleTokens.title2),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 60,
          style: OrbitAppleTokens.body,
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
    final exists = _conversations.any(
      (item) =>
          item.id != currentId && item.title.trim().toLowerCase() == normalized,
    );
    if (!exists) return requested;
    var suffix = 2;
    while (_conversations.any(
      (item) =>
          item.id != currentId &&
          item.title.trim().toLowerCase() == '$normalized ($suffix)',
    )) {
      suffix++;
    }
    return '$requested ($suffix)';
  }

  Future<void> _archiveConversation(Conversation conversation) async {
    setState(() {
      _upsertConversation(conversation.copyWith(isArchived: true));
      if (_selectedConversationId == conversation.id) {
        _selectedConversationId = null;
        _page = OrbitDestination.home;
      }
    });
    await _saveHistory();
  }

  Future<void> _restoreConversation(Conversation conversation) async {
    setState(() {
      _upsertConversation(conversation.copyWith(isArchived: false));
      _page = OrbitDestination.home;
    });
    await _saveHistory();
  }

  Future<void> _deleteConversation(Conversation conversation) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: OrbitAppleTokens.elevatedSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(OrbitAppleTokens.sheetRadius),
        ),
        title: const Text('Excluir conversa?', style: OrbitAppleTokens.title2),
        content: Text(
          '“${conversation.title}” será removida deste dispositivo.',
          style: OrbitAppleTokens.callout,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: OrbitAppleTokens.destructive,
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
        _page = OrbitDestination.home;
      }
    });
    await _saveHistory();
  }

  void _handleConversationAction(
    Conversation conversation,
    ConversationAction action,
  ) {
    switch (action) {
      case ConversationAction.rename:
        unawaited(_renameConversation(conversation));
      case ConversationAction.archive:
        unawaited(_archiveConversation(conversation));
      case ConversationAction.restore:
        unawaited(_restoreConversation(conversation));
      case ConversationAction.delete:
        unawaited(_deleteConversation(conversation));
    }
  }

  Widget _loadingView() =>
      const Center(child: OrbitLoadingIndicator(label: 'Carregando histórico'));

  Widget _errorView(Object error) => Center(
    child: Container(
      constraints: const BoxConstraints(maxWidth: 440),
      margin: const EdgeInsets.all(24),
      child: OrbitSurfaceCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ExcludeSemantics(
              child: Icon(
                OrbitIcons.error,
                size: 36,
                color: OrbitAppleTokens.destructive,
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: const Text(
                'Não foi possível abrir o histórico local.',
                style: OrbitAppleTokens.title3,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$error',
              style: OrbitAppleTokens.subhead,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => setState(() => _ready = _loadConversations()),
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 900;
    final selected = _selectedConversation;
    final activeConversations = _sortedVisible(archived: false);
    final archivedConversations = _sortedVisible(archived: true);

    return FutureBuilder<void>(
      future: _ready,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(body: _errorView(snapshot.error!));
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(body: _loadingView());
        }

        final isWorkspaceScreen = _page == OrbitDestination.home;
        final showComposer = isWorkspaceScreen;
        final sidebar = OrbitSidebar(
          conversations: activeConversations,
          selectedConversationId: _selectedConversationId,
          page: _page,
          authUser: widget.authUser,
          isGuest: widget.isGuest,
          onNewChat: _newChat,
          onSelectConversation: _selectConversation,
          onSelectPage: _selectPage,
          onConversationAction: _handleConversationAction,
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
            drawer: isDesktop
                ? null
                : Drawer(
                    width: width < 380 ? width * .92 : 352,
                    backgroundColor: OrbitAppleTokens.sidebarBackground,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.horizontal(
                        right: Radius.circular(24),
                      ),
                    ),
                    child: SafeArea(child: sidebar),
                  ),
            appBar: isDesktop
                ? null
                : AppBar(
                    toolbarHeight: OrbitAppleTokens.usesLargeText(context)
                        ? 72
                        : 60,
                    title: Semantics(
                      header: true,
                      child: Text(
                        _page == OrbitDestination.home
                            ? selected?.title ?? _page.title
                            : _page.title,
                        maxLines: OrbitAppleTokens.usesLargeText(context)
                            ? 2
                            : 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    leading: IconButton(
                      tooltip: isWorkspaceScreen ? 'Abrir navegação' : 'Voltar',
                      onPressed: isWorkspaceScreen
                          ? () => _scaffoldKey.currentState?.openDrawer()
                          : _goBackOrHome,
                      icon: Icon(
                        isWorkspaceScreen
                            ? OrbitIcons.menu
                            : OrbitIcons.arrowBack,
                      ),
                    ),
                    actions: [
                      if (widget.authService != null)
                        OrbitAccountMenu(
                          user: widget.authUser,
                          isGuest: widget.isGuest,
                          onSignIn: _signInToOrbit,
                          onSignOut: _signOutOfOrbit,
                        ),
                      if (_page == OrbitDestination.home &&
                          _selectedConversationId == null)
                        IconButton(
                          key: const Key('anonymous-chat-button'),
                          tooltip: _isAnonymousChat
                              ? 'Desativar chat anônimo'
                              : 'Chat anônimo',
                          icon: Icon(
                            _isAnonymousChat
                                ? OrbitIcons.incognitoActive
                                : OrbitIcons.incognito,
                            color: _isAnonymousChat
                                ? OrbitAppleTokens.privacyHighlight
                                : OrbitAppleTokens.secondaryLabel,
                          ),
                          onPressed: _toggleAnonymousChat,
                        ),
                      const SizedBox(width: 8),
                    ],
                  ),
            body: Stack(
              children: [
                Row(
                  children: [
                    if (isDesktop && _sidebarVisible) ...[
                      SizedBox(width: 304, child: sidebar),
                      const VerticalDivider(width: 1, thickness: 1),
                    ],
                    Expanded(
                      child: Column(
                        children: [
                          if (isDesktop)
                            WorkspaceHeader(
                              title: _page == OrbitDestination.home
                                  ? selected?.title ?? _page.title
                                  : _page.title,
                              conversation: selected,
                              isWorkspaceScreen: isWorkspaceScreen,
                              sidebarVisible: _sidebarVisible,
                              isAnonymousChat: _isAnonymousChat,
                              onToggleSidebar: () => setState(
                                () => _sidebarVisible = !_sidebarVisible,
                              ),
                              onToggleAnonymous: _toggleAnonymousChat,
                              onBack: _goBackOrHome,
                              onConversationAction: _handleConversationAction,
                              accountMenu: widget.authService == null
                                  ? null
                                  : OrbitAccountMenu(
                                      user: widget.authUser,
                                      isGuest: widget.isGuest,
                                      onSignIn: _signInToOrbit,
                                      onSignOut: _signOutOfOrbit,
                                    ),
                            ),
                          Expanded(
                            child: _buildContent(
                              selected,
                              archivedConversations,
                            ),
                          ),
                          if (showComposer)
                            SafeArea(
                              top: false,
                              child: OrbitComposer(
                                controller: _composerController,
                                focusNode: _composerFocusNode,
                                attachments: _pendingAttachments,
                                isGenerating: _isGenerating,
                                onAttach: _attachFiles,
                                onVoiceInput: _showVoiceInputComingSoon,
                                onOpenConnectors: () =>
                                    _selectPage(OrbitDestination.connectors),
                                onRemoveAttachment: (name) => setState(
                                  () => _pendingAttachments.remove(name),
                                ),
                                onSend: _sendMessage,
                                onStop: _stopGeneration,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (!isDesktop && isWorkspaceScreen)
                  OrbitSidebarDragHandle(
                    systemGestureInset: MediaQuery.systemGestureInsetsOf(
                      context,
                    ).left,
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
      case OrbitDestination.connectors:
        return ConnectorsPage(
          connectors: googleServices,
          connectedServices: _connectedGoogleServices,
          accountEmail: _googleAccount?.email,
          connectingServiceId: _connectingGoogleService,
          onConnect: _connectGoogleService,
          onDisconnect: _disconnectGoogle,
        );
      case OrbitDestination.models:
        return ModelsPage(
          selectedModelId: _selectedModelId,
          onSelect: _selectModel,
        );
      case OrbitDestination.archives:
        return ArchivePage(
          conversations: archived,
          onRestore: _restoreConversation,
          onDelete: _deleteConversation,
        );
      case OrbitDestination.home:
        if (selected != null) {
          return ConversationView(
            conversation: selected,
            generatingTurnId: _isGenerating ? _activeTurnId : null,
          );
        }
        return const WelcomePanel();
    }
  }

  static const _maxAttachments = 10;

  Future<void> _attachFiles() async {
    try {
      final result = await FilePicker.platform.pickFiles(allowMultiple: true);
      if (result == null || !mounted) return;
      final merged = <String>{
        ..._pendingAttachments,
        ...result.files
            .map((file) => _sanitizeAttachmentName(file.name))
            .whereType<String>(),
      };
      final next = merged.take(_maxAttachments).toList();
      setState(() {
        _pendingAttachments
          ..clear()
          ..addAll(next);
      });
      if (merged.length > _maxAttachments) {
        _showMessage('O limite é de $_maxAttachments anexos por mensagem.');
      }
    } catch (error) {
      if (!mounted) return;
      _showMessage('Não foi possível escolher os arquivos: $error');
    }
  }
}
