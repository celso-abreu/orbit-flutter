// Capturas de tela para revisão de design (Etapa 6).
//
// Não roda no `flutter test` normal. Para gerar:
//   flutter test test/screenshots --update-goldens \
//     --dart-define=ORBIT_SCREENSHOTS=true
// As imagens vão para test/screenshots/goldens/ (ignorado pelo git); o
// workflow temporário `design-screenshots` as copia para docs/design.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_flutter/main.dart';
import 'package:orbit_flutter/models/conversation.dart';
import 'package:orbit_flutter/services/conversation_store.dart';
import 'package:orbit_flutter/ui/components/orbit_composer.dart';
import 'package:orbit_flutter/ui/theme/orbit_theme.dart';

const _enabled = bool.fromEnvironment('ORBIT_SCREENSHOTS');

/// Carrega todas as fontes do FontManifest (Instrument Sans, JetBrains Mono e
/// MaterialIcons); sem isso o teste desenha caixas no lugar das letras.
Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(entry['family'] as String);
    for (final font in (entry['fonts'] as List).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

/// Simula um aparelho Android: tamanho lógico, densidade e barras do sistema.
void _device(
  WidgetTester tester,
  Size logical, {
  double dpr = 2,
  double top = 24,
  double bottom = 16,
}) {
  tester.view
    ..physicalSize = logical * dpr
    ..devicePixelRatio = dpr
    ..padding = FakeViewPadding(top: top * dpr, bottom: bottom * dpr)
    ..viewPadding = FakeViewPadding(top: top * dpr, bottom: bottom * dpr);
  addTearDown(tester.view.reset);
}

const _phone = Size(412, 892);
const _tablet = Size(800, 1280);
const _desktop = Size(1280, 800);
final _root = GlobalKey();

Widget _app(ConversationStore store) =>
    RepaintBoundary(key: _root, child: OrbitApp(store: store));

Future<void> _shot(WidgetTester tester, String name) =>
    expectLater(find.byKey(_root), matchesGoldenFile('goldens/$name.png'));

Conversation _sampleConversation() {
  final at = DateTime(2026, 11, 14, 14, 32);
  return Conversation(
    id: 'sample',
    title: 'Revisão do projeto',
    createdAt: at,
    updatedAt: at,
    turns: [
      ChatTurn(
        id: 'sample-1',
        prompt: 'Revise a estrutura do meu projeto e diga por onde começar.',
        response:
            'Entendi o pedido sobre “Revise a estrutura do meu projeto e diga '
            'por onde começar.”. Esta é uma resposta progressiva de '
            'demonstração do Orbit. O histórico foi salvo localmente e a '
            'interface está pronta para receber uma integração real de '
            'inteligência artificial.',
        createdAt: at,
        attachments: const ['estrutura.md'],
      ),
    ],
  );
}

/// Toca no texto; se não existir, falha listando os textos na tela.
Future<void> _tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  if (finder.evaluate().isEmpty) {
    final sidebars = tester.widgetList<OrbitSidebar>(
      find.byType(OrbitSidebar, skipOffstage: false),
    );
    final facts = [
      'alvo: $text',
      'offstage: ${find.text(text, skipOffstage: false).evaluate().length}',
      for (final s in sidebars) 'sidebar.conversas: ${s.conversations.length}',
      for (final t in tester.widgetList<Text>(find.byType(Text)))
        'texto: ${t.data ?? t.textSpan?.toPlainText()}',
    ];
    File('/tmp/shot-debug.txt').writeAsStringSync(
      '${facts.join('\n')}\n',
      mode: FileMode.append,
    );
    throw TestFailure('"$text" não encontrado (ver /tmp/shot-debug.txt)');
  }
  await tester.tap(finder.last);
  await tester.pumpAndSettle();
}

Future<void> _openSample(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Abrir navegação'));
  await tester.pumpAndSettle();
  await _tapText(tester, 'Revisão do projeto');
}

Future<void> _finishGeneration(WidgetTester tester) async {
  for (var i = 0; i < 80; i++) {
    await tester.pump(const Duration(milliseconds: 25));
  }
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    if (_enabled) await _loadFonts();
  });

  testWidgets('01 início · celular', skip: !_enabled, (tester) async {
    _device(tester, _phone);
    await tester.pumpWidget(_app(_MemoryStore()));
    await tester.pumpAndSettle();
    await _shot(tester, '01_inicio_celular');
  });

  testWidgets('02 início · foco + ponto de partida', skip: !_enabled, (
    tester,
  ) async {
    _device(tester, _phone);
    await tester.pumpWidget(_app(_MemoryStore()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Resumir um texto longo'));
    await tester.pumpAndSettle();
    await _shot(tester, '02_inicio_ponto_de_partida');
  });

  testWidgets('03 início · anônimo', skip: !_enabled, (tester) async {
    _device(tester, _phone);
    await tester.pumpWidget(_app(_MemoryStore()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('anonymous-chat-button')));
    await tester.pumpAndSettle();
    await _shot(tester, '03_inicio_anonimo');
  });

  testWidgets('04 conversa · gerando, composer editável', skip: !_enabled, (
    tester,
  ) async {
    _device(tester, _phone);
    await tester.pumpWidget(_app(_MemoryStore([_sampleConversation()])));
    await tester.pumpAndSettle();
    await _openSample(tester);
    await tester.enterText(
      find.byKey(const Key('composer-input')),
      'E os testes? Por onde começo?',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('send-button')));
    for (var i = 0; i < 16; i++) {
      await tester.pump(const Duration(milliseconds: 25));
    }
    await tester.enterText(
      find.byKey(const Key('composer-input')),
      'E a cobertura',
    );
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 25));
    }
    await _shot(tester, '04_conversa_gerando');
    await _finishGeneration(tester);
  });

  testWidgets('05 conversa · concluída', skip: !_enabled, (tester) async {
    _device(tester, _phone);
    await tester.pumpWidget(_app(_MemoryStore([_sampleConversation()])));
    await tester.pumpAndSettle();
    await _openSample(tester);
    await tester.enterText(
      find.byKey(const Key('composer-input')),
      'E os testes? Por onde começo?',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('send-button')));
    await _finishGeneration(tester);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await _shot(tester, '05_conversa_concluida');
  });

  testWidgets('06 início · texto grande (200%)', skip: !_enabled, (
    tester,
  ) async {
    _device(tester, _phone);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(_app(_MemoryStore()));
    await tester.pumpAndSettle();
    await _shot(tester, '06_inicio_texto_grande');
  });

  testWidgets('07 início · tablet', skip: !_enabled, (tester) async {
    _device(tester, _tablet);
    await tester.pumpWidget(_app(_MemoryStore([_sampleConversation()])));
    await tester.pumpAndSettle();
    await _shot(tester, '07_inicio_tablet');
  });

  testWidgets('08 conversa · desktop', skip: !_enabled, (tester) async {
    _device(tester, _desktop, dpr: 1.5, top: 0, bottom: 0);
    await tester.pumpWidget(_app(_MemoryStore([_sampleConversation()])));
    await tester.pumpAndSettle();
    await _tapText(tester, 'Revisão do projeto');
    await _shot(tester, '08_conversa_desktop');
  });

  testWidgets('09 composer · estados', skip: !_enabled, (tester) async {
    _device(tester, const Size(412, 760), top: 0, bottom: 0);
    final focus = FocusNode();
    addTearDown(focus.dispose);
    Widget state(String label, Widget composer) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 8, bottom: 6),
                child: Text(
                  label.toUpperCase(),
                  style: OrbitType.readout.copyWith(
                    color: OrbitColors.dark.contentTertiary,
                  ),
                ),
              ),
              composer,
            ],
          ),
        );
    OrbitComposer composer({
      String text = '',
      FocusNode? node,
      List<String> attachments = const [],
      bool generating = false,
      bool anonymous = false,
    }) =>
        OrbitComposer(
          controller: TextEditingController(text: text),
          focusNode: node ?? FocusNode(),
          attachments: attachments,
          isGenerating: generating,
          anonymous: anonymous,
          onAttach: () {},
          onOpenConnectors: () {},
          onRemoveAttachment: (_) {},
          onSend: () {},
          onStop: () {},
        );

    await tester.pumpWidget(
      RepaintBoundary(
        key: _root,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildOrbitTheme(),
          home: Scaffold(
            body: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                state('Vazio', composer()),
                state('Foco', composer(node: focus)),
                state('Com texto', composer(text: 'Resuma este documento')),
                state(
                  'Com anexos',
                  composer(
                    text: 'Compare os dois',
                    attachments: const ['relatorio-q3.pdf', 'notas.txt'],
                  ),
                ),
                state('Gerando (editável)', composer(generating: true)),
                state('Anônimo', composer(anonymous: true)),
              ],
            ),
          ),
        ),
      ),
    );
    focus.requestFocus();
    await tester.pumpAndSettle();
    await _shot(tester, '09_composer_estados');
  });
}

class _MemoryStore implements ConversationStore {
  _MemoryStore([List<Conversation>? initial])
      : conversations = List.of(initial ?? const []);

  List<Conversation> conversations;

  @override
  Future<List<Conversation>> load() async => conversations;

  @override
  Future<void> save(List<Conversation> value) async {
    conversations = List.of(value);
  }
}
