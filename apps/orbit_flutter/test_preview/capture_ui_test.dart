// Arnês de captura de UI real do Orbit.
//
// Não faz parte da suíte (`flutter test test`): este arquivo só é executado pelo
// workflow `.github/workflows/design-captures.yml`, com
// `flutter test test_preview --update-goldens`. Os PNGs são gerados pelo
// renderizador real do Flutter (widgets, tema, fontes e ícones do app), e não
// por mockup.
//
// O app é montado com serviços falsos: Firebase é substituído por um
// `OrbitAuthService` em memória e o histórico vem de um store em memória. Com
// isso é possível chegar a qualquer tela sem rede e sem login, usando o mesmo
// shell, o mesmo tema e os mesmos widgets de produção.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_flutter/models/conversation.dart';
import 'package:orbit_flutter/screens/google_sign_in_screen.dart';
import 'package:orbit_flutter/screens/orbit_auth_gate.dart';
import 'package:orbit_flutter/screens/orbit_shell.dart';
import 'package:orbit_flutter/services/conversation_store.dart';
import 'package:orbit_flutter/services/orbit_auth_service.dart';
import 'package:orbit_flutter/theme/orbit_theme.dart';
import 'package:orbit_flutter/widgets/orbit_conversation_row.dart';

/// Pasta de saída relativa a `apps/orbit_flutter`.
///
/// O comparador de golden resolve caminhos a partir do diretório do teste
/// (`test_preview/`), por isso o `../` em [_goldenPath].
const String outputDir = 'design/captures';

String get _goldenPath => '../$outputDir';

/// Nome da família registrada com o arquivo de fonte de texto do sistema.
const String _textFamily = 'OrbitPreviewSans';

/// `flutter test` usa 3.0 por padrão; nas capturas o tamanho lógico da tela é
/// a própria resolução, para o PNG sair 1:1.
const double _devicePixelRatio = 1;

const OrbitAuthUser _user = OrbitAuthUser(
  uid: 'preview-user',
  email: 'pessoa@example.com',
  displayName: 'Pessoa',
);

void main() {
  setUpAll(() async {
    final loaded = <String>[];
    for (final family in const ['OrbitLuminousSymbols', 'OrbitGoogleSymbols']) {
      for (final asset in _fontAssets[family]!) {
        await _loadFontAsset(asset, family);
        loaded.add('$family <- $asset');
      }
    }
    final textFont = await _loadSystemTextFont();
    loaded.add('$_textFamily <- $textFont');
    Directory(outputDir).createSync(recursive: true);
    // Ajuda no log do workflow a conferir o que entrou na captura.
    debugPrint('[capturas] fontes: ${loaded.join(' | ')}');
  });

  group('capturas', () {
    testWidgets('01 login', (tester) async {
      // Mesma tela que o gate mostra sem sessão. O gate só oferece o acesso de
      // convidado fora de release, então o callback entra explícito aqui.
      await _pump(
        tester,
        _scaffolded(
          GoogleSignInScreen(
            authService: const _FakeAuthService(),
            onContinueAsGuest: () {},
          ),
        ),
        size: const Size(1440, 900),
      );
      await _shot(tester, '01-login-desktop');
      await _shot(tester, '01-login-tablet', size: const Size(834, 1112));
      await _shot(tester, '01-login-mobile', size: const Size(390, 844));
    });

    testWidgets('02 login indisponível e erro de provedor', (tester) async {
      await _pump(
        tester,
        _scaffolded(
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
        _scaffolded(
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

    testWidgets('02b entrada como convidado', (tester) async {
      await _pump(tester, _app(user: null), size: const Size(1440, 900));
      await _enterAsGuest(tester);
      await _shot(tester, '02b-convidado-desktop');
      await _shot(tester, '02b-convidado-mobile', size: const Size(390, 844));
    });

    testWidgets('03 home vazia', (tester) async {
      await _pump(tester, _app(), size: const Size(1440, 900));
      await _shot(tester, '03-home-vazia-desktop');
      await _shot(tester, '03-home-vazia-1920', size: const Size(1920, 1080));
      await _shot(tester, '03-home-vazia-tablet', size: const Size(834, 1112));
      await _shot(tester, '03-home-vazia-mobile', size: const Size(390, 844));
      await _shot(
        tester,
        '03-home-vazia-mobile-320',
        size: const Size(320, 640),
      );
    });

    testWidgets('04 drawer mobile', (tester) async {
      await _pump(
        tester,
        _app(store: _MemoryConversationStore(conversations: _seed())),
        size: const Size(390, 844),
      );
      await tester.tap(find.byTooltip('Abrir navegação'));
      await tester.pumpAndSettle();
      await _shot(tester, '04-drawer-mobile');

      await tester.tap(find.byTooltip('Buscar conversas'));
      await tester.pumpAndSettle();
      await _shot(tester, '04-drawer-busca-mobile');

      await tester.enterText(find.byType(TextField).first, 'plano');
      await tester.pumpAndSettle();
      await _shot(tester, '04-drawer-busca-resultado');

      await tester.enterText(find.byType(TextField).first, 'zzz');
      await tester.pumpAndSettle();
      await _shot(tester, '04-drawer-busca-sem-resultado');
    });

    testWidgets('05 desktop com sidebar oculta', (tester) async {
      await _pump(
        tester,
        _app(store: _MemoryConversationStore(conversations: _seed())),
        size: const Size(1440, 900),
      );
      await tester.tap(find.byTooltip('Ocultar barra lateral'));
      await tester.pumpAndSettle();
      await _shot(tester, '05-desktop-sem-sidebar');
    });

    testWidgets('06 conversa', (tester) async {
      await _pump(
        tester,
        _app(store: _MemoryConversationStore(conversations: _seed())),
        size: const Size(1440, 900),
      );
      await _openConversation(tester, 'Revisar arquitetura do app');
      await _shot(tester, '06-conversa-desktop');
      await _shot(tester, '06-conversa-mobile', size: const Size(390, 844));

      await tester.enterText(
        find.byKey(const Key('composer-input')),
        'E o shell?',
      );
      await tester.pumpAndSettle();
      await _shot(tester, '06-conversa-composer-expandido');
    });

    testWidgets('07 gerando resposta', (tester) async {
      await _pump(
        tester,
        _app(store: _MemoryConversationStore(conversations: _seed())),
        size: const Size(1440, 900),
      );
      await _openConversation(tester, 'Revisar arquitetura do app');
      await tester.enterText(
        find.byKey(const Key('composer-input')),
        'Quais arquivos precisam de atenção primeiro?',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('send-button')));
      await tester.pump();
      // Avança o streaming demonstrativo sem deixar a geração terminar.
      for (var index = 0; index < 12; index++) {
        await tester.pump(const Duration(milliseconds: 24));
      }
      await _shot(tester, '07-gerando-desktop');
      await _shot(tester, '07-gerando-mobile', size: const Size(390, 844));

      await tester.tap(find.byTooltip('Parar resposta'));
      await tester.pumpAndSettle();
      await _shot(tester, '07-geracao-interrompida');
    });

    testWidgets('08 menu da conversa', (tester) async {
      await _pump(
        tester,
        _app(store: _MemoryConversationStore(conversations: _seed())),
        size: const Size(1440, 900),
      );
      await _openConversation(tester, 'Revisar arquitetura do app');
      await tester.tap(find.byTooltip('Ações da conversa').first);
      await tester.pumpAndSettle();
      await _shot(tester, '08-menu-conversa');

      await tester.tap(find.text('Renomear'));
      await tester.pumpAndSettle();
      await _shot(tester, '08-renomear-conversa');
    });

    testWidgets('09 menu da conta', (tester) async {
      await _pump(
        tester,
        _app(
          store: _MemoryConversationStore(conversations: _seed()),
          user: _user,
        ),
        size: const Size(1440, 900),
      );
      await tester.tap(find.byKey(const Key('account-menu')));
      await tester.pumpAndSettle();
      await _shot(tester, '09-menu-conta');
    });

    testWidgets('10 menu do composer', (tester) async {
      await _pump(tester, _app(), size: const Size(1440, 900));
      await tester.tap(find.byKey(const Key('composer-add-menu')));
      await tester.pumpAndSettle();
      await _shot(tester, '10-menu-composer');
    });

    testWidgets('11 conectores', (tester) async {
      await _pump(
        tester,
        _app(store: _MemoryConversationStore(conversations: _seed())),
        size: const Size(1440, 1100),
      );
      await tester.tap(find.text('Conectores').first);
      await tester.pumpAndSettle();
      await _shot(tester, '11-conectores-desktop');
      await _shot(tester, '11-conectores-mobile', size: const Size(390, 844));

      await tester.enterText(
        find.byKey(const Key('connectors-search-field')),
        'drive',
      );
      await tester.pumpAndSettle();
      await _shot(tester, '11-conectores-busca');

      await tester.enterText(
        find.byKey(const Key('connectors-search-field')),
        'zzz',
      );
      await tester.pumpAndSettle();
      await _shot(tester, '11-conectores-busca-vazia');

      await tester.enterText(
        find.byKey(const Key('connectors-search-field')),
        '',
      );
      await tester.pumpAndSettle();
      // A lista de filtros rola na horizontal; em telas estreitas o último
      // chip só existe depois de rolar.
      final conectados = find.text('Conectados');
      await tester.ensureVisible(conectados);
      await tester.tap(conectados);
      await tester.pumpAndSettle();
      await _shot(tester, '11-conectores-filtro-conectados');
    });

    testWidgets('12 arquivados', (tester) async {
      await _pump(
        tester,
        _app(store: _MemoryConversationStore(conversations: _seed())),
        size: const Size(1440, 900),
      );
      await tester.tap(find.text('Arquivados'));
      await tester.pumpAndSettle();
      await _shot(tester, '12-arquivados-desktop');
      await _shot(tester, '12-arquivados-mobile', size: const Size(390, 844));
    });

    testWidgets('13 arquivados vazio', (tester) async {
      await _pump(tester, _app(), size: const Size(1440, 900));
      await tester.tap(find.text('Arquivados'));
      await tester.pumpAndSettle();
      await _shot(tester, '13-arquivados-vazio');
    });

    testWidgets('14 chat anônimo', (tester) async {
      await _pump(
        tester,
        _app(store: _MemoryConversationStore(conversations: _seed())),
        size: const Size(1440, 900),
      );
      await tester.tap(find.byKey(const Key('anonymous-chat-button-desktop')));
      await tester.pumpAndSettle();
      await _shot(tester, '14-chat-anonimo-ativo');

      await tester.enterText(
        find.byKey(const Key('composer-input')),
        'Rascunho que não deve ser salvo',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('send-button')));
      await tester.pump();
      for (var index = 0; index < 12; index++) {
        await tester.pump(const Duration(milliseconds: 24));
      }
      await _shot(tester, '14-chat-anonimo-conversa');
    });

    testWidgets('15 falha ao carregar histórico', (tester) async {
      await _pump(
        tester,
        _shellOnly(_FailingConversationStore()),
        size: const Size(1440, 900),
      );
      await _shot(tester, '15-erro-historico');
    });

    testWidgets('16 anônimo no mobile e aviso de voz', (tester) async {
      await _pump(
        tester,
        _app(store: _MemoryConversationStore(conversations: _seed())),
        size: const Size(390, 844),
      );
      await tester.tap(find.byKey(const Key('anonymous-chat-button')));
      await tester.pumpAndSettle();
      await _shot(tester, '16-anonimo-mobile');
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    });
  });
}

// ---------------------------------------------------------------------------
// Montagem
// ---------------------------------------------------------------------------

Widget _app({
  ConversationStore? store,
  OrbitAuthUser? user = _user,
}) => _PreviewApp(
  store: store ?? _MemoryConversationStore(),
  authService: _FakeAuthService(user: user),
);

String _texts(WidgetTester tester) => find
    .byType(Text)
    .evaluate()
    .map((element) => (element.widget as Text).data ?? '')
    .where((value) => value.isNotEmpty)
    .take(12)
    .join(' | ');

/// Abre uma conversa do histórico, seja na sidebar (desktop) ou no drawer.
Future<void> _openConversation(WidgetTester tester, String title) async {
  // ignore: avoid_unused_constructor_parameters
  final width = tester.view.physicalSize.width / tester.view.devicePixelRatio;
  if (width < 900) {
    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
  }
  // O título aparece truncado na lista; o alvo é o primeiro item do histórico
  // (a conversa semeada mais recente).
  final texts = find
      .byType(Text)
      .evaluate()
      .map((element) => (element.widget as Text).data ?? '')
      .where((value) => value.isNotEmpty)
      .take(14)
      .join(' | ');
  debugPrint('[capturas] tela atual: $texts');
  final store = tester
      .widget<OrbitShell>(find.byType(OrbitShell))
      .store;
  debugPrint(
    '[capturas] store=${store.runtimeType} '
    'itens=${store is _MemoryConversationStore ? store.conversations.length : -1}',
  );
  await tester.tap(find.byType(OrbitConversationRow).first);
  await tester.pumpAndSettle();
}

/// Caminho real de entrada sem conta: o gate mostra o login e o acesso de
/// convidado (disponível fora de release) abre o shell.
Future<void> _enterAsGuest(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('continue-as-guest-button')));
  await tester.pumpAndSettle();
}

/// Tela isolada dentro do tema real do app.
Widget _scaffolded(Widget child) =>
    MaterialApp(debugShowCheckedModeBanner: false, theme: _previewTheme(), home: child);

/// Shell sem gate, como nos testes que não configuram autenticação.
Widget _shellOnly(ConversationStore store) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: _previewTheme(),
  home: OrbitShell(store: store),
);

/// `OrbitApp` (services sem autenticação) com o tema do preview.
///
/// O único desvio em relação a `OrbitApp` é a família de texto carregada
/// dinamicamente; cores, textos, widgets e navegação são os de produção.
class _PreviewApp extends StatelessWidget {
  const _PreviewApp({required this.store, required this.authService});

  final ConversationStore store;
  final OrbitAuthService authService;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Orbit',
    debugShowCheckedModeBanner: false,
    theme: _previewTheme(),
    home: OrbitAuthGate(
      store: store,
      authService: authService,
      storeForUser: (user) => store,
    ),
  );
}

ThemeData _previewTheme() {
  final base = buildOrbitTheme();
  return base.copyWith(
    textTheme: base.textTheme.apply(fontFamily: _textFamily),
    primaryTextTheme: base.primaryTextTheme.apply(fontFamily: _textFamily),
  );
}

// ---------------------------------------------------------------------------
// Captura
// ---------------------------------------------------------------------------

Future<void> _pump(
  WidgetTester tester,
  Widget app, {
  required Size size,
}) async {
  tester.view.devicePixelRatio = _devicePixelRatio;
  tester.view.physicalSize = size * _devicePixelRatio;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(app);
  await tester.pumpAndSettle();
}

Future<void> _shot(WidgetTester tester, String name, {Size? size}) async {
  if (size != null) {
    tester.view.physicalSize = size * _devicePixelRatio;
    await tester.pumpAndSettle();
  }
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('$_goldenPath/$name.png'),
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
  // Cópia própria: o ByteData do bundle pode ser liberado depois do primeiro
  // frame.
  final copy = ByteData.sublistView(
    Uint8List.fromList(data.buffer.asUint8List()),
  );
  final loader = FontLoader(family)..addFont(Future<ByteData>.value(copy));
  await loader.load();
}

/// Registra um arquivo de texto do sistema como `_textFamily`.
///
/// `flutter test` não traz Roboto; o runner do GitHub Actions oferece algumas
/// alternativas. Todas são sans-serif com métricas próximas das do Android.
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
        Future<ByteData>.value(
          ByteData.sublistView(file.readAsBytesSync()),
        ),
      );
    await loader.load();
    return path;
  }
  // Sem nenhum arquivo, o Flutter usa a fonte de teste (Ahem, só quadrados).
  throw StateError(
    'Nenhuma fonte de texto do sistema encontrada; as capturas sairiam '
    'ilegíveis. Candidatos: ${candidates.join(', ')}',
  );
}

// ---------------------------------------------------------------------------
// Fakes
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

/// Conversas de exemplo alinhadas com os grupos da página de arquivados
/// (hoje, últimos 7 dias, anteriores).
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
