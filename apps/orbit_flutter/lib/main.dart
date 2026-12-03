import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'models/conversation.dart';
import 'models/llm_model.dart';
import 'orbit_apple_tokens.dart';
import 'orbit_icons.dart';
import 'services/conversation_store.dart';
import 'services/local_inference.dart';
import 'services/model_downloads.dart';
import 'services/model_settings_store.dart';
import 'services/orbit_auth_service.dart';

const _googleServices = [
  _GoogleConnector(
    id: 'gmail',
    name: 'Gmail',
    description: 'Mensagens e caixas de correio (somente leitura)',
    icon: OrbitIcons.mail, iconAsset: 'assets/google_2026/gmail.svg',
    scopes: ['https://www.googleapis.com/auth/gmail.readonly'],
  ),
  _GoogleConnector(
    id: 'drive',
    name: 'Google Drive',
    description: 'Arquivos e documentos (somente leitura)',
    icon: OrbitIcons.folder, iconAsset: 'assets/google_2026/drive.svg',
    scopes: ['https://www.googleapis.com/auth/drive.readonly'],
  ),
  _GoogleConnector(
    id: 'calendar',
    name: 'Google Agenda',
    description: 'Eventos e calendários (somente leitura)',
    icon: OrbitIcons.calendar, iconAsset: 'assets/google_2026/calendar.svg',
    scopes: ['https://www.googleapis.com/auth/calendar.readonly'],
  ),
  _GoogleConnector(
    id: 'contacts',
    name: 'Google Contatos',
    description: 'Contatos da conta (somente leitura)',
    icon: OrbitIcons.contacts,
    iconAsset: 'assets/google_2026/contacts.png',
    scopes: ['https://www.googleapis.com/auth/contacts.readonly'],
  ),
  _GoogleConnector(
    id: 'docs',
    name: 'Google Docs',
    description: 'Documentos (somente leitura)',
    icon: OrbitIcons.document, iconAsset: 'assets/google_2026/docs.svg',
    scopes: ['https://www.googleapis.com/auth/documents.readonly'],
  ),
  _GoogleConnector(
    id: 'sheets',
    name: 'Google Sheets',
    description: 'Planilhas (somente leitura)',
    icon: OrbitIcons.spreadsheet, iconAsset: 'assets/google_2026/sheets.svg',
    scopes: ['https://www.googleapis.com/auth/spreadsheets.readonly'],
  ),
  _GoogleConnector(
    id: 'tasks',
    name: 'Google Tasks',
    description: 'Tarefas e listas (somente leitura)',
    icon: OrbitIcons.checkCircle, iconAsset: 'assets/google_2026/tasks.svg',
    scopes: ['https://www.googleapis.com/auth/tasks.readonly'],
  ),
  _GoogleConnector(
    id: 'youtube',
    name: 'YouTube',
    description: 'Dados da conta e canais (somente leitura)',
    icon: OrbitIcons.video,
    iconAsset: 'assets/google_2026/youtube.svg',
    scopes: ['https://www.googleapis.com/auth/youtube.readonly'],
  ),
];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final authService = await createOrbitAuthService();
  await loadOrbitIconFonts();
  runApp(
    OrbitApp(
      store: SharedPreferencesConversationStore(),
      authService: authService,
      modelStore: SharedPreferencesModelSettingsStore(),
    ),
  );
}

/// Carrega as fontes de ícones locais antes do primeiro frame. Em produção o
/// manifesto do Flutter já registra as famílias; o carregamento explícito
/// garante as métricas corretas também em testes widget.
Future<void> loadOrbitIconFonts() async {
  const families = [
    ('OrbitLuminousSymbols', 'assets/fonts/orbit_luminous_symbols.ttf'),
    ('OrbitGoogleSymbols', 'assets/fonts/orbit_google_symbols.ttf'),
  ];
  for (final (family, asset) in families) {
    final data = await rootBundle.load(asset);
    await (FontLoader(family)..addFont(Future.value(data))).load();
  }
}

class OrbitApp extends StatelessWidget {
  const OrbitApp({
    super.key,
    required this.store,
    this.authService,
    this.modelStore,
  });

  final ConversationStore store;
  final OrbitAuthService? authService;
  final ModelSettingsStore? modelStore;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Orbit',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: OrbitAppleTokens.pageBackground,
        colorScheme: ColorScheme.fromSeed(
          seedColor: OrbitAppleTokens.accent,
          brightness: Brightness.dark,
          surface: OrbitAppleTokens.groupedSurface,
          error: OrbitAppleTokens.destructive,
        ).copyWith(
          primary: OrbitAppleTokens.accent,
          onPrimary: OrbitAppleTokens.pageBackground,
          secondary: OrbitAppleTokens.secondaryLabel,
          onSecondary: OrbitAppleTokens.pageBackground,
          onSurface: OrbitAppleTokens.primaryLabel,
        ),
        splashFactory: NoSplash.splashFactory,
        dividerColor: OrbitAppleTokens.separator,
        appBarTheme: const AppBarTheme(
          backgroundColor: OrbitAppleTokens.pageBackground,
          foregroundColor: OrbitAppleTokens.primaryLabel,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
          titleTextStyle: OrbitAppleTokens.title3,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: OrbitAppleTokens.groupedSurface,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          labelStyle: OrbitAppleTokens.callout.copyWith(
            color: OrbitAppleTokens.secondaryLabel,
          ),
          hintStyle: OrbitAppleTokens.callout.copyWith(
            color: OrbitAppleTokens.tertiaryLabel,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(OrbitAppleTokens.controlRadius),
            borderSide: const BorderSide(color: OrbitAppleTokens.separator),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(OrbitAppleTokens.controlRadius),
            borderSide: const BorderSide(color: OrbitAppleTokens.composerControlBorder),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(
              OrbitAppleTokens.controlMinSize,
              OrbitAppleTokens.controlMinSize,
            ),
            backgroundColor: OrbitAppleTokens.primaryLabel,
            foregroundColor: OrbitAppleTokens.pageBackground,
            textStyle: OrbitAppleTokens.headline,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(OrbitAppleTokens.controlRadius),
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            minimumSize: const Size(
              OrbitAppleTokens.controlMinSize,
              OrbitAppleTokens.controlMinSize,
            ),
            foregroundColor: OrbitAppleTokens.primaryLabel,
            textStyle: OrbitAppleTokens.headline,
          ),
        ),
        iconButtonTheme: IconButtonThemeData(
          style: IconButton.styleFrom(
            foregroundColor: OrbitAppleTokens.secondaryLabel,
          ),
        ),
        popupMenuTheme: PopupMenuThemeData(
          color: OrbitAppleTokens.elevatedSurface,
          textStyle: OrbitAppleTokens.callout,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(OrbitAppleTokens.cardRadius),
            side: const BorderSide(color: OrbitAppleTokens.separator),
          ),
        ),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: OrbitAppleTokens.elevatedSurface,
          contentTextStyle: OrbitAppleTokens.callout,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(OrbitAppleTokens.controlRadius),
          ),
        ),
      ),
      home: OrbitShell(
        store: store,
        authService: authService,
        modelStore: modelStore,
      ),
    );
  }
}

enum _Page { home, models, connectors, archives }

class _NavigationSnapshot {
  const _NavigationSnapshot({
    required this.page,
    required this.selectedConversationId,
  });

  final _Page page;
  final String? selectedConversationId;
}

class OrbitShell extends StatefulWidget {
  const OrbitShell({
    super.key,
    required this.store,
    this.authService,
    this.modelStore,
  });

  final ConversationStore store;
  final OrbitAuthService? authService;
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
  _Page _page = _Page.home;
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
    await _loadConversations();
    await _loadModelSettings();
    // O prefetch confere o disco sem bloquear a abertura do app; se o
    // armazenamento não responder, os cartões seguem em idle.
    ModelDownloadManager.instance.prefetch();
    _refreshModelReadiness();
  }

  /// Acompanha o download do modelo escolhido para alternar entre
  /// inferência real e modo demonstração. O estado observável do cartão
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
    final downloaded =
        listener.value.status == ModelDownloadStatus.completed;
    if (downloaded != _selectedModelDownloaded) {
      if (downloaded) HapticFeedback.mediumImpact();
      setState(() => _selectedModelDownloaded = downloaded);
    }
  }

  Future<void> _loadConversations() async {
    _conversations = await widget.store.load();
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Modelo selecionado: ${model.name} ($kModelQuantizationLabel).',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _saveModelSettings(String modelId) async {
    final store = widget.modelStore;
    if (store == null) return;
    try {
      await store.saveSelectedModelId(modelId);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível salvar o modelo: $error')),
      );
    }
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
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível salvar o histórico: $error')),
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
        _page == _Page.home && _selectedConversationId == null;
    if (!alreadyOnNewChat) _rememberCurrentScreen();
    setState(() {
      _page = _Page.home;
      _selectedConversationId = null;
      _pendingAttachments.clear();
      _composerController.clear();
    });
  }

  void _selectConversation(Conversation conversation) {
    if (_page == _Page.home && _selectedConversationId == conversation.id) return;
    _composerFocusNode.unfocus();
    _rememberCurrentScreen();
    setState(() {
      _page = _Page.home;
      _selectedConversationId = conversation.id;
    });
  }

  void _selectPage(_Page page) {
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
      _page = _Page.home;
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
        _page != _Page.home ||
        _selectedConversationId != null) {
      _goBackOrHome();
      return;
    }
    unawaited(SystemNavigator.pop());
  }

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

    HapticFeedback.selectionClick();
    setState(() {
      _upsertConversation(updated);
      _selectedConversationId = updated.id;
      _page = _Page.home;
      _pendingAttachments.clear();
      _composerController.clear();
      _isGenerating = true;
      _activeTurnId = turn.id;
    });
    if (!isAnonymous) {
      await _saveHistory();
    }

    final model = _selectedModel;
    final modelReady = model != null
        ? ModelDownloadManager.instance.listenable(model.id).value.status ==
              ModelDownloadStatus.completed
        : false;
    String? modelPath;
    LlmModel? inferenceModel;
    if (model != null && modelReady && turn.attachments.isEmpty) {
      modelPath =
          await ModelDownloadManager.instance.downloadedFilePath(model);
      if (!mounted || token != _generationToken) return;
      inferenceModel = model;
    }

    if (modelPath != null && inferenceModel != null) {
      await _runLocalInference(
        model: inferenceModel,
        modelPath: modelPath,
        conversation: updated,
        turn: turn,
        prompt: prompt,
        token: token,
        isAnonymous: isAnonymous,
      );
      return;
    }

    await _generateDemoResponse(
      updated,
      turn,
      isAnonymous: isAnonymous,
      token: token,
    );
  }

  /// Simula a resposta no modo demonstração (modelo não está no aparelho):
  /// transmite palavra a palavra para o usuário ver o fluxo da conversa.
  Future<void> _generateDemoResponse(
    Conversation conversation,
    ChatTurn turn, {
    required bool isAnonymous,
    required int token,
  }) async {
    final summary = turn.prompt.isEmpty
        ? '${turn.attachments.length} arquivo(s) anexado(s)'
        : turn.prompt.length > 160
            ? '${turn.prompt.substring(0, 160)}…'
            : turn.prompt;
    final modelName = _selectedModel?.name;
    final response = modelName == null
        ? 'Entendi o pedido sobre “$summary”. Esta é uma resposta de demonstração do Orbit: escolha um modelo na tela Modelos para conversar.'
        : 'Entendi o pedido sobre “$summary”. Esta é uma resposta de demonstração do Orbit: o modelo $modelName ($kModelQuantizationLabel) ainda não está no aparelho. Baixe-o na tela Modelos para a IA responder de verdade, 100% offline.';
    final words = response.split(' ');
    final generated = StringBuffer();
    final responseDelay = OrbitAppleTokens.motionDuration(
      context,
      const Duration(milliseconds: 24),
    );

    for (final word in words) {
      if (!mounted || token != _generationToken) return;
      if (generated.isNotEmpty) generated.write(' ');
      generated.write(word);
      await Future<void>.delayed(responseDelay);
      if (!mounted || token != _generationToken) return;
      _replaceTurnResponse(conversation.id, turn.id, generated.toString());
    }

    await _finishGeneration(token, isAnonymous);
  }

  /// Regenera a resposta de um turno que falhou, mantendo a mensagem do
  /// usuário (boas práticas de chat: retry nomeado e sem apagar o pedido).
  Future<void> _retryTurn(Conversation conversation, ChatTurn turn) async {
    if (_isGenerating || !mounted) return;
    final token = ++_generationToken;
    final isAnonymous = conversation.id.startsWith('anon-');
    setState(() {
      _isGenerating = true;
      _activeTurnId = turn.id;
    });
    _replaceTurnResponse(conversation.id, turn.id, '', failed: false);

    final model = _selectedModel;
    final modelReady = model != null
        ? ModelDownloadManager.instance.listenable(model.id).value.status ==
              ModelDownloadStatus.completed
        : false;
    if (model != null && modelReady && turn.attachments.isEmpty) {
      final modelPath =
          await ModelDownloadManager.instance.downloadedFilePath(model);
      if (!mounted || token != _generationToken) return;
      if (modelPath != null) {
        await _runLocalInference(
          model: model,
          modelPath: modelPath,
          conversation: conversation,
          turn: turn,
          prompt: turn.prompt,
          token: token,
          isAnonymous: isAnonymous,
        );
        return;
      }
    }
    await _generateDemoResponse(
      conversation,
      turn,
      isAnonymous: isAnonymous,
      token: token,
    );
  }

  void _copyResponse(String response) {
    Clipboard.setData(ClipboardData(text: response));
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Resposta copiada.'),
          duration: Duration(seconds: 2),
        ),
      );
  }

  void _applySuggestion(String prompt) {
    _composerController.text = prompt;
    _composerController.selection =
        TextSelection.collapsed(offset: prompt.length);
    _composerFocusNode.requestFocus();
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
    bool? failed,
  }) {
    final index = _conversations.indexWhere((item) => item.id == conversationId);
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
    HapticFeedback.lightImpact();
    ++_generationToken;
    setState(() {
      _isGenerating = false;
      _activeTurnId = null;
    });
    await _saveHistory();
  }

  Future<void> _connectGoogleService(_GoogleConnector connector) async {
    if (_connectingGoogleService != null) return;
    final googleSignIn = widget.authService?.googleSignIn;
    if (googleSignIn == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('A autenticação Google não está configurada.')),
      );
      return;
    }
    final unavailableReason = googleSignIn.unavailableReason;
    if (unavailableReason != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(unavailableReason)),
      );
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível conectar ${connector.name}: $error')),
      );
    } on PlatformException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro na autenticação Google: ${error.message ?? error.code}')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível conectar ${connector.name}: $error')),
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
        SnackBar(content: Text('Não foi possível desconectar a conta Google: $error')),
      );
    } on PlatformException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao desconectar Google: ${error.message ?? error.code}')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível desconectar a conta Google: $error')),
      );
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
        title: const Text(
          'Renomear conversa',
          style: OrbitAppleTokens.title2,
        ),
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
        _page = _Page.home;
      }
    });
    await _saveHistory();
  }

  Future<void> _restoreConversation(Conversation conversation) async {
    setState(() {
      _upsertConversation(conversation.copyWith(isArchived: false));
      _page = _Page.home;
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
        _page = _Page.home;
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
        child: const Center(
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: OrbitAppleTokens.accent,
            ),
          ),
        ),
      );

  Widget _errorView(Object error) => Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 440),
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: OrbitAppleTokens.groupedSurface,
            borderRadius: BorderRadius.circular(OrbitAppleTokens.cardRadius),
            border: Border.all(color: OrbitAppleTokens.separator),
          ),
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
                onPressed: () => setState(() => _ready = _loadInitialState()),
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 900;
    final selected = _selectedConversation;
    final activeConversations = _conversations
        .where((item) => !item.isArchived && !item.id.startsWith('anon-'))
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    final archivedConversations = _conversations
        .where((item) => item.isArchived && !item.id.startsWith('anon-'))
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    return FutureBuilder<void>(
      future: _ready,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(body: _errorView(snapshot.error!));
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(body: _loadingView());
        }

        final isWorkspaceScreen = _page == _Page.home;
        final showComposer = isWorkspaceScreen;
        final sidebar = OrbitSidebar(
          conversations: activeConversations,
          selectedConversationId: _selectedConversationId,
          page: _page,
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
                  toolbarHeight: OrbitAppleTokens.usesLargeText(context) ? 72 : 60,
                  title: Semantics(
                    header: true,
                    child: Text(
                      _page == _Page.models
                          ? 'Modelos'
                          : _page == _Page.connectors
                              ? 'Conectores'
                              : _page == _Page.archives
                                  ? 'Arquivadas'
                                  : selected?.title ?? 'Orbit',
                      maxLines: OrbitAppleTokens.usesLargeText(context) ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  leading: _buildTopBarButton(
                    tooltip: isWorkspaceScreen
                        ? 'Abrir navegação'
                        : 'Voltar',
                    onPressed: isWorkspaceScreen
                        ? () => _scaffoldKey.currentState?.openDrawer()
                        : _goBackOrHome,
                    icon: Icon(
                      isWorkspaceScreen ? OrbitIcons.menu : OrbitIcons.arrowBack,
                    ),
                  ),
                  actions: [
                    if (_isAnonymousChat) const _AnonymousBadge(),
                    _GlobalDownloadChip(
                      onOpenModels: () => _selectPage(_Page.models),
                    ),
                    if (_page == _Page.home &&
                        _selectedConversationId == null)
                      _buildTopBarButton(
                        key: const Key('anonymous-chat-button'),
                        tooltip: _isAnonymousChat
                            ? 'Desativar chat anônimo'
                            : 'Chat anônimo',
                        active: _isAnonymousChat,
                        icon: Icon(
                          _isAnonymousChat
                              ? OrbitIcons.incognitoActive
                              : OrbitIcons.incognito,
                        ),
                        onPressed: () {
                          setState(() => _isAnonymousChat = !_isAnonymousChat);
                          final messenger = ScaffoldMessenger.of(context);
                          messenger
                            ..removeCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(
                                  _isAnonymousChat
                                      ? 'Modo anônimo ativado: esta conversa não será salva no histórico.'
                                      : 'Modo anônimo desativado.',
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                        },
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
                          _WorkspaceHeader(
                            title: _page == _Page.models
                                ? 'Modelos de IA'
                                : _page == _Page.connectors
                                    ? 'Conectores'
                                    : _page == _Page.archives
                                        ? 'Conversas arquivadas'
                                        : selected?.title ?? 'Orbit',
                            conversation: selected,
                            isWorkspaceScreen: isWorkspaceScreen,
                            sidebarVisible: _sidebarVisible,
                            isAnonymousChat: _isAnonymousChat,
                            onToggleSidebar: () =>
                                setState(() => _sidebarVisible = !_sidebarVisible),
                            onToggleAnonymous: () =>
                                setState(() => _isAnonymousChat = !_isAnonymousChat),
                            onBack: _goBackOrHome,
                            onConversationAction: _handleConversationAction,
                            onOpenModels: () => _selectPage(_Page.models),
                            accountMenu: null,
                          ),
                        Expanded(
                          child: _PageEnterTransition(
                            key: ValueKey(_page),
                            child: _buildContent(
                              selected,
                              archivedConversations,
                            ),
                          ),
                        ),
                        if (showComposer)
                          SafeArea(
                            top: false,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (selected != null &&
                                    _selectedModel != null &&
                                    _selectedModelDownloaded)
                                  _ModelReadyChip(
                                    model: _selectedModel!,
                                    onOpenModels: () =>
                                        _selectPage(_Page.models),
                                  )
                                else if (_selectedModel != null &&
                                    !_selectedModelDownloaded)
                                  _DemoModelBanner(
                                    model: _selectedModel!,
                                    onOpenModels: () =>
                                        _selectPage(_Page.models),
                                  ),
                                _Composer(
                                  controller: _composerController,
                                  focusNode: _composerFocusNode,
                                  attachments: _pendingAttachments,
                                  isGenerating: _isGenerating,
                                  onAttach: _attachFiles,
                                  onOpenConnectors: () =>
                                      _selectPage(_Page.connectors),
                                  onRemoveAttachment: (name) => setState(
                                    () => _pendingAttachments.remove(name),
                                  ),
                                  onSend: _sendMessage,
                                  onStop: _stopGeneration,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              if (!isDesktop && isWorkspaceScreen)
                _SidebarDragArea(
                  systemGestureInset: MediaQuery.systemGestureInsetsOf(context).left,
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
      case _Page.models:
        return _ModelsPage(
          selectedModelId: _selectedModelId,
          onSelect: _selectModel,
        );
      case _Page.connectors:
        return _ConnectorsPage(
          connectors: _googleServices,
          connectedServices: _connectedGoogleServices,
          accountEmail: _googleAccount?.email,
          connectingServiceId: _connectingGoogleService,
          onConnect: _connectGoogleService,
          onDisconnect: _disconnectGoogle,
        );
      case _Page.archives:
        return _ArchivePage(
          conversations: archived,
          onRestore: _restoreConversation,
          onDelete: _deleteConversation,
        );
      case _Page.home:
        if (selected != null) {
          return _ConversationView(
            conversation: selected,
            generatingTurnId: _isGenerating ? _activeTurnId : null,
            onRetryTurn: _retryTurn,
            onCopyResponse: _copyResponse,
          );
        }
        final recent = _conversations
            .where((item) => !item.isArchived && !item.id.startsWith('anon-'))
            .toList()
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        return _WelcomePanel(
          model: _selectedModel,
          modelDownloaded: _selectedModelDownloaded,
          recentConversations: recent.take(3).toList(),
          onOpenModels: () => _selectPage(_Page.models),
          onOpenConversation: _selectConversation,
          onSuggestion: _applySuggestion,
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
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível escolher os arquivos: $error')),
      );
    }
  }
}

class OrbitSidebar extends StatefulWidget {
  const OrbitSidebar({
    super.key,
    required this.conversations,
    required this.selectedConversationId,
    required this.page,
    required this.onNewChat,
    required this.onSelectConversation,
    required this.onSelectPage,
    required this.onConversationAction,
  });

  final List<Conversation> conversations;
  final String? selectedConversationId;
  final _Page page;
  final VoidCallback onNewChat;
  final ValueChanged<Conversation> onSelectConversation;
  final ValueChanged<_Page> onSelectPage;
  final void Function(Conversation, String) onConversationAction;

  @override
  State<OrbitSidebar> createState() => _OrbitSidebarState();
}

class _OrbitSidebarState extends State<OrbitSidebar> {
  final _searchController = TextEditingController();
  bool _searchVisible = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _closeDrawer() {
    if (MediaQuery.sizeOf(context).width < 900) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = widget.conversations
        .where((item) => item.title.toLowerCase().contains(query))
        .toList();
    final usesExpandedHeader =
        MediaQuery.textScalerOf(context).scale(20) > 26;
    final brand = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const ExcludeSemantics(
          child: Icon(
            Icons.blur_circular,
            size: 26,
            color: OrbitAppleTokens.accent,
          ),
        ),
        SizedBox(width: 10),
        Flexible(
          child: Semantics(
            header: true,
            child: Text(
              'Orbit',
              style: OrbitAppleTokens.title,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: _searchVisible ? 'Fechar busca' : 'Buscar conversas',
          color: OrbitAppleTokens.secondaryLabel,
          onPressed: () => setState(() {
            _searchVisible = !_searchVisible;
            if (!_searchVisible) _searchController.clear();
          }),
          icon: const Icon(OrbitIcons.search, size: 22),
        ),
        IconButton(
          tooltip: 'Abrir conectores',
          color: OrbitAppleTokens.secondaryLabel,
          onPressed: () {
            widget.onSelectPage(_Page.connectors);
            _closeDrawer();
          },
          icon: const Icon(OrbitIcons.connectors, size: 22),
        ),
        IconButton(
          tooltip: 'Iniciar novo chat',
          color: OrbitAppleTokens.primaryLabel,
          onPressed: () {
            widget.onNewChat();
            _closeDrawer();
          },
          icon: const Icon(OrbitIcons.newChat, size: 24),
        ),
      ],
    );

    return ColoredBox(
      color: OrbitAppleTokens.sidebarBackground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
            child: usesExpandedHeader
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      brand,
                      const SizedBox(height: 8),
                      Align(alignment: Alignment.centerRight, child: actions),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(child: brand),
                      actions,
                    ],
                  ),
          ),
          if (_searchVisible)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Semantics(
                textField: true,
                label: 'Buscar conversas',
                child: TextField(
                  controller: _searchController,
                  autofocus: true,
                  style: OrbitAppleTokens.callout,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Buscar conversas',
                    hintStyle: OrbitAppleTokens.secondaryBody,
                    prefixIcon: const ExcludeSemantics(
                      child: Icon(
                        OrbitIcons.search,
                        size: 20,
                        color: OrbitAppleTokens.secondaryLabel,
                      ),
                    ),
                    suffixIcon: IconButton(
                      tooltip: 'Limpar busca',
                      onPressed: () => setState(_searchController.clear),
                      icon: const Icon(OrbitIcons.close, size: 20),
                    ),
                    filled: true,
                    fillColor: OrbitAppleTokens.sidebarSurface,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        OrbitAppleTokens.controlRadius,
                      ),
                      borderSide: const BorderSide(
                        color: OrbitAppleTokens.separator,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        OrbitAppleTokens.controlRadius,
                      ),
                      borderSide: const BorderSide(
                        color: OrbitAppleTokens.accent,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          _SidebarNavButton(
            icon: OrbitIcons.chat,
            label: 'Início',
            selected:
                widget.page == _Page.home && widget.selectedConversationId == null,
            onTap: () {
              widget.onNewChat();
              _closeDrawer();
            },
          ),
          _SidebarNavButton(
            icon: Icons.memory,
            label: 'Modelos',
            selected: widget.page == _Page.models,
            onTap: () {
              widget.onSelectPage(_Page.models);
              _closeDrawer();
            },
          ),
          _SidebarNavButton(
            icon: OrbitIcons.connectors,
            label: 'Conectores',
            selected: widget.page == _Page.connectors,
            onTap: () {
              widget.onSelectPage(_Page.connectors);
              _closeDrawer();
            },
          ),
          _SidebarNavButton(
            icon: OrbitIcons.archive,
            label: 'Arquivados',
            selected: widget.page == _Page.archives,
            onTap: () {
              widget.onSelectPage(_Page.archives);
              _closeDrawer();
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
            child: Semantics(
              header: true,
              child: Text('Recentes', style: OrbitAppleTokens.sectionHeader),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        query.isEmpty
                            ? 'Seus chats aparecerão aqui'
                            : 'Nenhum chat encontrado',
                        textAlign: TextAlign.center,
                        style: OrbitAppleTokens.subhead,
                      ),
                    ),
                  )
                : Scrollbar(
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      itemCount: filtered.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 4),
                      itemBuilder: (context, index) {
                        final conversation = filtered[index];
                        return _ConversationSidebarRow(
                          conversation: conversation,
                          selected:
                              conversation.id == widget.selectedConversationId,
                          onTap: () {
                            widget.onSelectConversation(conversation);
                            _closeDrawer();
                          },
                          onAction: (action) =>
                              widget.onConversationAction(conversation, action),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _SidebarNavButton extends StatelessWidget {
  const _SidebarNavButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final background = selected
        ? OrbitAppleTokens.sidebarSelected
        : Colors.transparent;
    final foreground = selected
        ? OrbitAppleTokens.primaryLabel
        : OrbitAppleTokens.secondaryLabel;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Semantics(
        selected: selected,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: OrbitAppleTokens.sidebarRowMinHeight,
          ),
          child: Material(
            color: background,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(OrbitAppleTokens.controlRadius),
              side: selected
                  ? const BorderSide(
                      color: OrbitAppleTokens.sidebarSelectedBorder,
                    )
                  : BorderSide.none,
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              splashFactory: NoSplash.splashFactory,
              highlightColor: OrbitAppleTokens.sidebarSurfacePressed,
              hoverColor: OrbitAppleTokens.sidebarSurface,
              focusColor: OrbitAppleTokens.sidebarSurfacePressed,
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    ExcludeSemantics(child: Icon(icon, size: 22, color: foreground)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        label,
                        style: OrbitAppleTokens.sidebarRow.copyWith(
                          color: foreground,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ),
                    if (selected)
                      const ExcludeSemantics(
                        child: Icon(
                          OrbitIcons.check,
                          size: 18,
                          color: OrbitAppleTokens.accent,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConversationSidebarRow extends StatelessWidget {
  const _ConversationSidebarRow({
    required this.conversation,
    required this.selected,
    required this.onTap,
    required this.onAction,
  });

  final Conversation conversation;
  final bool selected;
  final VoidCallback onTap;
  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) {
    final foreground = selected
        ? OrbitAppleTokens.primaryLabel
        : OrbitAppleTokens.secondaryLabel;

    return Semantics(
      selected: selected,
      label: 'Conversa: ${conversation.title}',
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: OrbitAppleTokens.sidebarRowMinHeight,
        ),
        child: Material(
          color: selected
              ? OrbitAppleTokens.sidebarSelected
              : OrbitAppleTokens.sidebarSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(OrbitAppleTokens.controlRadius),
            side: selected
                ? const BorderSide(color: OrbitAppleTokens.sidebarSelectedBorder)
                : const BorderSide(color: OrbitAppleTokens.separator),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            splashFactory: NoSplash.splashFactory,
            highlightColor: OrbitAppleTokens.sidebarSurfacePressed,
            hoverColor: OrbitAppleTokens.sidebarSurfacePressed,
            focusColor: OrbitAppleTokens.sidebarSurfacePressed,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.only(left: 14, top: 8, bottom: 8, right: 4),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      OrbitIcons.chat,
                      size: 20,
                      color: foreground,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      conversation.title,
                      style: OrbitAppleTokens.sidebarConversation.copyWith(
                        color: foreground,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: 'Ações da conversa ${conversation.title}',
                    child: SizedBox(
                      width: OrbitAppleTokens.controlMinSize,
                      height: OrbitAppleTokens.controlMinSize,
                      child: PopupMenuButton<String>(
                        tooltip: 'Ações da conversa',
                        padding: EdgeInsets.zero,
                        onSelected: onAction,
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'rename',
                            child: Text('Renomear'),
                          ),
                          PopupMenuItem(
                            value: 'archive',
                            child: Text('Arquivar'),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text('Excluir'),
                          ),
                        ],
                        child: const Center(
                          child: Icon(OrbitIcons.more, size: 22),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WorkspaceHeader extends StatelessWidget {
  const _WorkspaceHeader({
    required this.title,
    required this.conversation,
    required this.isWorkspaceScreen,
    required this.sidebarVisible,
    required this.onToggleSidebar,
    required this.onBack,
    required this.onConversationAction,
    required this.onOpenModels,
    this.isAnonymousChat = false,
    this.onToggleAnonymous,
    this.accountMenu,
  });

  final String title;
  final Conversation? conversation;
  final bool isWorkspaceScreen;
  final bool sidebarVisible;
  final VoidCallback onToggleSidebar;
  final VoidCallback onBack;
  final void Function(Conversation, String) onConversationAction;
  final VoidCallback onOpenModels;
  final bool isAnonymousChat;
  final VoidCallback? onToggleAnonymous;
  final Widget? accountMenu;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: OrbitAppleTokens.separatorFor(context)),
          ),
        ),
        child: Row(
          children: [
            _buildTopBarButton(
              tooltip: isWorkspaceScreen
                  ? sidebarVisible
                      ? 'Ocultar barra lateral'
                      : 'Mostrar barra lateral'
                  : 'Voltar',
              onPressed: isWorkspaceScreen ? onToggleSidebar : onBack,
              icon: Icon(
                isWorkspaceScreen
                    ? OrbitIcons.sidebar
                    : OrbitIcons.arrowBack,
                size: 22,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  maxLines: OrbitAppleTokens.usesLargeText(context) ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: OrbitAppleTokens.title3,
                ),
              ),
            ),
            if (isAnonymousChat) const _AnonymousBadge(),
            _GlobalDownloadChip(onOpenModels: onOpenModels),
            if (conversation == null &&
                isWorkspaceScreen &&
                onToggleAnonymous != null)
              _buildTopBarButton(
                key: const Key('anonymous-chat-button-desktop'),
                tooltip: isAnonymousChat
                    ? 'Desativar chat anônimo'
                    : 'Chat anônimo',
                active: isAnonymousChat,
                icon: Icon(
                  isAnonymousChat
                      ? OrbitIcons.incognitoActive
                      : OrbitIcons.incognito,
                ),
                onPressed: onToggleAnonymous,
              ),
            if (conversation != null)
              SizedBox(
                width: OrbitAppleTokens.controlMinSize,
                height: OrbitAppleTokens.controlMinSize,
                child: PopupMenuButton<String>(
                  tooltip: 'Ações da conversa',
                  padding: EdgeInsets.zero,
                  onSelected: (action) => onConversationAction(conversation!, action),
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'rename', child: Text('Renomear')),
                    PopupMenuItem(value: 'archive', child: Text('Arquivar')),
                    PopupMenuItem(value: 'delete', child: Text('Excluir')),
                  ],
                  child: const Center(child: Icon(OrbitIcons.more, size: 22)),
                ),
              ),
            if (accountMenu != null) accountMenu!,
            ],
        ),
      );
}

class _WelcomePanel extends StatelessWidget {
  const _WelcomePanel({
    required this.model,
    required this.modelDownloaded,
    required this.recentConversations,
    required this.onOpenModels,
    required this.onOpenConversation,
    required this.onSuggestion,
  });

  final LlmModel? model;
  final bool modelDownloaded;
  final List<Conversation> recentConversations;
  final VoidCallback onOpenModels;
  final void Function(Conversation) onOpenConversation;
  final void Function(String prompt) onSuggestion;

  static const List<({String label, String prompt, IconData icon})>
      _suggestions = [
    (
      label: 'Resuma um texto',
      prompt: 'Resuma o texto a seguir em três tópicos objetivos:',
      icon: OrbitIcons.document,
    ),
    (
      label: 'Ideias de nome',
      prompt: 'Me dê dez ideias de nome para um aplicativo de produtividade.',
      icon: OrbitIcons.chat,
    ),
    (
      label: 'Explique um código',
      prompt:
          'Explique este código passo a passo, como para quem está começando:',
      // Ícone de código do Material: OrbitIcons.files conflitaria com o
      // item "Arquivos" do menu do composer (teste de ícones).
      icon: Icons.code_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final modelName = model?.name;
    return LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 720;
          final contentWidth = isCompact ? constraints.maxWidth : 720.0;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              OrbitAppleTokens.screenMargin,
              40,
              OrbitAppleTokens.screenMargin,
              28,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight - 68),
              child: Center(
                child: SizedBox(
                  width: contentWidth,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const ExcludeSemantics(
                        child: Icon(
                          Icons.blur_circular,
                          size: 56,
                          color: OrbitAppleTokens.secondaryLabel,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Semantics(
                        header: true,
                        child: const Text(
                          'O que devemos criar?',
                          textAlign: TextAlign.center,
                          style: OrbitAppleTokens.largeTitle,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Escreva sua mensagem abaixo para começar.',
                        textAlign: TextAlign.center,
                        style: OrbitAppleTokens.secondaryBody,
                      ),
                      const SizedBox(height: 22),
                      Semantics(
                        button: true,
                        label: modelName == null
                            ? 'Escolher modelo de IA'
                            : 'Modelo atual: $modelName. Abrir seleção de modelos',
                        child: ActionChip(
                          key: const Key('welcome-model-chip'),
                          onPressed: onOpenModels,
                          avatar: Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: modelDownloaded
                                  ? OrbitAppleTokens.primaryLabel
                                  : OrbitAppleTokens.warning,
                              shape: BoxShape.circle,
                            ),
                          ),
                          label: Text(
                            modelName == null
                                ? 'Escolher modelo de IA'
                                : modelDownloaded
                                    ? 'Modelo: $modelName · pronto offline'
                                    : 'Modelo: $modelName · baixar ${model!.sizeLabel}',
                          ),
                          backgroundColor: OrbitAppleTokens.groupedSurface,
                          side: const BorderSide(
                            color: OrbitAppleTokens.homeOutline,
                          ),
                          labelStyle: OrbitAppleTokens.callout,
                        ),
                      ),
                      const SizedBox(height: 26),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Sugestões',
                          style: OrbitAppleTokens.sectionHeader,
                        ),
                      ),
                      const SizedBox(height: 10),
                      for (final suggestion in _suggestions)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _SuggestionCard(
                            label: suggestion.label,
                            prompt: suggestion.prompt,
                            icon: suggestion.icon,
                            onSelected: () => onSuggestion(suggestion.prompt),
                          ),
                        ),
                      if (recentConversations.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Recentes',
                            style: OrbitAppleTokens.sectionHeader,
                          ),
                        ),
                        const SizedBox(height: 4),
                        for (final recent in recentConversations)
                          _RecentConversationRow(
                            conversation: recent,
                            onTap: () => onOpenConversation(recent),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
  }
}

class _ConversationView extends StatefulWidget {
  const _ConversationView({
    required this.conversation,
    required this.generatingTurnId,
    required this.onRetryTurn,
    required this.onCopyResponse,
  });

  final Conversation conversation;
  final String? generatingTurnId;
  final void Function(Conversation conversation, ChatTurn turn) onRetryTurn;
  final void Function(String response) onCopyResponse;

  @override
  State<_ConversationView> createState() => _ConversationViewState();
}

class _ConversationViewState extends State<_ConversationView> {
  final ScrollController _scrollController = ScrollController();
  double _lastScrollPixels = 0;
  bool _stickToBottom = true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_handleScroll)
      ..dispose();
    super.dispose();
  }

  // Dono do scroll: enquanto o usuário está perto do fim, acompanha o
  // streaming; ao rolar para cima (ler o histórico), trava e oferece a
  // pílula "Ir para o fim".
  void _handleScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    final pixels = position.pixels;
    final delta = pixels - _lastScrollPixels;
    _lastScrollPixels = pixels;
    var stick = _stickToBottom;
    if (delta < 0) {
      if (pixels < position.maxScrollExtent - 100) stick = false;
    } else if (pixels >= position.maxScrollExtent - 100) {
      stick = true;
    }
    if (stick != _stickToBottom) setState(() => _stickToBottom = stick);
  }

  void _jumpToLatest() {
    setState(() => _stickToBottom = true);
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_stickToBottom) return;
      if (!_scrollController.hasClients) return;
      final target = _scrollController.position.maxScrollExtent;
      if (_scrollController.offset < target) {
        _scrollController.jumpTo(target);
      }
    });
    return Stack(
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
              itemCount: widget.conversation.turns.length,
              itemBuilder: (context, index) {
                final turn = widget.conversation.turns[index];
                final generating = turn.id == widget.generatingTurnId;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 26),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 600),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: OrbitAppleTokens.homeSurface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: OrbitAppleTokens.homeOutline,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  turn.prompt.isEmpty
                                      ? 'Analise os arquivos anexados.'
                                      : turn.prompt,
                                  style: OrbitAppleTokens.body,
                                ),
                                if (turn.attachments.isNotEmpty) ...[
                                  const SizedBox(height: 9),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: turn.attachments
                                        .map(
                                          (name) => Chip(
                                            visualDensity:
                                                VisualDensity.compact,
                                            avatar: const Icon(
                                              OrbitIcons.attachment,
                                              size: 15,
                                            ),
                                            label: Text(
                                              name,
                                              overflow:
                                                  TextOverflow.ellipsis,
                                            ),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 2, right: 12),
                            child: ExcludeSemantics(
                              child: Icon(
                                Icons.blur_circular,
                                size: 22,
                                color: OrbitAppleTokens.accent,
                              ),
                            ),
                          ),
                          Expanded(
                            child: turn.response.isEmpty && generating
                                ? const Padding(
                                    padding: EdgeInsets.only(top: 5),
                                    child: SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  )
                                : Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Flexible(
                                        child: SelectableText(
                                          turn.response.isEmpty
                                              ? 'Resposta interrompida.'
                                              : turn.response,
                                          style: OrbitAppleTokens.body
                                              .copyWith(height: 1.5),
                                        ),
                                      ),
                                      if (generating) ...[
                                        const SizedBox(width: 6),
                                        const _StreamingCaret(),
                                      ],
                                    ],
                                  ),
                          ),
                        ],
                      ),
                      if (!generating && turn.response.isNotEmpty)
                        Row(
                          children: [
                            _QuietActionButton(
                              icon: Icons.copy_rounded,
                              tooltip: 'Copiar resposta',
                              onPressed: () =>
                                  widget.onCopyResponse(turn.response),
                            ),
                            if (turn.failed)
                              _QuietActionButton(
                                icon: Icons.refresh_rounded,
                                tooltip: 'Tentar novamente',
                                onPressed: () => widget.onRetryTurn(
                                  widget.conversation,
                                  turn,
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
        if (!_stickToBottom)
          Align(
            alignment: Alignment.bottomRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 16, bottom: 12),
              child: Semantics(
                button: true,
                label: 'Ir para o fim da conversa',
                child: InkWell(
                  key: const Key('jump-to-latest'),
                  borderRadius: BorderRadius.circular(999),
                  onTap: _jumpToLatest,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: OrbitAppleTokens.composerControl,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: OrbitAppleTokens.composerControlBorder,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(
                          Icons.arrow_downward,
                          size: 16,
                          color: OrbitAppleTokens.composerControlForeground,
                        ),
                        SizedBox(width: 6),
                        Text('Ir para o fim', style: OrbitAppleTokens.caption),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Cursor que pisca no fim do texto durante o streaming ("sinal de vida").
class _StreamingCaret extends StatelessWidget {
  const _StreamingCaret();

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return _caretBar(opacity: 1);
    }
    return const _BlinkingCaret();
  }
}

class _BlinkingCaret extends StatefulWidget {
  const _BlinkingCaret();

  @override
  State<_BlinkingCaret> createState() => _BlinkingCaretState();
}

class _BlinkingCaretState extends State<_BlinkingCaret>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 530),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: _controller,
        child: _caretBar(opacity: 1),
      );
}

Widget _caretBar({required double opacity}) => Container(
      width: 8,
      height: 16,
      margin: const EdgeInsets.only(top: 5),
      decoration: BoxDecoration(
        color: OrbitAppleTokens.primaryLabel.withValues(alpha: opacity),
        borderRadius: BorderRadius.circular(2),
      ),
    );

/// Ação discreta sob a mensagem (copiar/tentar novamente) com alvo de 44pt.
class _QuietActionButton extends StatelessWidget {
  const _QuietActionButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        visualDensity: VisualDensity.compact,
        iconSize: 18,
        style: IconButton.styleFrom(
          minimumSize: const Size(44, 44),
          padding: EdgeInsets.zero,
          foregroundColor: OrbitAppleTokens.secondaryLabel,
        ),
        icon: Icon(icon),
      );
}

/// Fade + slide curto ao trocar de página (easing standard, ~250ms).
class _PageEnterTransition extends StatefulWidget {
  const _PageEnterTransition({required this.child, super.key});

  final Widget child;

  @override
  State<_PageEnterTransition> createState() => _PageEnterTransitionState();
}

class _PageEnterTransitionState extends State<_PageEnterTransition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.015),
          end: Offset.zero,
        ).animate(curved),
        child: widget.child,
      ),
    );
  }
}

enum _ComposerAddAction { camera, gallery, files, connectors }

class _Composer extends StatefulWidget {
  const _Composer({
    required this.controller,
    required this.focusNode,
    required this.attachments,
    required this.isGenerating,
    required this.onAttach,
    required this.onOpenConnectors,
    required this.onRemoveAttachment,
    required this.onSend,
    required this.onStop,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final List<String> attachments;
  final bool isGenerating;
  final VoidCallback onAttach;
  final VoidCallback onOpenConnectors;
  final ValueChanged<String> onRemoveAttachment;
  final VoidCallback onSend;
  final VoidCallback onStop;

  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  final GlobalKey _fieldSubtreeKey = GlobalKey();

  void _handleAddAction(_ComposerAddAction action) {
    switch (action) {
      case _ComposerAddAction.files:
        widget.onAttach();
        return;
      case _ComposerAddAction.connectors:
        widget.onOpenConnectors();
        return;
      case _ComposerAddAction.camera:
        _showUnavailable('A captura pela câmera estará disponível em breve.');
        return;
      case _ComposerAddAction.gallery:
        _showUnavailable('A seleção pela galeria estará disponível em breve.');
        return;
    }
  }

  void _showUnavailable(String message) {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildMessageField({required bool compact}) => Semantics(
        textField: true,
        label: 'Mensagem para o Orbit',
        child: TextField(
          key: const Key('composer-input'),
          controller: widget.controller,
          focusNode: widget.focusNode,
          enabled: !widget.isGenerating,
          minLines: 1,
          maxLines: compact ? 1 : 6,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          style: OrbitAppleTokens.body.copyWith(
            height: 1.35,
            fontSize: 16,
            color: OrbitAppleTokens.inputText,
          ),
          cursorColor: Colors.white,
          decoration: InputDecoration(
            hintText: compact ? 'Fazer uma pergunta…' : 'Escreva sua mensagem…',
            filled: false,
            hintStyle: const TextStyle(
              color: OrbitAppleTokens.inputHint,
              fontSize: 16,
              height: 1.35,
            ),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            focusedErrorBorder: InputBorder.none,
            disabledBorder: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 8,
              vertical: compact ? 8 : 10,
            ),
          ),
        ),
      );

  Widget _buildRoundButton({
    Key? key,
    required String tooltip,
    required Widget icon,
    required VoidCallback? onPressed,
    bool emphasized = false,
  }) =>
      IconButton(
        key: key,
        tooltip: tooltip,
        onPressed: onPressed,
        style: IconButton.styleFrom(
          minimumSize: const Size(
            OrbitAppleTokens.controlMinSize,
            OrbitAppleTokens.controlMinSize,
          ),
          padding: EdgeInsets.zero,
          backgroundColor: emphasized
              ? Colors.white
              : OrbitAppleTokens.composerControl,
          foregroundColor: emphasized
              ? Colors.black
              : OrbitAppleTokens.composerControlForeground,
          disabledBackgroundColor: OrbitAppleTokens.controlDisabled,
          disabledForegroundColor: OrbitAppleTokens.controlDisabledForeground,
          shape: const CircleBorder(),
        ),
        icon: icon,
      );

  Widget _buildAddMenu() => PopupMenuButton<_ComposerAddAction>(
        key: const Key('composer-add-menu'),
        tooltip: 'Adicionar conteúdo',
        offset: const Offset(0, -210),
        elevation: 12,
        color: OrbitAppleTokens.menuSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: OrbitAppleTokens.composerControlBorder),
        ),
        enabled: !widget.isGenerating,
        onSelected: _handleAddAction,
        itemBuilder: (context) => const [
          PopupMenuItem(
            value: _ComposerAddAction.camera,
            enabled: false,
            child: _ComposerAddMenuItem(
              icon: OrbitIcons.camera,
              label: 'Câmera',
              badge: 'Em breve',
            ),
          ),
          PopupMenuItem(
            value: _ComposerAddAction.gallery,
            enabled: false,
            child: _ComposerAddMenuItem(
              icon: OrbitIcons.image,
              label: 'Galeria',
              badge: 'Em breve',
            ),
          ),
          PopupMenuItem(
            value: _ComposerAddAction.files,
            child: _ComposerAddMenuItem(
              icon: OrbitIcons.files,
              label: 'Arquivos',
            ),
          ),
          PopupMenuDivider(),
          PopupMenuItem(
            value: _ComposerAddAction.connectors,
            child: _ComposerAddMenuItem(
              icon: OrbitIcons.connectors,
              label: 'Conectores',
            ),
          ),
        ],
        child: Container(
          width: OrbitAppleTokens.controlMinSize,
          height: OrbitAppleTokens.controlMinSize,
          decoration: const BoxDecoration(
            color: OrbitAppleTokens.composerControl,
            shape: BoxShape.circle,
          ),
          child: const ExcludeSemantics(
            child: Icon(OrbitIcons.add, size: 22, color: OrbitAppleTokens.composerControlForeground),
          ),
        ),
      );

  Widget _buildTrailingActions({
    required bool canSend,
    Key? key,
  }) {
    final sendAction = widget.isGenerating
        ? widget.onStop
        : canSend
            ? widget.onSend
            : null;
    final visible = sendAction != null;
    final duration = OrbitAppleTokens.motionDuration(
      context,
      const Duration(milliseconds: 180),
    );
    return Row(
      key: key,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.isGenerating) ...[
          Semantics(
            liveRegion: true,
            label: 'Gerando resposta',
            child: const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
          const SizedBox(width: 12),
        ],
        // O botão de enviar só fica visível com texto/anexo (ou durante a
        // geração, quando vira "parar"): o slot permanece reservado para o
        // campo não pular, e a entrada sai em fade + scale curtos.
        AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: duration,
          child: AnimatedScale(
            scale: visible ? 1 : 0.85,
            duration: duration,
            curve: Curves.easeOutCubic,
            child: ExcludeSemantics(
              excluding: !visible,
              child: _buildRoundButton(
                key: const Key('send-button'),
                tooltip: widget.isGenerating
                    ? 'Parar resposta'
                    : 'Enviar mensagem',
                onPressed: sendAction,
                emphasized: sendAction != null,
                icon: Icon(
                  widget.isGenerating
                      ? OrbitIcons.stop
                      : OrbitIcons.arrowUpward,
                  size: 20,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAttachmentChips() => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final name in widget.attachments)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InputChip(
                    label: Text(name, overflow: TextOverflow.ellipsis),
                    avatar: const Icon(OrbitIcons.attachment, size: 18),
                    onDeleted: () => widget.onRemoveAttachment(name),
                  ),
                ),
            ],
          ),
        ),
      );

  Widget _buildCompactComposer({required bool canSend}) => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildAddMenu(),
          const SizedBox(width: 4),
          Expanded(
            child: KeyedSubtree(
              key: _fieldSubtreeKey,
              child: _buildMessageField(compact: true),
            ),
          ),
          const SizedBox(width: 4),
          _buildTrailingActions(
            canSend: canSend,
            key: const Key('composer-inline-actions'),
          ),
        ],
      );

  Widget _buildExpandedComposer({required bool canSend}) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.attachments.isNotEmpty) _buildAttachmentChips(),
          KeyedSubtree(
            key: _fieldSubtreeKey,
            child: _buildMessageField(compact: false),
          ),
          const SizedBox(height: 6),
          Row(
            key: const Key('composer-bottom-actions'),
            children: [
              _buildAddMenu(),
              const Spacer(),
              _buildTrailingActions(canSend: canSend),
            ],
          ),
        ],
      );

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: widget.controller,
            builder: (context, value, child) {
              final hasDraft = value.text.trim().isNotEmpty;
              final isExpanded =
                  hasDraft || widget.attachments.isNotEmpty || widget.isGenerating;
              final canSend = hasDraft || widget.attachments.isNotEmpty;
              final duration = OrbitAppleTokens.motionDuration(
                context,
                const Duration(milliseconds: 180),
              );

              return Container(
                key: const Key('composer'),
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
                decoration: BoxDecoration(
                  color: OrbitAppleTokens.composerSurface,
                  border: Border.all(color: OrbitAppleTokens.composerControl, width: 1),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.32),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: AnimatedSize(
                  duration: duration,
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.bottomCenter,
                  clipBehavior: Clip.none,
                  child: isExpanded
                      ? _buildExpandedComposer(canSend: canSend)
                      : _buildCompactComposer(canSend: canSend),
                ),
              );
            },
          ),
        ),
      );
}

class _ComposerAddMenuItem extends StatelessWidget {
  const _ComposerAddMenuItem({
    required this.icon,
    required this.label,
    this.badge,
  });

  final IconData icon;
  final String label;
  final String? badge;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 44,
        child: Row(
          children: [
            ExcludeSemantics(
              child: Icon(
                icon,
                size: 22,
                color: OrbitAppleTokens.secondaryLabel,
              ),
            ),
            const SizedBox(width: 14),
            // Expanded mantém a linha dentro dos 256 px do menu mesmo
            // com o selo "Em breve" acoplado.
            Expanded(
              child: Text(
                label,
                style: OrbitAppleTokens.body,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (badge != null) ...[
              const SizedBox(width: 10),
              Text(
                badge!,
                style: OrbitAppleTokens.caption.copyWith(
                  color: OrbitAppleTokens.tertiaryLabel,
                ),
              ),
            ],
          ],
        ),
      );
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

class _GoogleConnector {
  const _GoogleConnector({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    this.iconAsset, required this.scopes,
  });

  final String id;
  final String name;
  final String description;
  final IconData icon;
  final String? iconAsset; final List<String> scopes;
}

class _PageIntro extends StatelessWidget {
  const _PageIntro({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: OrbitAppleTokens.largeTitle),
            ),
            const SizedBox(height: 8),
            Text(description, style: OrbitAppleTokens.secondaryBody),
          ],
        ),
      );
}

enum _ConnectorFilter {
  all('Todos'),
  communication('Comunicação'),
  content('Arquivos e conteúdo'),
  connected('Conectados');

  const _ConnectorFilter(this.label);
  final String label;
}

class _ConnectorsPage extends StatefulWidget {
  const _ConnectorsPage({
    required this.connectors,
    required this.connectedServices,
    required this.accountEmail,
    required this.connectingServiceId,
    required this.onConnect,
    required this.onDisconnect,
  });

  final List<_GoogleConnector> connectors;
  final Set<String> connectedServices;
  final String? accountEmail;
  final String? connectingServiceId;
  final ValueChanged<_GoogleConnector> onConnect;
  final VoidCallback onDisconnect;

  @override
  State<_ConnectorsPage> createState() => _ConnectorsPageState();
}

class _ConnectorsPageState extends State<_ConnectorsPage> {
  final TextEditingController _searchController = TextEditingController();
  _ConnectorFilter _selectedFilter = _ConnectorFilter.all;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const communicationConnectorIds = {'gmail', 'calendar', 'contacts', 'tasks'};
    final query = _searchQuery.toLowerCase();

    final matchingConnectors = widget.connectors.where((connector) {
      if (query.isNotEmpty) {
        final matchesName = connector.name.toLowerCase().contains(query);
        final matchesDesc =
            connector.description.toLowerCase().contains(query);
        if (!matchesName && !matchesDesc) return false;
      }
      switch (_selectedFilter) {
        case _ConnectorFilter.all:
          return true;
        case _ConnectorFilter.communication:
          return communicationConnectorIds.contains(connector.id);
        case _ConnectorFilter.content:
          return !communicationConnectorIds.contains(connector.id);
        case _ConnectorFilter.connected:
          return widget.connectedServices.contains(connector.id);
      }
    }).toList();

    final showSections =
        _selectedFilter == _ConnectorFilter.all && query.isEmpty;
    final communicationConnectors = matchingConnectors
        .where((connector) => communicationConnectorIds.contains(connector.id))
        .toList();
    final contentConnectors = matchingConnectors
        .where((connector) => !communicationConnectorIds.contains(connector.id))
        .toList();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 780),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 28),
          children: [
            const _PageIntro(
              title: 'Serviços Google',
              description:
                  'Conecte apenas o que deseja consultar. Todas as permissões são somente leitura.',
            ),
            if (widget.accountEmail != null) ...[
              _ConnectedAccountCard(
                email: widget.accountEmail!,
                enabled: widget.connectingServiceId == null,
                onDisconnect: widget.onDisconnect,
              ),
              const SizedBox(height: 24),
            ],
            Container(
              decoration: BoxDecoration(
                color: OrbitAppleTokens.composerSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: OrbitAppleTokens.composerControl),
              ),
              child: TextField(
                key: const Key('connectors-search-field'),
                controller: _searchController,
                onChanged: (val) => setState(() => _searchQuery = val.trim()),
                style: OrbitAppleTokens.body.copyWith(fontSize: 15),
                cursorColor: Colors.white,
                decoration: InputDecoration(
                  hintText: 'Buscar conectores ou serviços…',
                  hintStyle:
                      OrbitAppleTokens.secondaryBody.copyWith(fontSize: 15),
                  prefixIcon: const Icon(
                    OrbitIcons.search,
                    size: 20,
                    color: OrbitAppleTokens.secondaryLabel,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          tooltip: 'Limpar busca',
                          icon: const Icon(
                            OrbitIcons.close,
                            size: 18,
                            color: OrbitAppleTokens.secondaryLabel,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final filter in _ConnectorFilter.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _buildFilterChip(
                        label: filter.label,
                        filter: filter,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (showSections) ...[
              _ConnectorSection(
                title: 'Comunicação e agenda',
                connectors: communicationConnectors,
                connectedServices: widget.connectedServices,
                connectingServiceId: widget.connectingServiceId,
                onConnect: widget.onConnect,
              ),
              const SizedBox(height: 24),
              _ConnectorSection(
                title: 'Arquivos e conteúdo',
                connectors: contentConnectors,
                connectedServices: widget.connectedServices,
                connectingServiceId: widget.connectingServiceId,
                onConnect: widget.onConnect,
              ),
            ] else if (matchingConnectors.isNotEmpty) ...[
              _ConnectorSection(
                title: _selectedFilter == _ConnectorFilter.communication
                    ? 'Comunicação e agenda'
                    : _selectedFilter == _ConnectorFilter.content
                        ? 'Arquivos e conteúdo'
                        : _selectedFilter == _ConnectorFilter.connected
                            ? 'Serviços conectados'
                            : 'Resultados (${matchingConnectors.length})',
                connectors: matchingConnectors,
                connectedServices: widget.connectedServices,
                connectingServiceId: widget.connectingServiceId,
                onConnect: widget.onConnect,
              ),
            ] else ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 36),
                child: Center(
                  child: Column(
                    children: [
                      const Icon(
                        OrbitIcons.searchOff,
                        size: 40,
                        color: OrbitAppleTokens.secondaryLabel,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Nenhum conector encontrado',
                        style: OrbitAppleTokens.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        query.isNotEmpty
                            ? 'Nenhum resultado para "$_searchQuery".'
                            : 'Nenhum conector nesta categoria.',
                        style: OrbitAppleTokens.secondaryBody,
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: OrbitAppleTokens.elevatedSurface,
                borderRadius:
                    BorderRadius.circular(OrbitAppleTokens.controlRadius),
                border: Border.all(
                  color: OrbitAppleTokens.separatorFor(context),
                ),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      OrbitIcons.lock,
                      size: 18,
                      color: OrbitAppleTokens.secondaryLabel,
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'As conexões são apenas para consulta. Os dados ainda não são usados pelas respostas demonstrativas do chat.',
                      style: OrbitAppleTokens.footnote,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required _ConnectorFilter filter,
  }) {
    final isSelected = _selectedFilter == filter;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) setState(() => _selectedFilter = filter);
      },
      showCheckmark: false,
      selectedColor: OrbitAppleTokens.primaryLabel,
      backgroundColor: OrbitAppleTokens.composerSurface,
      labelStyle: TextStyle(
        color: isSelected
            ? OrbitAppleTokens.pageBackground
            : OrbitAppleTokens.secondaryLabel,
        fontSize: 13,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isSelected ? Colors.transparent : OrbitAppleTokens.composerControl,
        ),
      ),
    );
  }
}

class _ConnectorSection extends StatelessWidget {
  const _ConnectorSection({
    required this.title,
    required this.connectors,
    required this.connectedServices,
    required this.connectingServiceId,
    required this.onConnect,
  });

  final String title;
  final List<_GoogleConnector> connectors;
  final Set<String> connectedServices;
  final String? connectingServiceId;
  final ValueChanged<_GoogleConnector> onConnect;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: OrbitAppleTokens.sectionHeader),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: OrbitAppleTokens.groupedSurface,
              borderRadius: BorderRadius.circular(OrbitAppleTokens.cardRadius),
              border: Border.all(color: OrbitAppleTokens.separatorFor(context)),
            ),
            child: Column(
              children: [
                for (var index = 0; index < connectors.length; index++) ...[
                  _ConnectorServiceRow(
                    connector: connectors[index],
                    connected: connectedServices.contains(connectors[index].id),
                    connecting: connectingServiceId == connectors[index].id,
                    enabled: connectingServiceId == null,
                    onConnect: () => onConnect(connectors[index]),
                  ),
                  if (index < connectors.length - 1)
                    Divider(
                      height: 1,
                      thickness: 1,
                      indent: 74,
                      endIndent: 16,
                      color: OrbitAppleTokens.separatorFor(context),
                    ),
                ],
              ],
            ),
          ),
        ],
      );
}

class _ConnectedAccountCard extends StatelessWidget {
  const _ConnectedAccountCard({
    required this.email,
    required this.enabled,
    required this.onDisconnect,
  });

  final String email;
  final bool enabled;
  final VoidCallback onDisconnect;

  @override
  Widget build(BuildContext context) {
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Conta Google conectada',
          style: OrbitAppleTokens.headline,
        ),
        const SizedBox(height: 2),
        Text(email, style: OrbitAppleTokens.subhead),
      ],
    );
    final action = TextButton(
      onPressed: enabled ? onDisconnect : null,
      child: const Text('Desconectar'),
    );

    return Container(
      constraints: const BoxConstraints(minHeight: OrbitAppleTokens.listRowMinHeight),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: OrbitAppleTokens.groupedSurface,
        borderRadius: BorderRadius.circular(OrbitAppleTokens.cardRadius),
        border: Border.all(color: OrbitAppleTokens.separatorFor(context)),
      ),
      child: OrbitAppleTokens.usesLargeText(context)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _ServiceIcon(icon: OrbitIcons.accountCircle),
                    const SizedBox(width: 14),
                    Expanded(child: details),
                  ],
                ),
                const SizedBox(height: 12),
                Align(alignment: Alignment.centerRight, child: action),
              ],
            )
          : Row(
              children: [
                const _ServiceIcon(icon: OrbitIcons.accountCircle),
                const SizedBox(width: 14),
                Expanded(child: details),
                action,
              ],
            ),
    );
  }
}

class _ConnectorServiceRow extends StatelessWidget {
  const _ConnectorServiceRow({
    required this.connector,
    required this.connected,
    required this.connecting,
    required this.enabled,
    required this.onConnect,
  });

  final _GoogleConnector connector;
  final bool connected;
  final bool connecting;
  final bool enabled;
  final VoidCallback onConnect;

  @override
  Widget build(BuildContext context) {
    final isLargeText = OrbitAppleTokens.usesLargeText(context);
    final status = connected ? 'Conectado' : 'Não conectado';
    final action = _ConnectorAction(
      connectorName: connector.name,
      connected: connected,
      connecting: connecting,
      enabled: enabled,
      onConnect: onConnect,
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(connector.name, style: OrbitAppleTokens.headline),
        const SizedBox(height: 3),
        Text(
          connected
              ? '$status · ${connector.description}'
              : connector.description,
          style: OrbitAppleTokens.subhead,
        ),
      ],
    );

    return Semantics(
      container: true,
      label: '${connector.name}. $status. ${connector.description}',
      child: Container(
        constraints: const BoxConstraints(minHeight: OrbitAppleTokens.listRowMinHeight),
        padding: const EdgeInsets.all(16),
        child: isLargeText
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ServiceIcon(
                        icon: connector.icon,
                        asset: connector.iconAsset,
                      ),
                      const SizedBox(width: 14),
                      Expanded(child: details),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Align(alignment: Alignment.centerRight, child: action),
                ],
              )
            : Row(
                children: [
                  _ServiceIcon(icon: connector.icon, asset: connector.iconAsset),
                  const SizedBox(width: 14),
                  Expanded(child: details),
                  const SizedBox(width: 12),
                  action,
                ],
              ),
      ),
    );
  }
}

class _ServiceIcon extends StatelessWidget {
  const _ServiceIcon({required this.icon, this.asset});

  final IconData icon;
  final String? asset;

  @override
  Widget build(BuildContext context) {
    Widget iconContent;
    if (asset == null) {
      iconContent = Icon(icon, size: 22, color: OrbitAppleTokens.primaryLabel);
    } else {
      iconContent = SizedBox(
        width: 24,
        height: 24,
        child: asset!.endsWith('.svg')
            ? SvgPicture.asset(
                asset!,
                fit: BoxFit.contain,
              )
            : Image.asset(
                asset!,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              ),
      );
    }

    return Container(
      width: OrbitAppleTokens.controlMinSize,
      height: OrbitAppleTokens.controlMinSize,
      decoration: const BoxDecoration(
        color: OrbitAppleTokens.controlSurface,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: ExcludeSemantics(
        child: SizedBox(
          width: 24,
          height: 24,
          child: Center(child: iconContent),
        ),
      ),
    );
  }
}

class _ConnectorAction extends StatelessWidget {
  const _ConnectorAction({
    required this.connectorName,
    required this.connected,
    required this.connecting,
    required this.enabled,
    required this.onConnect,
  });

  final String connectorName;
  final bool connected;
  final bool connecting;
  final bool enabled;
  final VoidCallback onConnect;

  @override
  Widget build(BuildContext context) {
    if (connecting) {
      return Semantics(
        liveRegion: true,
        label: 'Conectando serviço',
        child: SizedBox(
          width: OrbitAppleTokens.controlMinSize,
          height: OrbitAppleTokens.controlMinSize,
          child: Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: OrbitAppleTokens.accent,
              ),
            ),
          ),
        ),
      );
    }
    if (connected) {
      return Semantics(
        label: 'Conectado',
        child: SizedBox(
          height: OrbitAppleTokens.controlMinSize,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                OrbitIcons.checkCircle,
                color: OrbitAppleTokens.success,
                size: 20,
              ),
              const SizedBox(width: 6),
              const Text('Conectado', style: OrbitAppleTokens.footnote),
            ],
          ),
        ),
      );
    }
    return Semantics(
      button: true,
      label: 'Conectar $connectorName',
      child: TextButton(
        onPressed: enabled ? onConnect : null,
        child: const Text('Conectar'),
      ),
    );
  }
}

class _ModelsPage extends StatefulWidget {
  const _ModelsPage({required this.selectedModelId, required this.onSelect});

  final String selectedModelId;
  final ValueChanged<LlmModel> onSelect;

  @override
  State<_ModelsPage> createState() => _ModelsPageState();
}

class _ModelsPageState extends State<_ModelsPage> {
  @override
  void initState() {
    super.initState();
    // Marca os cartões de modelos já baixados como concluídos.
    ModelDownloadManager.instance.prefetch();
  }

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: ListView(
            key: const Key('models-list'),
            padding: const EdgeInsets.fromLTRB(20, 32, 20, 28),
            children: [
              const _PageIntro(
                title: 'Modelos de IA',
                description:
                    'Catálogo GGUF Q4_K_M escolhido para rodar com velocidade e inteligência no POCO X7 (Dimensity 7300-Ultra), sem as quantizações de 1 bit que podem falhar no aparelho. Toque em um modelo para defini-lo como padrão do chat.',
              ),
              const SizedBox(height: 18),
              const _ModelStorageCard(),
              const SizedBox(height: 22),
              for (final tier in ModelTier.values) ...[
                _ModelTierSection(
                  tier: tier,
                  selectedModelId: widget.selectedModelId,
                  onSelect: widget.onSelect,
                ),
                const SizedBox(height: 24),
              ],
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: OrbitAppleTokens.elevatedSurface,
                  borderRadius:
                      BorderRadius.circular(OrbitAppleTokens.controlRadius),
                  border: Border.all(
                    color: OrbitAppleTokens.separatorFor(context),
                  ),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExcludeSemantics(
                      child: Icon(
                        Icons.memory,
                        size: 18,
                        color: OrbitAppleTokens.secondaryLabel,
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Os modelos baixados respondem no chat 100% no aparelho — sem internet e sem conta. A escolha fica salva neste dispositivo. O download pode ser cancelado e retoma de onde parou se a conexão cair; também dá para copiar o link e usar o navegador ou o huggingface-cli.',
                        style: OrbitAppleTokens.footnote,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

class _ModelTierSection extends StatelessWidget {
  const _ModelTierSection({
    required this.tier,
    required this.selectedModelId,
    required this.onSelect,
  });

  final ModelTier tier;
  final String selectedModelId;
  final ValueChanged<LlmModel> onSelect;

  @override
  Widget build(BuildContext context) {
    final models =
        kOrbitModelCatalog.where((model) => model.tier == tier).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Semantics(
              header: true,
              child: Text(tier.label, style: OrbitAppleTokens.sectionHeader),
            ),
            const SizedBox(width: 8),
            Text(
              '${models.length} modelos',
              style: OrbitAppleTokens.caption.copyWith(
                color: OrbitAppleTokens.tertiaryLabel,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(tier.description, style: OrbitAppleTokens.footnote),
        const SizedBox(height: 10),
        for (final model in models) ...[
          _ModelCard(
            model: model,
            selected: model.id == selectedModelId,
            onTap: () => onSelect(model),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _ModelCard extends StatelessWidget {
  const _ModelCard({
    required this.model,
    required this.selected,
    required this.onTap,
  });

  final LlmModel model;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final meta = '${model.developer} · ${model.parameters} parâmetros · '
        '${model.sizeLabel}';
    return Semantics(
      key: Key('model-card-${model.id}'),
      button: true,
      selected: selected,
      label: '${model.name}, $meta. ${model.description}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(OrbitAppleTokens.cardRadius),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: OrbitAppleTokens.groupedSurface,
              borderRadius: BorderRadius.circular(OrbitAppleTokens.cardRadius),
              border: Border.all(
                color: selected
                    ? OrbitAppleTokens.accent
                    : OrbitAppleTokens.separatorFor(context),
                width: selected ? 1.6 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ModelBadge(model: model),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  model.name,
                                  style: OrbitAppleTokens.headline,
                                ),
                              ),
                              if (model.isRecommended) ...[
                                const SizedBox(width: 8),
                                const _Pill(
                                  label: 'Recomendado',
                                  icon: Icons.star,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(meta, style: OrbitAppleTokens.footnote),
                        ],
                      ),
                    ),
                    IconButton(
                      key: Key('model-copy-${model.id}'),
                      tooltip: 'Copiar link de download no Hugging Face',
                      iconSize: 18,
                      onPressed: () => _copyDownloadLink(context, model),
                      icon: const Icon(Icons.copy),
                    ),
                    if (selected)
                      const Padding(
                        padding: EdgeInsets.only(top: 12),
                        child: ExcludeSemantics(
                          child: Icon(
                            OrbitIcons.checkCircle,
                            size: 22,
                            color: OrbitAppleTokens.accent,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _Pill(label: kModelQuantizationLabel),
                    if (selected)
                      const _Pill(
                        label: 'Ativo no chat',
                        icon: Icons.auto_awesome,
                        filled: true,
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  model.description,
                  style: OrbitAppleTokens.subhead.copyWith(
                    color: OrbitAppleTokens.secondaryLabel,
                  ),
                ),
                const SizedBox(height: 12),
                ValueListenableBuilder<ModelDownloadState>(
                  valueListenable:
                      ModelDownloadManager.instance.listenable(model.id),
                  builder: (context, state, _) => _ModelDownloadControls(
                    model: model,
                    state: state,
                    selected: selected,
                    onUse: onTap,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _copyDownloadLink(BuildContext context, LlmModel model) async {
    await Clipboard.setData(ClipboardData(text: model.downloadUrl));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Link de download copiado. Cole no navegador ou no huggingface-cli.'),
        duration: Duration(seconds: 3),
      ),
    );
  }
}

class _ModelDownloadControls extends StatelessWidget {
  const _ModelDownloadControls({
    required this.model,
    required this.state,
    required this.selected,
    required this.onUse,
  });

  final LlmModel model;
  final ModelDownloadState state;
  final bool selected;
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    switch (state.status) {
      case ModelDownloadStatus.downloading:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LinearProgressIndicator(value: state.progress),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _downloadProgressLabel(state),
                    style: OrbitAppleTokens.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  key: Key('model-download-cancel-${model.id}'),
                  tooltip: 'Cancelar download',
                  iconSize: 18,
                  onPressed: () =>
                      ModelDownloadManager.instance.cancel(model.id),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ],
        );
      case ModelDownloadStatus.completed:
        return Row(
          children: [
            const Icon(
              Icons.check_circle,
              size: 18,
              color: OrbitAppleTokens.accent,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Baixado no aparelho · ${formatDownloadSize(state.totalBytes)}',
                style: OrbitAppleTokens.caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (!selected)
              TextButton.icon(
                key: Key('model-use-${model.id}'),
                onPressed: onUse,
                icon: const Icon(Icons.auto_awesome, size: 15),
                label: const Text('Usar no chat'),
              ),
            IconButton(
              key: Key('model-download-remove-${model.id}'),
              tooltip: 'Remover download',
              iconSize: 18,
              onPressed: () => ModelDownloadManager.instance.remove(model),
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        );
      case ModelDownloadStatus.error:
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 18,
              color: OrbitAppleTokens.destructive,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                state.errorMessage ?? 'Falha no download.',
                style: OrbitAppleTokens.caption,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              key: Key('model-download-retry-${model.id}'),
              tooltip: 'Tentar novamente',
              iconSize: 18,
              onPressed: () => ModelDownloadManager.instance.start(model),
              icon: const Icon(Icons.refresh),
            ),
          ],
        );
      case ModelDownloadStatus.idle:
        return FilledButton.icon(
          key: Key('model-download-${model.id}'),
          onPressed: () => ModelDownloadManager.instance.start(model),
          icon: const Icon(Icons.download, size: 18),
          label: const Text('Baixar'),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(38),
            visualDensity: VisualDensity.compact,
          ),
        );
    }
  }
}

String _downloadProgressLabel(ModelDownloadState state) {
  final received = formatDownloadSize(state.receivedBytes);
  final total = state.totalBytes > 0
      ? ' de ${formatDownloadSize(state.totalBytes)}'
      : '';
  final percent = state.progress != null
      ? ' · ${(state.progress! * 100).toStringAsFixed(0)}%'
      : '';
  final speed = state.bytesPerSecond > 0
      ? ' · ${formatDownloadSize(state.bytesPerSecond.round())}/s'
      : '';
  return '$received$total$percent$speed';
}

/// Cartão-resumo do espaço que os modelos baixados ocupam no aparelho.
class _ModelStorageCard extends StatelessWidget {
  const _ModelStorageCard();

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<DownloadOverview>(
        valueListenable: ModelDownloadManager.instance.overview,
        builder: (context, overview, _) {
          final catalogBytes = kOrbitModelCatalog.fold<int>(
            0,
            (sum, model) => sum + _modelSizeBytes(model),
          );
          final fraction = catalogBytes > 0
              ? (overview.downloadedBytes / catalogBytes).clamp(0.0, 1.0)
              : 0.0;
          final summary = overview.downloadedCount == 0
              ? 'Nenhum modelo baixado — baixe um para a IA responder no aparelho.'
              : '${overview.downloadedCount} de ${kOrbitModelCatalog.length} modelos · ${formatDownloadSize(overview.downloadedBytes)} no aparelho';
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: OrbitAppleTokens.groupedSurface,
              borderRadius: BorderRadius.circular(OrbitAppleTokens.cardRadius),
              border: Border.all(
                color: OrbitAppleTokens.separatorFor(context),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: OrbitAppleTokens.elevatedSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: OrbitAppleTokens.separatorFor(context),
                    ),
                  ),
                  child: const ExcludeSemantics(
                    child: Icon(
                      Icons.sd_storage,
                      size: 22,
                      color: OrbitAppleTokens.primaryLabel,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        summary,
                        style: OrbitAppleTokens.subhead,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: fraction,
                          minHeight: 6,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
}

/// Avatar do cartão de modelo com um ícone por nível de desempenho.
class _ModelBadge extends StatelessWidget {
  const _ModelBadge({required this.model});

  final LlmModel model;

  IconData get _icon => switch (model.tier) {
        ModelTier.fast => Icons.bolt,
        ModelTier.balanced => Icons.balance,
        ModelTier.smart => Icons.psychology,
      };

  @override
  Widget build(BuildContext context) => Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: OrbitAppleTokens.elevatedSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: OrbitAppleTokens.separatorFor(context)),
        ),
        child: ExcludeSemantics(
          child: Icon(_icon, size: 22, color: OrbitAppleTokens.primaryLabel),
        ),
      );
}

/// Etiqueta compacta usada nos cartões de modelo.
class _Pill extends StatelessWidget {
  const _Pill({required this.label, this.icon, this.filled = false});

  final String label;
  final IconData? icon;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final foreground = filled ? Colors.black : OrbitAppleTokens.secondaryLabel;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: filled
            ? OrbitAppleTokens.accent
            : OrbitAppleTokens.elevatedSurface,
        borderRadius: BorderRadius.circular(999),
        border: filled
            ? null
            : Border.all(color: OrbitAppleTokens.separatorFor(context)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: OrbitAppleTokens.caption.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Botão circular da barra superior: mesma linguagem dos círculos do
/// composer (alvo de 44pt, superfície tonal e contorno).
Widget _buildTopBarButton({
  Key? key,
  required String tooltip,
  required Widget icon,
  VoidCallback? onPressed,
  bool active = false,
}) =>
    IconButton(
      key: key,
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        minimumSize: const Size(
          OrbitAppleTokens.controlMinSize,
          OrbitAppleTokens.controlMinSize,
        ),
        padding: EdgeInsets.zero,
        backgroundColor: active
            ? OrbitAppleTokens.warning
            : OrbitAppleTokens.composerControl,
        foregroundColor: active
            ? Colors.black
            : OrbitAppleTokens.composerControlForeground,
        shape: const CircleBorder(),
        side: BorderSide(
          color: active
              ? OrbitAppleTokens.warning
              : OrbitAppleTokens.composerControlBorder,
          width: active ? 2 : 1,
        ),
      ),
      icon: icon,
    );

/// Pílula que lembra que o chat atual não será salvo.
class _AnonymousBadge extends StatelessWidget {
  const _AnonymousBadge();

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: OrbitAppleTokens.warning,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          'Anônimo',
          style: OrbitAppleTokens.caption.copyWith(
            color: Colors.black,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
}

/// Chip global de progresso enquanto um modelo está baixando em segundo
/// plano; toca para abrir a tela Modelos.
class _GlobalDownloadChip extends StatelessWidget {
  const _GlobalDownloadChip({required this.onOpenModels});

  final VoidCallback onOpenModels;

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<DownloadOverview>(
        valueListenable: ModelDownloadManager.instance.overview,
        builder: (context, overview, child) {
          if (overview.activeModelId == null) return const SizedBox.shrink();
          final total = overview.activeTotalBytes;
          final label = total > 0
              ? 'Baixando ${(overview.activeReceivedBytes / total * 100).round()}%'
              : 'Baixando…';
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Semantics(
              button: true,
              label: '$label. Abrir tela de modelos',
              child: InkWell(
                key: const Key('global-download-chip'),
                borderRadius: BorderRadius.circular(999),
                onTap: onOpenModels,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: OrbitAppleTokens.composerControl,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: OrbitAppleTokens.composerControlBorder,
                    ),
                  ),
                  child: Text(
                    label,
                    style: OrbitAppleTokens.caption.copyWith(
                      color: OrbitAppleTokens.composerControlForeground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
}

/// Chip sobre o composer quando o modelo escolhido já está no aparelho.
class _ModelReadyChip extends StatelessWidget {
  const _ModelReadyChip({required this.model, required this.onOpenModels});

  final LlmModel model;
  final VoidCallback onOpenModels;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: '${model.name} pronto para responder offline. '
            'Abrir tela de modelos',
        child: InkWell(
          key: const Key('model-ready-chip'),
          borderRadius: BorderRadius.circular(OrbitAppleTokens.controlRadius),
          onTap: onOpenModels,
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: OrbitAppleTokens.groupedSurface,
              borderRadius:
                  BorderRadius.circular(OrbitAppleTokens.controlRadius),
              border:
                  Border.all(color: OrbitAppleTokens.separatorFor(context)),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: OrbitAppleTokens.primaryLabel,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${model.name} · pronto offline',
                    style: OrbitAppleTokens.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_right,
                  size: 18,
                  color: OrbitAppleTokens.secondaryLabel,
                ),
              ],
            ),
          ),
        ),
      );
}

/// Cartão de sugestão da tela inicial: toca e preenche o composer.
class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({
    required this.label,
    required this.prompt,
    required this.icon,
    required this.onSelected,
  });

  final String label;
  final String prompt;
  final IconData icon;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: '$label. Preencher o composer',
        child: InkWell(
          borderRadius: BorderRadius.circular(OrbitAppleTokens.cardRadius),
          onTap: onSelected,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: OrbitAppleTokens.groupedSurface,
              borderRadius: BorderRadius.circular(OrbitAppleTokens.cardRadius),
              border: Border.all(color: OrbitAppleTokens.homeOutline),
            ),
            child: Row(
              children: [
                Icon(icon, size: 18, color: OrbitAppleTokens.secondaryLabel),
                const SizedBox(width: 12),
                Expanded(child: Text(label, style: OrbitAppleTokens.callout)),
                const Icon(
                  Icons.keyboard_arrow_right,
                  size: 18,
                  color: OrbitAppleTokens.tertiaryLabel,
                ),
              ],
            ),
          ),
        ),
      );
}

/// Linha de conversa recente na tela inicial.
class _RecentConversationRow extends StatelessWidget {
  const _RecentConversationRow({
    required this.conversation,
    required this.onTap,
  });

  final Conversation conversation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final date = conversation.updatedAt;
    final stamp = '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
    return Semantics(
      button: true,
      label: 'Abrir conversa ${conversation.title}',
      child: InkWell(
        borderRadius: BorderRadius.circular(OrbitAppleTokens.controlRadius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: Row(
            children: [
              const Icon(
                OrbitIcons.chat,
                size: 16,
                color: OrbitAppleTokens.secondaryLabel,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  conversation.title,
                  style: OrbitAppleTokens.sidebarConversation,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(stamp, style: OrbitAppleTokens.caption),
            ],
          ),
        ),
      ),
    );
  }
}

/// Aviso no chat quando o modelo escolhido ainda não foi baixado.
class _DemoModelBanner extends StatelessWidget {
  const _DemoModelBanner({required this.model, required this.onOpenModels});

  final LlmModel model;
  final VoidCallback onOpenModels;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: BoxDecoration(
          color: OrbitAppleTokens.groupedSurface,
          borderRadius: BorderRadius.circular(OrbitAppleTokens.controlRadius),
          border: Border.all(color: OrbitAppleTokens.separatorFor(context)),
        ),
        child: Row(
          children: [
            const ExcludeSemantics(
              child: Icon(
                Icons.info_outline,
                size: 18,
                color: OrbitAppleTokens.secondaryLabel,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Modo demonstração: baixe ${model.name} para a IA responder no aparelho.',
                style: OrbitAppleTokens.caption,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            TextButton(
              key: const Key('demo-banner-download'),
              onPressed: onOpenModels,
              child: const Text('Baixar modelo'),
            ),
          ],
        ),
      );
}

/// Interpreta o [LlmModel.sizeLabel] ('533 MB', '1,9 GB') em bytes.
int _modelSizeBytes(LlmModel model) {
  final match = RegExp(r'([\d.,]+)\s*(MB|GB)').firstMatch(model.sizeLabel);
  if (match == null) return 0;
  final value = double.tryParse(match.group(1)!.replaceAll(',', '.')) ?? 0;
  final unit = match.group(2) == 'GB' ? 1024 * 1024 * 1024 : 1024 * 1024;
  return (value * unit).round();
}

class _ArchivePage extends StatelessWidget {
  const _ArchivePage({
    required this.conversations,
    required this.onRestore,
    required this.onDelete,
  });

  final List<Conversation> conversations;
  final ValueChanged<Conversation> onRestore;
  final ValueChanged<Conversation> onDelete;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateUtils.dateOnly(now);
    final sevenDaysAgo = today.subtract(const Duration(days: 7));
    final groups = <String, List<Conversation>>{
      'Hoje': [],
      'Últimos 7 dias': [],
      'Anteriores': [],
    };
    for (final conversation in conversations) {
      final updatedDate = DateUtils.dateOnly(conversation.updatedAt);
      final title = updatedDate == today
          ? 'Hoje'
          : updatedDate.isAfter(sevenDaysAgo)
              ? 'Últimos 7 dias'
              : 'Anteriores';
      groups[title]!.add(conversation);
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 780),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 28),
          children: [
            const _PageIntro(
              title: 'Conversas arquivadas',
              description:
                  'Guarde conversas fora da lista principal e restaure-as quando precisar.',
            ),
            if (conversations.isEmpty)
              const _ArchiveEmptyState()
            else
              for (final entry in groups.entries)
                if (entry.value.isNotEmpty) ...[
                  Semantics(
                    header: true,
                    child: Text(
                      entry.key,
                      style: OrbitAppleTokens.sectionHeader,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final conversation in entry.value) ...[
                    _ArchiveConversationRow(
                      conversation: conversation,
                      onRestore: () => onRestore(conversation),
                      onDelete: () => onDelete(conversation),
                    ),
                    const SizedBox(height: 8),
                  ],
                  const SizedBox(height: 12),
                ],
          ],
        ),
      ),
    );
  }
}

class _ArchiveEmptyState extends StatelessWidget {
  const _ArchiveEmptyState();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: OrbitAppleTokens.groupedSurface,
          borderRadius: BorderRadius.circular(OrbitAppleTokens.cardRadius),
          border: Border.all(color: OrbitAppleTokens.separatorFor(context)),
        ),
        child: const Column(
          children: [
            ExcludeSemantics(
              child: Icon(
                OrbitIcons.archive,
                size: 36,
                color: OrbitAppleTokens.secondaryLabel,
              ),
            ),
            SizedBox(height: 12),
            Text('Nenhuma conversa arquivada.', style: OrbitAppleTokens.title3),
            SizedBox(height: 6),
            Text(
              'As conversas arquivadas aparecerão aqui.',
              style: OrbitAppleTokens.subhead,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
}

class _ArchiveConversationRow extends StatelessWidget {
  const _ArchiveConversationRow({
    required this.conversation,
    required this.onRestore,
    required this.onDelete,
  });

  final Conversation conversation;
  final VoidCallback onRestore;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final actions = Wrap(
      spacing: 4,
      children: [
        Semantics(
          button: true,
          label: 'Restaurar conversa ${conversation.title}',
          child: IconButton(
            tooltip: 'Restaurar conversa',
            onPressed: onRestore,
            icon: const Icon(OrbitIcons.unarchive),
          ),
        ),
        Semantics(
          button: true,
          label: 'Excluir conversa ${conversation.title}',
          child: IconButton(
            tooltip: 'Excluir conversa',
            color: OrbitAppleTokens.destructive,
            onPressed: onDelete,
            icon: const Icon(OrbitIcons.delete),
          ),
        ),
      ],
    );

    return Semantics(
      container: true,
      label: '${conversation.title}, ${conversation.turns.length} mensagens',
      child: Container(
        constraints: const BoxConstraints(minHeight: OrbitAppleTokens.listRowMinHeight),
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        decoration: BoxDecoration(
          color: OrbitAppleTokens.groupedSurface,
          borderRadius: BorderRadius.circular(OrbitAppleTokens.cardRadius),
          border: Border.all(color: OrbitAppleTokens.separatorFor(context)),
        ),
        child: OrbitAppleTokens.usesLargeText(context)
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ArchiveConversationDetails(conversation: conversation),
                  const SizedBox(height: 12),
                  Align(alignment: Alignment.centerRight, child: actions),
                ],
              )
            : Row(
                children: [
                  Expanded(
                    child: _ArchiveConversationDetails(conversation: conversation),
                  ),
                  const SizedBox(width: 8),
                  actions,
                ],
              ),
      ),
    );
  }
}

class _ArchiveConversationDetails extends StatelessWidget {
  const _ArchiveConversationDetails({required this.conversation});

  final Conversation conversation;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _ServiceIcon(icon: OrbitIcons.archive),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(conversation.title, style: OrbitAppleTokens.headline),
                const SizedBox(height: 3),
                Text(
                  '${conversation.turns.length} mensagens',
                  style: OrbitAppleTokens.subhead,
                ),
              ],
            ),
          ),
        ],
      );
}
