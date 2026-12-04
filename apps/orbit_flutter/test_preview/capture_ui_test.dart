// Capturas de UI do app real (não faz parte da suíte `flutter test test`).
//
// Só roda em `.github/workflows/design-captures.yml`, com
// `flutter test test_preview --update-goldens`. As imagens saem do
// renderizador do Flutter: mesmos widgets, tokens, fontes e ícones do app.
//
// O app é montado inteiro (`OrbitApp` → gate → `OrbitShell`), apenas com
// serviços falsos no lugar de Firebase e do armazenamento local.

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_flutter/models/conversation.dart';
import 'package:orbit_flutter/orbit_apple_tokens.dart';
import 'package:orbit_flutter/screens/orbit_auth_gate.dart';
import 'package:orbit_flutter/screens/orbit_shell.dart';
import 'package:orbit_flutter/services/conversation_store.dart';
import 'package:orbit_flutter/services/orbit_auth_service.dart';
import 'package:orbit_flutter/theme/orbit_theme.dart';
import 'package:orbit_flutter/widgets/orbit_conversation_row.dart';

/// Saída relativa a `apps/orbit_flutter`; o golden resolve a partir de
/// `test_preview/`, daí o `../`.
const String _out = '../design/captures';

const String _textFamily = 'OrbitPreviewSans';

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
    final iconFont = await _loadMaterialIconsFont();
    debugPrint('[capturas] texto: $textFont');
    debugPrint('[capturas] MaterialIcons: $iconFont');
    Directory('../design/captures').createSync(recursive: true);
  });

  group('entrada', () {
    testWidgets('01 login', (tester) async {
      await _pump(tester, _app(user: null), const Size(1440, 900));
      await _shot(tester, '01-login-desktop');
      await _pump(tester, _app(user: null), const Size(834, 1112));
      await _shot(tester, '01-login-tablet');
      await _pump(tester, _app(user: null), const Size(390, 844));
      await _shot(tester, '01-login-mobile');
    });

    testWidgets('02 login sem provedor configurado', (tester) async {
      await _pump(
        tester,
        _app(
          user: null,
          signInUnavailable:
              'OAuth Google não configurado. Configure o client ID Web.',
        ),
        const Size(1440, 900),
      );
      await _shot(tester, '02-login-indisponivel');
    });

    testWidgets('03 entrada como convidado', (tester) async {
      await _pump(tester, _app(user: null), const Size(1440, 900));
      await tester.tap(find.byKey(const Key('continue-as-guest-button')));
      await tester.pumpAndSettle();
      await _shot(tester, '03-convidado-desktop');
      await _pump(tester, _app(user: null), const Size(390, 844));
      await tester.tap(find.byKey(const Key('continue-as-guest-button')));
      await tester.pumpAndSettle();
      await _shot(tester, '03-convidado-mobile');
    });
  });

  group('workspace', () {
    testWidgets('04 home vazia', (tester) async {
      await _pump(tester, _app(), const Size(1440, 900));
      await _shot(tester, '04-home-vazia-desktop');
      await _pump(tester, _app(), const Size(1920, 1080));
      await _shot(tester, '04-home-vazia-1920');
      await _pump(tester, _app(), const Size(834, 1112));
      await _shot(tester, '04-home-vazia-tablet');
      await _pump(tester, _app(), const Size(390, 844));
      await _shot(tester, '04-home-vazia-mobile');
      await _pump(tester, _app(), const Size(320, 640));
      await _shot(tester, '04-home-vazia-mobile-320');
    });

    testWidgets('05 home com histórico', (tester) async {
      await _pump(tester, _app(seeded: true), const Size(1440, 900));
      await _shot(tester, '05-home-historico');
      await _pump(tester, _app(seeded: true), const Size(390, 844));
      await _shot(tester, '05-home-historico-mobile');
    });

    testWidgets('06 conversa', (tester) async {
      await _pump(tester, _app(seeded: true), const Size(1440, 900));
      await _openFirstConversation(tester);
      await _shot(tester, '06-conversa-desktop');
      await _pump(tester, _app(seeded: true), const Size(834, 1112));
      await _openFirstConversation(tester);
      await _shot(tester, '06-conversa-tablet');
      await _pump(tester, _app(seeded: true), const Size(390, 844));
      await _openFirstConversation(tester);
      await _shot(tester, '06-conversa-mobile');
    });

    testWidgets('07 composer expandido', (tester) async {
      await _pump(tester, _app(seeded: true), const Size(1440, 900));
      await _openFirstConversation(tester);
      await tester.enterText(
        find.byKey(const Key('composer-input')),
        'E o shell?',
      );
      await tester.pumpAndSettle();
      await _shot(tester, '07-composer-expandido');
      await _pump(tester, _app(seeded: true), const Size(390, 844));
      await _openFirstConversation(tester);
      await tester.enterText(
        find.byKey(const Key('composer-input')),
        'E o shell?',
      );
      await tester.pumpAndSettle();
      await _shot(tester, '07-composer-expandido-mobile');
    });

    testWidgets('08 gerando resposta', (tester) async {
      await _pump(tester, _app(seeded: true), const Size(1440, 900));
      await _openFirstConversation(tester);
      await _startGeneration(tester);
      await _shot(tester, '08-gerando-desktop', settle: false);
      await _pump(tester, _app(seeded: true), const Size(390, 844));
      await _openFirstConversation(tester);
      await _startGeneration(tester);
      await _shot(tester, '08-gerando-mobile', settle: false);
      // Encerra o stream demonstrativo antes do fim do teste: a geração usa
      // `Future.delayed` encadeado, que o binding acusaria como timer pendente.
      await tester.tap(find.byTooltip('Parar resposta'));
      await tester.pumpAndSettle();
      await _shot(tester, '08-geracao-interrompida');
    });

    testWidgets('10 menu da conversa', (tester) async {
      await _pump(tester, _app(seeded: true), const Size(1440, 900));
      await _openFirstConversation(tester);
      await tester.tap(find.byTooltip('Ações da conversa').first);
      await tester.pumpAndSettle();
      await _shot(tester, '10-menu-conversa');
    });

    testWidgets('11 menu da conta', (tester) async {
      await _pump(tester, _app(seeded: true), const Size(1440, 900));
      await tester.tap(find.byKey(const Key('account-menu')));
      await tester.pumpAndSettle();
      await _shot(tester, '11-menu-conta');
    });

    testWidgets('12 menu do composer', (tester) async {
      await _pump(tester, _app(), const Size(1440, 900));
      await tester.tap(find.byKey(const Key('composer-add-menu')));
      await tester.pumpAndSettle();
      await _shot(tester, '12-menu-composer');
    });

    testWidgets('13 menu de ações da conversa na lista', (tester) async {
      await _pump(tester, _app(seeded: true), const Size(1440, 900));
      await tester.tap(find.byTooltip('Ações da conversa').last);
      await tester.pumpAndSettle();
      await _shot(tester, '13-menu-lista');
    });

    testWidgets('14 conectores', (tester) async {
      await _pump(tester, _app(seeded: true), const Size(1440, 1200));
      await tester.tap(find.text('Conectores').first);
      await tester.pumpAndSettle();
      await _shot(tester, '14-conectores-desktop');
      await _pump(tester, _app(seeded: true), const Size(390, 844));
      await _openDrawer(tester);
      await tester.tap(find.text('Conectores').last);
      await tester.pumpAndSettle();
      await _shot(tester, '14-conectores-mobile');
    });

    testWidgets('15 conectores: busca e filtro', (tester) async {
      await _pump(tester, _app(seeded: true), const Size(1440, 1200));
      await tester.tap(find.text('Conectores').first);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('connectors-search-field')),
        'drive',
      );
      await tester.pumpAndSettle();
      await _shot(tester, '15-conectores-busca');
      await tester.enterText(
        find.byKey(const Key('connectors-search-field')),
        'zzz',
      );
      await tester.pumpAndSettle();
      await _shot(tester, '15-conectores-sem-resultado');
      await tester.enterText(
        find.byKey(const Key('connectors-search-field')),
        '',
      );
      await tester.pumpAndSettle();
      final chip = find.text('Comunicação');
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
      await _shot(tester, '15-conectores-filtro');
    });

    testWidgets('16 arquivados', (tester) async {
      await _pump(tester, _app(seeded: true), const Size(1440, 900));
      await tester.tap(find.text('Arquivados'));
      await tester.pumpAndSettle();
      await _shot(tester, '16-arquivados-desktop');
      await _pump(tester, _app(seeded: true), const Size(390, 844));
      await _openDrawer(tester);
      await tester.tap(find.text('Arquivados').last);
      await tester.pumpAndSettle();
      await _shot(tester, '16-arquivados-mobile');
    });

    testWidgets('17 arquivados vazio', (tester) async {
      await _pump(tester, _app(), const Size(1440, 900));
      await tester.tap(find.text('Arquivados'));
      await tester.pumpAndSettle();
      await _shot(tester, '17-arquivados-vazio');
    });

    testWidgets('18 drawer e busca', (tester) async {
      await _pump(tester, _app(seeded: true), const Size(390, 844));
      await _openDrawer(tester);
      await _shot(tester, '18-drawer-mobile');
      await tester.tap(find.byTooltip('Buscar conversas'));
      await tester.pumpAndSettle();
      await _shot(tester, '18-drawer-busca');
      // O drawer vive sobre o shell: `TextField` genérico pegaria o composer
      // da Home (que está atrás), por isso a busca tem chave própria.
      await tester.enterText(
        find.byKey(const Key('sidebar-search-field')),
        'plano',
      );
      await tester.pumpAndSettle();
      await _shot(tester, '18-drawer-busca-resultado');
      await tester.enterText(
        find.byKey(const Key('sidebar-search-field')),
        'zzz',
      );
      await tester.pumpAndSettle();
      await _shot(tester, '18-drawer-busca-vazia');
    });

    testWidgets('19 chat anônimo', (tester) async {
      await _pump(tester, _app(seeded: true), const Size(1440, 900));
      await tester.tap(find.byKey(const Key('anonymous-chat-button-desktop')));
      await tester.pumpAndSettle();
      await _shot(tester, '19-anonimo-desktop');
      await _pump(tester, _app(seeded: true), const Size(390, 844));
      await tester.tap(find.byKey(const Key('anonymous-chat-button')));
      await tester.pumpAndSettle();
      await _shot(tester, '19-anonimo-mobile');
    });

    testWidgets('20 sidebar oculta', (tester) async {
      await _pump(tester, _app(seeded: true), const Size(1440, 900));
      await tester.tap(find.byTooltip('Ocultar barra lateral'));
      await tester.pumpAndSettle();
      await _shot(tester, '20-sidebar-oculta');
    });

    testWidgets('22 diálogo de renomear', (tester) async {
      await _pump(tester, _app(seeded: true), const Size(1440, 900));
      await tester.tap(find.byTooltip('Ações da conversa').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Renomear'));
      await tester.pumpAndSettle();
      await _shot(tester, '22-dialogo-renomear');
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
    });

    testWidgets('23 diálogo de excluir', (tester) async {
      await _pump(tester, _app(seeded: true), const Size(1440, 900));
      await tester.tap(find.byTooltip('Ações da conversa').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Excluir'));
      await tester.pumpAndSettle();
      await _shot(tester, '23-dialogo-excluir');
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
    });

    testWidgets('24 carregamento do histórico', (tester) async {
      final store = _PendingConversationStore();
      await _pump(
        tester,
        _loadingApp(store),
        const Size(1440, 900),
        settle: false,
      );
      await _shot(tester, '24-carregando-historico', settle: false);
      // Libera o future antes do fim do teste: deixar pendente contamina o
      // teste seguinte (o binding fecha a árvore com um FutureBuilder aberto).
      store.release();
      await tester.pumpAndSettle();
    });

    testWidgets('21 erro ao carregar histórico', (tester) async {
      await _pump(
        tester,
        _app(store: _FailingConversationStore()),
        const Size(1440, 900),
      );
      await _shot(tester, '21-erro-historico');
    });
  });
}

// ---------------------------------------------------------------------------
// Montagem
// ---------------------------------------------------------------------------

Widget _app({
  ConversationStore? store,
  OrbitAuthUser? user = _user,
  bool seeded = false,
  String? signInUnavailable,
}) => _PreviewApp(
  store:
      store ??
      _MemoryConversationStore(conversations: seeded ? _seed() : const []),
  authService: _FakeAuthService(
    user: user,
    signInUnavailable: signInUnavailable,
  ),
);

/// App com store que só responde quando o teste mandar: mantém a tela de
/// carregamento durante a captura.
Widget _loadingApp(_PendingConversationStore store) => _PreviewApp(
  store: store,
  authService: const _FakeAuthService(user: _user),
);

/// `OrbitApp` com o tema do preview (família de texto carregada no arnês).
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

/// Tema do app com a família carregada.
///
/// Os estilos do app (`OrbitAppleTokens.*`) não declaram família: no app ela
/// vem da tipografia padrão do Material. No arnês o padrão do tema precisa
/// apontar para a família registrada, senão o texto sai em "blocos".
ThemeData _theme() {
  final base = buildOrbitTheme();
  return base.copyWith(
    textTheme: base.textTheme.apply(fontFamily: _textFamily),
    primaryTextTheme: base.primaryTextTheme.apply(fontFamily: _textFamily),
    appBarTheme: base.appBarTheme.copyWith(
      titleTextStyle: base.appBarTheme.titleTextStyle?.copyWith(
        fontFamily: _textFamily,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: base.filledButtonTheme.style?.copyWith(
        textStyle: WidgetStatePropertyAll(
          (base.filledButtonTheme.style?.textStyle?.resolve({}) ??
                  OrbitAppleTokens.headline)
              .copyWith(fontFamily: _textFamily),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: base.textButtonTheme.style?.copyWith(
        textStyle: WidgetStatePropertyAll(
          (base.textButtonTheme.style?.textStyle?.resolve({}) ??
                  OrbitAppleTokens.headline)
              .copyWith(fontFamily: _textFamily),
        ),
      ),
    ),
    popupMenuTheme: base.popupMenuTheme.copyWith(
      textStyle: (base.popupMenuTheme.textStyle ?? OrbitAppleTokens.callout)
          .copyWith(fontFamily: _textFamily),
    ),
    snackBarTheme: base.snackBarTheme.copyWith(
      contentTextStyle:
          (base.snackBarTheme.contentTextStyle ?? OrbitAppleTokens.callout)
              .copyWith(fontFamily: _textFamily),
    ),
    chipTheme: base.chipTheme.copyWith(
      labelStyle: (base.chipTheme.labelStyle ?? OrbitAppleTokens.footnote)
          .copyWith(fontFamily: _textFamily),
    ),
  );
}

// ---------------------------------------------------------------------------
// Navegação
// ---------------------------------------------------------------------------

/// Abre a conversa mais recente do histórico (na sidebar ou no drawer).
Future<void> _openFirstConversation(WidgetTester tester) async {
  final width = tester.view.physicalSize.width / tester.view.devicePixelRatio;
  if (width < 900) await _openDrawer(tester);
  await tester.tap(find.byType(OrbitConversationRow).first);
  await tester.pumpAndSettle();
}

Future<void> _openDrawer(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Abrir navegação'));
  await tester.pumpAndSettle();
}

Future<void> _startGeneration(WidgetTester tester) async {
  await tester.enterText(
    find.byKey(const Key('composer-input')),
    'Quais arquivos precisam de atenção primeiro?',
  );
  await tester.pump();
  await tester.tap(find.byKey(const Key('send-button')));
  await tester.pump();
  for (var index = 0; index < 10; index++) {
    await tester.pump(const Duration(milliseconds: 24));
  }
}

// ---------------------------------------------------------------------------
// Captura
// ---------------------------------------------------------------------------

Future<void> _pump(
  WidgetTester tester,
  Widget app,
  Size size, {
  bool settle = true,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  // Chave única por montagem: sem isso o Flutter reaproveita o elemento do
  // teste anterior (e o gate manteria, por exemplo, o modo convidado).
  await tester.pumpWidget(KeyedSubtree(key: UniqueKey(), child: app));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    // Tela de carregamento: nunca assenta (spinner contínuo).
    for (var index = 0; index < 6; index++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }
}

Future<void> _shot(
  WidgetTester tester,
  String name, {
  bool settle = true,
}) async {
  if (!settle) {
    // Spinner de geração nunca "assenta": avança frames fixos.
    for (var index = 0; index < 6; index++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }
  // Os ícones de marca são PNG/SVG lidos de `assets/`; a decodificação corre
  // no loop real, fora do relógio falso de `pump`. Sem esse respiro a primeira
  // tela que usa um asset sai com o círculo vazio no lugar do logo (foi o caso
  // do Google Contatos em `14-conectores-desktop`).
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 120)),
  );
  await tester.pump();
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

/// Ícones do Material (`Icons.blur_circular`, `Icons.menu`) vêm do cache do
/// SDK; sem essa fonte o logo aparece como quadrado.
Future<String> _loadMaterialIconsFont() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  for (final path in [
    if (root != null && root.isNotEmpty)
      '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    '/opt/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ]) {
    final file = File(path);
    if (!file.existsSync()) continue;
    final loader = FontLoader('MaterialIcons')
      ..addFont(
        Future<ByteData>.value(ByteData.sublistView(file.readAsBytesSync())),
      );
    await loader.load();
    return path;
  }
  return 'ausente (ícones do Material sairão como quadrados)';
}

/// `flutter test` não traz Roboto; registra o primeiro arquivo disponível.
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
  const _FakeAuthService({this.user, this.signInUnavailable});

  final OrbitAuthUser? user;
  final String? signInUnavailable;

  @override
  Stream<OrbitAuthUser?> get authStateChanges =>
      Stream<OrbitAuthUser?>.value(user);

  @override
  GoogleSignInClient? get googleSignIn => null;

  @override
  String? get signInUnavailableReason => signInUnavailable;

  @override
  Future<OrbitAuthUser> signInWithGoogle() async =>
      throw const OrbitAuthException('Falha de teste.');

  @override
  Future<void> signOut() async {}
}

/// `load()` controlado pelo teste: usado para capturar o carregamento.
class _PendingConversationStore implements ConversationStore {
  final _pending = Completer<List<Conversation>>();

  void release() {
    if (!_pending.isCompleted) _pending.complete(const []);
  }

  @override
  Future<List<Conversation>> load() => _pending.future;

  @override
  Future<void> save(List<Conversation> conversations) async {}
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
              'Vou começar pelos pontos de maior impacto. A divisão atual '
              'separa bootstrap, telas, componentes, domínio e tema — isso já '
              'limita o acoplamento. O próximo passo é reduzir o shell, que '
              'ainda concentra navegação, geração e conexões Google.',
          createdAt: daysAgo(2),
        ),
        ChatTurn(
          id: 't2',
          prompt: 'Quais arquivos precisam de atenção primeiro?',
          response:
              'Comece por lib/screens/orbit_shell.dart, que hoje tem mais de '
              'mil linhas e mistura três responsabilidades.',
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
              'Sugiro três frentes: fechar o fluxo de login, revisar o pacote '
              'de ícones e publicar o APK assinado.',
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
