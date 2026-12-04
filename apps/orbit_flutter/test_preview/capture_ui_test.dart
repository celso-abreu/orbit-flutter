// Arnês de captura de UI real do Orbit.
//
// Não faz parte da suíte (`flutter test test`): só roda no workflow
// `.github/workflows/design-captures.yml`, com
// `flutter test test_preview --update-goldens`.
//
// As imagens são desenhadas pelo renderizador do Flutter, com os widgets,
// tokens, fontes e ícones do app. O que este arquivo monta é a moldura da
// tela — sidebar de 304 px, cabeçalho de 64 px e página — usando os mesmos
// widgets de produção (`OrbitSidebar`, `WorkspaceHeader`, `WelcomePanel`,
// `ConversationView`, `ConnectorsPage`, `ArchivePage`, `OrbitComposer`). O
// app inteiro também é montado nos casos em que a navegação é o objeto da
// captura (home, login, convidado, drawer, erro de histórico).

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_flutter/models/conversation.dart';
import 'package:orbit_flutter/models/google_service.dart';
import 'package:orbit_flutter/navigation/orbit_destination.dart';
import 'package:orbit_flutter/orbit_apple_tokens.dart';
import 'package:orbit_flutter/screens/archive_page.dart';
import 'package:orbit_flutter/screens/connectors_page.dart';
import 'package:orbit_flutter/screens/conversation_view.dart';
import 'package:orbit_flutter/screens/google_sign_in_screen.dart';
import 'package:orbit_flutter/screens/orbit_auth_gate.dart';
import 'package:orbit_flutter/screens/orbit_shell.dart';
import 'package:orbit_flutter/screens/welcome_panel.dart';
import 'package:orbit_flutter/screens/widgets/composer.dart';
import 'package:orbit_flutter/services/conversation_store.dart';
import 'package:orbit_flutter/services/orbit_auth_service.dart';
import 'package:orbit_flutter/theme/orbit_theme.dart';
import 'package:orbit_flutter/widgets/orbit_sidebar.dart';
import 'package:orbit_flutter/widgets/workspace_header.dart';

/// Pasta de saída relativa a `apps/orbit_flutter`. O comparador de golden
/// resolve caminhos a partir de `test_preview/`, daí o `../`.
const String _out = '../design/captures';

const String _textFamily = 'OrbitPreviewSans';
const double _pixelRatio = 1;

const OrbitAuthUser _user = OrbitAuthUser(
  uid: 'preview-user',
  email: 'pessoa@example.com',
  displayName: 'Pessoa',
);

void main() {
  setUpAll(() async {
    for (final entry in _fontAssets.entries) {
      for (final asset in entry.value) {
        await _loadFontAsset(asset, entry.key);
      }
    }
    final textFont = await _loadSystemTextFont();
    final materialIcons = await _loadMaterialIconsFont();
    Directory('../design/captures').createSync(recursive: true);
    debugPrint('[capturas] texto: $textFont');
    debugPrint('[capturas] MaterialIcons: $materialIcons');
  });

  group('login', () {
    testWidgets('00 fonte aplicada', (tester) async {
      // Nenhum texto pode sair como "bloco": rótulos de botão usam o estilo
      // padrão do tema, então a família precisa ser injetada nele.
      await _pump(tester, _screen(_login()), size: const Size(1440, 900));
      // O título da AppBar do shell é `title3` (token sem família): vale o
      // mesmo teste do rótulo de botão.
      final label = tester.widget<Text>(find.text('Continuar com Google'));
      final style = DefaultTextStyle.of(
        tester.element(find.text('Continuar com Google')),
      ).style;
      debugPrint(
        '[capturas] fonte do rótulo: texto=${label.style?.fontFamily} '
        'herdada=${style.fontFamily} tema=${_theme().textTheme.bodyMedium?.fontFamily}',
      );
      expect(
        label.style?.fontFamily ?? style.fontFamily,
        _textFamily,
        reason: 'rótulos precisam usar a família carregada, senão saem em '
            'blocos na captura',
      );
    });

    testWidgets('01', (tester) async {
      await _pump(tester, _screen(_login()), size: const Size(1440, 900));
      await _shot(tester, '01-login-desktop');
      await _pump(tester, _screen(_login()), size: const Size(834, 1112));
      await _shot(tester, '01-login-tablet');
      await _pump(tester, _screen(_login()), size: const Size(390, 844));
      await _shot(tester, '01-login-mobile');
    });

    testWidgets('02 provedor indisponível e erro', (tester) async {
      await _pump(
        tester,
        _screen(
          GoogleSignInScreen(
            authService: const _FakeAuthService(
              signInUnavailable:
                  'OAuth Google não configurado. Configure o client ID Web.',
            ),
            onContinueAsGuest: null,
          ),
        ),
        size: const Size(1440, 900),
      );
      await _shot(tester, '02-login-indisponivel');

      await _pump(
        tester,
        _screen(
          GoogleSignInScreen(
            authService: const _FakeAuthService(failSignIn: true),
            onContinueAsGuest: () {},
          ),
        ),
        size: const Size(1440, 900),
      );
      await tester.tap(find.byKey(const Key('google-sign-in-button')));
      await tester.pumpAndSettle();
      await _shot(tester, '02-login-erro');
    });

    testWidgets('03 entrada como convidado', (tester) async {
      await _pump(
        tester,
        _gate(user: null),
        size: const Size(1440, 900),
        settle: false,
      );
      await tester.tap(find.byKey(const Key('continue-as-guest-button')));
      await tester.pumpAndSettle();
      await _shot(tester, '03-convidado-desktop');
      await _pump(
        tester,
        _gate(user: null),
        size: const Size(390, 844),
        settle: false,
      );
      await tester.tap(find.byKey(const Key('continue-as-guest-button')));
      await tester.pumpAndSettle();
      await _shot(tester, '03-convidado-mobile');
    });
  });

  group('home', () {
    testWidgets('04b título da AppBar usa a família carregada', (tester) async {
      await _pump(tester, _gate(), size: const Size(390, 844));
      final title = find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Orbit'),
      );
      final inherited = DefaultTextStyle.of(tester.element(title)).style;
      final resolved = inherited.merge(
        tester.widget<Text>(title).style,
      );
      debugPrint('[capturas] título: ${resolved.fontSize}px '
          'família=${resolved.fontFamily}');
      expect(
        resolved.fontFamily,
        _textFamily,
        reason: 'o título da AppBar usa OrbitAppleTokens.title3, que não declara '
            'família; no arnês ele precisa herdar a família carregada',
      );
    });

    testWidgets('04 home vazia', (tester) async {
      await _pump(tester, _gate(), size: const Size(1440, 900));
      await _shot(tester, '04-home-vazia-desktop');
      await _pump(tester, _gate(), size: const Size(1920, 1080));
      await _shot(tester, '04-home-vazia-1920');
      await _pump(tester, _gate(), size: const Size(834, 1112));
      await _shot(tester, '04-home-vazia-tablet');
      await _pump(tester, _gate(), size: const Size(390, 844));
      await _shot(tester, '04-home-vazia-mobile');
      await _pump(tester, _gate(), size: const Size(320, 640));
      await _shot(tester, '04-home-vazia-mobile-320');
    });

    testWidgets('05 home com histórico', (tester) async {
      final store = _MemoryConversationStore(conversations: _seed());
      await _pump(
        tester,
        _PreviewApp(
          store: store,
          authService: const _FakeAuthService(user: _user),
        ),
        size: const Size(1440, 900),
      );

      // BUG REAL (reportado): `OrbitShell` carrega o histórico em
      // `_loadConversations`, mas o `FutureBuilder` reconstrói apenas a própria
      // subárvore; `activeConversations` foi calculado antes, no primeiro
      // build. A lista só aparece depois de qualquer `setState` (novo chat,
      // alternar sidebar...). Confirmado aqui: o store tem 5 itens e a sidebar
      // recebe 0 até o primeiro `setState`.
      var sidebar = tester.widget<OrbitSidebar>(find.byType(OrbitSidebar));
      debugPrint('[capturas] antes do setState: ${sidebar.conversations.length}');

      // Contorna sem tocar no app: alternar a sidebar dispara `setState`.
      await tester.tap(find.byTooltip('Ocultar barra lateral'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Mostrar barra lateral'));
      await tester.pumpAndSettle();

      sidebar = tester.widget<OrbitSidebar>(find.byType(OrbitSidebar));
      debugPrint('[capturas] depois do setState: ${sidebar.conversations.length}');
      expect(sidebar.conversations, hasLength(5));
      await _shot(tester, '05-home-historico');
      await _shot(tester, '05-home-historico-mobile', size: const Size(390, 844));
    });
  });

  group('conversa', () {
    testWidgets('06 conversa', (tester) async {
      await _pump(tester, _conversationPage(), size: const Size(1440, 900));
      await _shot(tester, '06-conversa-desktop');
      await _pump(tester, _conversationPage(), size: const Size(834, 1112));
      await _shot(tester, '06-conversa-tablet');
      await _pump(
        tester,
        _mobile(
          ConversationView(
            conversation: _seed().firstWhere((item) => item.id == 'c1'),
            generatingTurnId: null,
          ),
          title: 'Revisar arquitetura do app',
          scaffoldKey: GlobalKey<ScaffoldState>(),
          selectedId: 'c1',
        ),
        size: const Size(390, 844),
      );
      await _shot(tester, '06-conversa-mobile');
    });

    testWidgets('07 composer expandido', (tester) async {
      await _pump(
        tester,
        _conversationPage(draft: 'E o shell?'),
        size: const Size(1440, 900),
      );
      await _shot(tester, '07-composer-expandido');
      await _pump(
        tester,
        _mobile(
          const SizedBox.shrink(),
          title: 'Orbit',
          scaffoldKey: GlobalKey<ScaffoldState>(),
        ),
        size: const Size(390, 844),
      );
      await _shot(tester, '07-composer-mobile');
    });

    testWidgets('08 gerando resposta', (tester) async {
      await _pump(
        tester,
        _conversationPage(generating: true),
        size: const Size(1440, 900),
        settle: false,
      );
      await _shot(tester, '08-gerando-desktop', settle: false);
      await _pump(
        tester,
        _mobile(
          ConversationView(
            conversation: _seed().firstWhere((item) => item.id == 'c1'),
            generatingTurnId: _seed().first.turns.last.id,
          ),
          title: 'Revisar arquitetura do app',
          scaffoldKey: GlobalKey<ScaffoldState>(),
          selectedId: 'c1',
        ),
        size: const Size(390, 844),
        settle: false,
      );
      await _shot(tester, '08-gerando-mobile', settle: false);
    });

    testWidgets('09 anexo no composer', (tester) async {
      await _pump(
        tester,
        _conversationPage(
          attachments: const ['arquitetura.md', 'captura-home.png'],
        ),
        size: const Size(1440, 900),
      );
      await _shot(tester, '09-anexos-composer');
    });
  });

  group('menus', () {
    testWidgets('10 menu da conversa', (tester) async {
      await _pump(tester, _conversationPage(), size: const Size(1440, 900));
      await tester.tap(find.byTooltip('Ações da conversa').first);
      await tester.pumpAndSettle();
      await _shot(tester, '10-menu-conversa');
    });

    testWidgets('11 menu da conta', (tester) async {
      await _pump(tester, _gate(seeded: true), size: const Size(1440, 900));
      await tester.tap(find.byKey(const Key('account-menu')));
      await tester.pumpAndSettle();
      await _shot(tester, '11-menu-conta');
    });

    testWidgets('12 menu do composer', (tester) async {
      await _pump(tester, _conversationPage(), size: const Size(1440, 900));
      await tester.tap(find.byKey(const Key('composer-add-menu')));
      await tester.pumpAndSettle();
      await _shot(tester, '12-menu-composer');
    });
  });

  group('páginas', () {
    testWidgets('13 conectores', (tester) async {
      await _pump(tester, _connectorsPage(), size: const Size(1440, 1200));
      await _shot(tester, '13-conectores-desktop');
      await _pump(
        tester,
        _mobile(
          ConnectorsPage(
            connectors: googleServices,
            connectedServices: const {},
            accountEmail: null,
            connectingServiceId: null,
            onConnect: (_) {},
            onDisconnect: () {},
          ),
          title: 'Conectores',
          composer: false,
          page: OrbitDestination.connectors,
          scaffoldKey: GlobalKey<ScaffoldState>(),
        ),
        size: const Size(390, 844),
      );
      await _shot(tester, '13-conectores-mobile');
    });

    testWidgets('14 conectores: busca, vazio e filtro', (tester) async {
      await _pump(tester, _connectorsPage(), size: const Size(1440, 1200));
      await tester.enterText(
        find.byKey(const Key('connectors-search-field')),
        'drive',
      );
      await tester.pumpAndSettle();
      await _shot(tester, '14-conectores-busca');

      await tester.enterText(
        find.byKey(const Key('connectors-search-field')),
        'zzz',
      );
      await tester.pumpAndSettle();
      await _shot(tester, '14-conectores-busca-sem-resultado');

      await tester.enterText(
        find.byKey(const Key('connectors-search-field')),
        '',
      );
      await tester.pumpAndSettle();
      final chip = find.text('Comunicação');
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
      await _shot(tester, '14-conectores-filtro');
    });

    testWidgets('15 conectores: conta conectada', (tester) async {
      await _pump(
        tester,
        _connectorsPage(connected: true),
        size: const Size(1440, 1200),
      );
      await _shot(tester, '15-conectores-conta');
    });

    testWidgets('16 arquivados', (tester) async {
      await _pump(tester, _archivePage(), size: const Size(1440, 900));
      await _shot(tester, '16-arquivados-desktop');
      await _pump(
        tester,
        _mobile(
          ArchivePage(
            conversations: _seed().where((item) => item.isArchived).toList(),
            onRestore: (_) {},
            onDelete: (_) {},
          ),
          title: 'Arquivadas',
          composer: false,
          page: OrbitDestination.archives,
          scaffoldKey: GlobalKey<ScaffoldState>(),
        ),
        size: const Size(390, 844),
      );
      await _shot(tester, '16-arquivados-mobile');
    });

    testWidgets('17 arquivados vazio', (tester) async {
      await _pump(
        tester,
        _archivePage(conversations: const []),
        size: const Size(1440, 900),
      );
      await _shot(tester, '17-arquivados-vazio');
    });
  });

  group('drawer e estados', () {
    testWidgets('18 drawer mobile', (tester) async {
      await _pump(tester, _gate(seeded: true), size: const Size(390, 844));
      // Mesmo contorno do teste 05: a lista só chega à sidebar após setState.
      await tester.tap(find.byKey(const Key('anonymous-chat-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('anonymous-chat-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Abrir navegação'));
      await tester.pumpAndSettle();
      await _shot(tester, '18-drawer-mobile');

      await tester.tap(find.byTooltip('Buscar conversas'));
      await tester.pumpAndSettle();
      await _shot(tester, '18-drawer-busca');

      await tester.enterText(find.byType(TextField).first, 'plano');
      await tester.pumpAndSettle();
      await _shot(tester, '18-drawer-busca-resultado');

      await tester.enterText(find.byType(TextField).first, 'zzz');
      await tester.pumpAndSettle();
      await _shot(tester, '18-drawer-busca-vazia');
    });

    testWidgets('19 anônimo', (tester) async {
      await _pump(tester, _gate(seeded: true), size: const Size(1440, 900));
      await tester.tap(find.byTooltip('Ocultar barra lateral'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Mostrar barra lateral'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('anonymous-chat-button-desktop')));
      await tester.pumpAndSettle();
      await _shot(tester, '19-anonimo-desktop');
      await _pump(tester, _gate(seeded: true), size: const Size(390, 844));
      await tester.tap(find.byKey(const Key('anonymous-chat-button')));
      await tester.pumpAndSettle();
      await _shot(tester, '19-anonimo-mobile');
    });

    testWidgets('20 sidebar oculta', (tester) async {
      await _pump(tester, _gate(seeded: true), size: const Size(1440, 900));
      await tester.tap(find.byTooltip('Ocultar barra lateral'));
      await tester.pumpAndSettle();
      await _shot(tester, '20-sidebar-oculta');
    });

    testWidgets('21 erro ao carregar histórico', (tester) async {
      await _pump(
        tester,
        _screen(OrbitShell(store: _FailingConversationStore())),
        size: const Size(1440, 900),
      );
      await _shot(tester, '21-erro-historico');
    });
  });
}

// ---------------------------------------------------------------------------
// Montagem
// ---------------------------------------------------------------------------

Widget _screen(Widget child) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: _theme(),
  home: child,
);

/// App completo com autenticação falsa (gate → shell).
Widget _gate({OrbitAuthUser? user = _user, bool seeded = false}) => _PreviewApp(
  store: _MemoryConversationStore(
    conversations: seeded ? _seed() : const [],
  ),
  authService: _FakeAuthService(user: user),
);

Widget _login() => GoogleSignInScreen(
  authService: const _FakeAuthService(),
  onContinueAsGuest: () {},
);

/// Moldura de desktop: sidebar + cabeçalho + página.
Widget _desktop(
  Widget content, {
  OrbitDestination page = OrbitDestination.home,
  String title = 'Orbit',
  List<Conversation> conversations = const [],
  String? selectedId,
  bool anonymous = false,
  bool sidebar = true,
}) => _screen(
  Scaffold(
    backgroundColor: OrbitAppleTokens.pageBackground,
    body: Row(
      children: [
        if (sidebar) ...[
          SizedBox(
            width: 304,
            child: OrbitSidebar(
              conversations: conversations,
              selectedConversationId: selectedId,
              page: page,
              authUser: _user,
              isGuest: false,
              onNewChat: () {},
              onSelectConversation: (_) {},
              onSelectPage: (_) {},
              onConversationAction: (_, _) {},
            ),
          ),
          const VerticalDivider(width: 1, thickness: 1),
        ],
        Expanded(
          child: Column(
            children: [
              WorkspaceHeader(
                title: title,
                conversation: page == OrbitDestination.home && selectedId != null
                    ? _seed().firstWhere((item) => item.id == selectedId)
                    : null,
                isWorkspaceScreen: page == OrbitDestination.home,
                sidebarVisible: sidebar,
                isAnonymousChat: anonymous,
                onToggleSidebar: () {},
                onToggleAnonymous: () {},
                onBack: () {},
                onConversationAction: (_, _) {},
              ),
              Expanded(child: content),
            ],
          ),
        ),
      ],
    ),
  ),
);

/// Moldura compacta: AppBar de 60 px (menu + título) + conteúdo + drawer com a
/// sidebar real. Mesmo desenho do shell em telas < 900 px.
Widget _mobile(
  Widget content, {
  String title = 'Orbit',
  bool composer = true,
  OrbitDestination page = OrbitDestination.home,
  required GlobalKey<ScaffoldState> scaffoldKey,
  String? selectedId,
}) => _screen(
  Scaffold(
    key: scaffoldKey,
    backgroundColor: OrbitAppleTokens.pageBackground,
    drawerEnableOpenDragGesture: false,
    drawer: Drawer(
      width: 352,
      backgroundColor: OrbitAppleTokens.sidebarBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
      ),
      child: SafeArea(
        child: OrbitSidebar(
          conversations: _seed().where((item) => !item.isArchived).toList(),
          selectedConversationId: selectedId,
          page: page,
          authUser: _user,
          isGuest: false,
          onNewChat: () {},
          onSelectConversation: (_) {},
          onSelectPage: (_) {},
          onConversationAction: (_, _) {},
        ),
      ),
    ),
    appBar: AppBar(
      toolbarHeight: 60,
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      leading: IconButton(
        tooltip: 'Abrir navegação',
        onPressed: () => scaffoldKey.currentState?.openDrawer(),
        icon: const Icon(Icons.menu),
      ),
    ),
    body: Column(
      children: [
        Expanded(child: content),
        if (composer)
          SafeArea(top: false, child: _composer()),
      ],
    ),
  ),
);

Widget _conversationPage({
  bool generating = false,
  String draft = '',
  List<String> attachments = const [],
}) {
  final conversation = _seed().firstWhere((item) => item.id == 'c1');
  return _desktop(
    Column(
      children: [
        Expanded(
          child: ConversationView(
            conversation: conversation,
            generatingTurnId: generating ? conversation.turns.last.id : null,
          ),
        ),
        SafeArea(
          top: false,
          child: _composer(
            generating: generating,
            draft: draft,
            attachments: attachments,
          ),
        ),
      ],
    ),
    title: conversation.title,
    conversations: _seed().where((item) => !item.isArchived).toList(),
    selectedId: conversation.id,
  );
}

Widget _composer({
  bool generating = false,
  String draft = '',
  List<String> attachments = const [],
}) {
  final controller = TextEditingController(text: draft);
  final focusNode = FocusNode();
  addTearDown(controller.dispose);
  addTearDown(focusNode.dispose);
  return OrbitComposer(
    controller: controller,
    focusNode: focusNode,
    attachments: attachments,
    isGenerating: generating,
    onAttach: () {},
    onVoiceInput: () {},
    onOpenConnectors: () {},
    onRemoveAttachment: (_) {},
    onSend: () {},
    onStop: () {},
  );
}

Widget _connectorsPage({bool connected = false}) => _desktop(
  ConnectorsPage(
    connectors: googleServices,
    connectedServices: connected ? const {'gmail'} : const {},
    accountEmail: connected ? 'pessoa@example.com' : null,
    connectingServiceId: null,
    onConnect: (_) {},
    onDisconnect: () {},
  ),
  page: OrbitDestination.connectors,
  title: 'Conectores',
  conversations: _seed().where((item) => !item.isArchived).toList(),
);

Widget _archivePage({List<Conversation>? conversations}) => _desktop(
  ArchivePage(
    conversations:
        conversations ??
        _seed().where((item) => item.isArchived).toList(),
    onRestore: (_) {},
    onDelete: (_) {},
  ),
  page: OrbitDestination.archives,
  title: 'Arquivadas',
  conversations: _seed().where((item) => !item.isArchived).toList(),
);

/// App completo com o tema do preview.
class _PreviewApp extends StatelessWidget {
  const _PreviewApp({required this.store, required this.authService});

  final ConversationStore store;
  final OrbitAuthService authService;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Orbit',
    debugShowCheckedModeBanner: false,
    theme: _theme(),
    home: OrbitAuthGate(
      store: store,
      authService: authService,
      storeForUser: (user) => store,
    ),
  );
}

/// Tema do app com a família de texto carregada no arnês.
///
/// Os estilos do app (`OrbitAppleTokens.*`) não declaram família e por isso
/// herdam a do tema. No arnês isso precisa valer também para os estilos
/// próprios de botões, chip, menu e snackbar, que o app define por token.
ThemeData _theme({String fallbackFamily = _textFamily}) {
  // Título da AppBar e estilos equivalentes usam tokens declarados com cor e
  // tamanho, sem família. Sem o fallback do tema eles sairiam em "blocos".
  final base = buildOrbitTheme().copyWith(
    typography: Typography.material2021(
      platform: TargetPlatform.linux,
      black: const TextTheme(),
      white: const TextTheme().apply(fontFamily: fallbackFamily),
    ),
  );
  final themed = base.copyWith(
    textTheme: base.textTheme.apply(fontFamily: _textFamily),
    primaryTextTheme: base.primaryTextTheme.apply(fontFamily: _textFamily),
    // `OrbitAppleTokens.*` não declara família; no app ela vem do texto do
    // Material. No arnês o padrão precisa carregar a família registrada.
    appBarTheme: base.appBarTheme.copyWith(
      titleTextStyle: base.appBarTheme.titleTextStyle?.copyWith(
        fontFamily: _textFamily,
      ),
    ),
  );
  return themed.copyWith(
    filledButtonTheme: FilledButtonThemeData(
      style: themed.filledButtonTheme.style?.copyWith(
        textStyle: WidgetStatePropertyAll(
          (themed.filledButtonTheme.style?.textStyle?.resolve({}) ??
                  OrbitAppleTokens.headline)
              .copyWith(fontFamily: _textFamily),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: themed.textButtonTheme.style?.copyWith(
        textStyle: WidgetStatePropertyAll(
          (themed.textButtonTheme.style?.textStyle?.resolve({}) ??
                  OrbitAppleTokens.headline)
              .copyWith(fontFamily: _textFamily),
        ),
      ),
    ),
    popupMenuTheme: themed.popupMenuTheme.copyWith(
      textStyle: (themed.popupMenuTheme.textStyle ??
              OrbitAppleTokens.callout)
          .copyWith(fontFamily: _textFamily),
    ),
    snackBarTheme: themed.snackBarTheme.copyWith(
      contentTextStyle:
          (themed.snackBarTheme.contentTextStyle ??
                  OrbitAppleTokens.callout)
              .copyWith(fontFamily: _textFamily),
    ),
    chipTheme: themed.chipTheme.copyWith(
      labelStyle: (themed.chipTheme.labelStyle ?? OrbitAppleTokens.footnote)
          .copyWith(fontFamily: _textFamily),
    ),
  );
}

// ---------------------------------------------------------------------------
// Captura
// ---------------------------------------------------------------------------

Future<void> _pump(
  WidgetTester tester,
  Widget app, {
  required Size size,
  bool settle = true,
}) async {
  tester.view.devicePixelRatio = _pixelRatio;
  tester.view.physicalSize = size * _pixelRatio;
  addTearDown(tester.view.reset);
  // Chave única por montagem: sem isso o Flutter reaproveita o elemento do
  // teste anterior (o gate manteria o modo convidado, por exemplo).
  await tester.pumpWidget(KeyedSubtree(key: UniqueKey(), child: app));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    // Estados com animação contínua (spinner de geração, carregamento da
    // sessão) nunca "assentam"; avança alguns frames fixos.
    for (var index = 0; index < 8; index++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }
}

Future<void> _shot(
  WidgetTester tester,
  String name, {
  Size? size,
  bool settle = true,
}) async {
  if (size != null) {
    tester.view.physicalSize = size * _pixelRatio;
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      for (var index = 0; index < 8; index++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
    }
  }
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('$_out/$name.png'),
  );
}

// ---------------------------------------------------------------------------
// Fontes
// ---------------------------------------------------------------------------

const Map<String, List<String>> _fontAssets = {
  'OrbitLuminousSymbols': ['assets/fonts/orbit_luminous_symbols.ttf'],
  'OrbitGoogleSymbols': ['assets/fonts/orbit_google_symbols.ttf'],
};

Future<void> _loadFontAsset(String asset, String family) async {
  final data = await rootBundle.load(asset);
  final copy = ByteData.sublistView(
    Uint8List.fromList(data.buffer.asUint8List()),
  );
  final loader = FontLoader(family)..addFont(Future<ByteData>.value(copy));
  await loader.load();
}

/// Ícones do Material (`Icons.blur_circular`, `Icons.menu`...) vêm do pacote
/// `material_fonts` do SDK; sem essa fonte o logo aparece como quadrado.
Future<String> _loadMaterialIconsFont() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  final candidates = [
    if (root != null && root.isNotEmpty)
      '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    '/opt/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    '/usr/local/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ];
  for (final path in candidates) {
    final file = File(path);
    if (!file.existsSync()) continue;
    final loader = FontLoader('MaterialIcons')
      ..addFont(
        Future<ByteData>.value(ByteData.sublistView(file.readAsBytesSync())),
      );
    await loader.load();
    return path;
  }
  debugPrint('[capturas] MaterialIcons não encontrada: ícones do Material '
      'sairão como quadrados.');
  return 'ausente';
}

/// `flutter test` não traz Roboto; registra o primeiro arquivo disponível como
/// [_textFamily]. Sem nenhum, o Flutter usaria a fonte de teste (ilegível).
Future<String> _loadSystemTextFont() async {
  const candidates = [
    '/usr/share/fonts/truetype/roboto/unhinted/RobotoTTF/Roboto-Regular.ttf',
    '/usr/share/fonts/truetype/roboto/hinted/Roboto-Regular.ttf',
    '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',
    '/usr/share/fonts/TTF/DejaVuSans.ttf',
  ];
  for (final path in candidates) {
    final file = File(path);
    if (!file.existsSync()) continue;
    final loader = FontLoader(_textFamily)
      ..addFont(
        Future<ByteData>.value(ByteData.sublistView(file.readAsBytesSync())),
      );
    await loader.load();
    return path;
  }
  throw StateError(
    'Nenhuma fonte de texto encontrada; candidatos: ${candidates.join(', ')}',
  );
}

// ---------------------------------------------------------------------------
// Fakes e dados
// ---------------------------------------------------------------------------

class _FakeAuthService implements OrbitAuthService {
  const _FakeAuthService({
    this.user,
    this.signInUnavailable,
    this.failSignIn = false,
  });

  final OrbitAuthUser? user;
  final String? signInUnavailable;
  final bool failSignIn;

  @override
  Stream<OrbitAuthUser?> get authStateChanges =>
      Stream<OrbitAuthUser?>.value(user);

  @override
  GoogleSignInClient? get googleSignIn => null;

  @override
  String? get signInUnavailableReason => signInUnavailable;

  @override
  Future<OrbitAuthUser> signInWithGoogle() async {
    if (failSignIn) {
      throw const OrbitAuthException(
        'Não foi possível entrar com Google. Tente novamente.',
      );
    }
    return user ?? _user;
  }

  @override
  Future<void> signOut() async {}
}

class _MemoryConversationStore implements ConversationStore {
  _MemoryConversationStore({List<Conversation>? conversations})
    : conversations = conversations ?? <Conversation>[];

  List<Conversation> conversations;

  @override
  Future<List<Conversation>> load() async => conversations;

  @override
  Future<void> save(List<Conversation> value) async {
    conversations = List.of(value);
  }
}

class _FailingConversationStore implements ConversationStore {
  @override
  Future<List<Conversation>> load() async =>
      throw const FormatException('O histórico local não é um JSON válido.');

  @override
  Future<void> save(List<Conversation> conversations) async {}
}

List<Conversation> _seed() {
  final now = DateTime.now();
  DateTime daysAgo(int days) => now.subtract(Duration(days: days));

  return [
    Conversation(
      id: 'c1',
      title: 'Revisar arquitetura do app',
      createdAt: daysAgo(2),
      updatedAt: now,
      turns: [
        ChatTurn(
          id: 't1',
          prompt:
              'Revise a arquitetura do app e aponte o que pode ser refatorado.',
          response:
              'Vou começar pelos pontos de maior impacto. A divisão atual separa '
              'bootstrap, telas, componentes, domínio e tema — isso já limita o '
              'acoplamento. O próximo passo é reduzir o shell, que ainda '
              'concentra navegação, geração e conexões Google.',
          createdAt: daysAgo(2),
        ),
        ChatTurn(
          id: 't2',
          prompt: 'Quais arquivos precisam de atenção primeiro?',
          response:
              'Comece por lib/screens/orbit_shell.dart, que hoje tem mais de mil '
              'linhas e mistura três responsabilidades.',
          createdAt: now,
          attachments: const ['arquitetura.md'],
        ),
      ],
    ),
    Conversation(
      id: 'c2',
      title: 'Plano de lançamento',
      createdAt: daysAgo(4),
      updatedAt: daysAgo(1),
      turns: [
        ChatTurn(
          id: 't3',
          prompt: 'Monte um plano de lançamento para a versão 1.0.',
          response:
              'Sugiro três frentes: fechar o fluxo de login, revisar o pacote de '
              'ícones e publicar o APK assinado.',
          createdAt: daysAgo(4),
        ),
      ],
    ),
    Conversation(
      id: 'c4',
      title: 'Mudar paleta do composer',
      createdAt: daysAgo(9),
      updatedAt: now,
      isArchived: true,
      turns: [
        ChatTurn(
          id: 't5',
          prompt: 'A paleta do composer está baixa em contraste.',
          response:
              'A borda atual usa #2C2C2E sobre #1C1C1E, uma razão de 1.14:1.',
          createdAt: daysAgo(9),
        ),
      ],
    ),
    Conversation(
      id: 'c5',
      title: 'Rascunho do relatório de auditoria',
      createdAt: daysAgo(4),
      updatedAt: daysAgo(3),
      isArchived: true,
      turns: [
        ChatTurn(
          id: 't6',
          prompt: 'Resuma a auditoria de dezembro.',
          response: 'Foram corrigidos 12 pontos de manutenção.',
          createdAt: daysAgo(4),
        ),
      ],
    ),
    Conversation(
      id: 'c3',
      title: 'Ideias para conectores',
      createdAt: daysAgo(30),
      updatedAt: daysAgo(25),
      isArchived: true,
      turns: [
        ChatTurn(
          id: 't4',
          prompt: 'Quais conectores fazem sentido para o Orbit?',
          response:
              'Drive e Docs para contexto, Gmail para resumos e Agenda para '
              'planejamento.',
          createdAt: daysAgo(30),
        ),
      ],
    ),
  ];
}
