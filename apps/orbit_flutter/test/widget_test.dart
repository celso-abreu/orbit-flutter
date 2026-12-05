import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_flutter/app.dart';
import 'package:orbit_flutter/models/conversation.dart';
import 'package:orbit_flutter/models/llm_model.dart';
import 'package:orbit_flutter/services/conversation_store.dart';
import 'package:orbit_flutter/services/local_inference.dart';
import 'package:orbit_flutter/services/model_downloads.dart';

void main() {
  testWidgets('exibe a tela inicial e responde com o modelo no aparelho', (
    tester,
  ) async {
    final store = _MemoryConversationStore();
    await _pumpWithReadyModel(tester, store);

    expect(find.text('O que devemos criar?'), findsOneWidget);
    expect(find.byTooltip('Novo chat'), findsNothing);
    await tester.enterText(
      find.byKey(const Key('composer-input')),
      'Revise meu projeto',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('send-button')));
    for (var index = 0; index < 60; index++) {
      await tester.pump(const Duration(milliseconds: 25));
    }
    await tester.pumpAndSettle();

    expect(find.textContaining('Resposta do modelo local.'), findsOneWidget);
    expect(store.conversations, hasLength(1));
    expect(
      store.conversations.single.turns.single.prompt,
      'Revise meu projeto',
    );
    expect(find.byTooltip('Abrir navegação'), findsOneWidget);
    expect(find.byTooltip('Novo chat'), findsNothing);

    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    expect(find.text('Recentes'), findsOneWidget);
  });

  testWidgets('composer compacto move as ações para baixo ao escrever', (
    tester,
  ) async {
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('composer-inline-actions')), findsOneWidget);
    expect(find.byKey(const Key('composer-bottom-actions')), findsNothing);
    expect(find.byTooltip('Adicionar conteúdo'), findsOneWidget);
    expect(find.byTooltip('Entrada por voz em breve'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('composer-input')),
      'Olá, Orbit',
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('composer-inline-actions')), findsNothing);
    expect(find.byKey(const Key('composer-bottom-actions')), findsOneWidget);
    expect(find.byTooltip('Enviar mensagem'), findsOneWidget);
  });

  testWidgets('composer compacto posiciona o botão de upload na esquerda', (
    tester,
  ) async {
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();

    final addMenuRect = tester.getRect(
      find.byKey(const Key('composer-add-menu')),
    );
    final inputRect = tester.getRect(find.byKey(const Key('composer-input')));
    final inlineActionsRect = tester.getRect(
      find.byKey(const Key('composer-inline-actions')),
    );

    expect(addMenuRect.right, lessThan(inputRect.left));
    expect(inputRect.right, lessThan(inlineActionsRect.left));
  });

  testWidgets('menu do compositor oferece fontes de conteúdo', (tester) async {
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Adicionar conteúdo'));
    await tester.pumpAndSettle();

    expect(find.text('Câmera'), findsOneWidget);
    expect(find.text('Galeria'), findsOneWidget);
    expect(find.text('Arquivos'), findsOneWidget);
    expect(find.text('Habilidades'), findsNothing);
    expect(find.text('Conectores'), findsOneWidget);
  });

  testWidgets('usa voltar e oculta novo chat nas páginas secundárias', (
    tester,
  ) async {
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Conectores'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Voltar'), findsOneWidget);
    expect(find.byTooltip('Novo chat'), findsNothing);
    expect(find.text('Comunicação e agenda'), findsOneWidget);

    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();

    expect(find.text('O que devemos criar?'), findsOneWidget);
  });

  testWidgets('a faixa lateral não abre a sidebar nas páginas secundárias', (
    tester,
  ) async {
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Conectores'));
    await tester.pumpAndSettle();

    await tester.dragFrom(const Offset(32, 300), const Offset(80, 0));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Voltar'), findsOneWidget);
    expect(find.text('Recentes'), findsNothing);
  });

  testWidgets('arrastar na faixa lateral abre a sidebar', (tester) async {
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();

    await tester.dragFrom(const Offset(32, 300), const Offset(80, 0));
    await tester.pumpAndSettle();

    expect(find.text('Recentes'), findsOneWidget);
  });

  testWidgets('voltar do sistema restaura a tela anterior', (tester) async {
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Conectores'));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('O que devemos criar?'), findsOneWidget);
  });

  testWidgets('voltar do sistema retorna de um chat à área de trabalho', (
    tester,
  ) async {
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('composer-input')),
      'Planejamento semanal',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('send-button')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('send-button')));
    await tester.pump(const Duration(milliseconds: 25));
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();

    await tester.binding.handlePopRoute();
    await tester.pump();

    expect(find.text('O que devemos criar?'), findsOneWidget);
    expect(find.byTooltip('Abrir navegação'), findsOneWidget);
  });

  testWidgets('permite alternar modo de chat anônimo na tela inicial', (
    tester,
  ) async {
    final store = _MemoryConversationStore();
    await tester.pumpWidget(OrbitApp(store: store));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('anonymous-chat-button')), findsOneWidget);
    await tester.tap(find.byKey(const Key('anonymous-chat-button')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Modo anônimo ativado'), findsOneWidget);
    // O snackbar cobre o botão de enviar; aguarda ele sair antes de tocar.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('composer-input')), 'Segredo');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('send-button')));
    for (var index = 0; index < 60; index++) {
      await tester.pump(const Duration(milliseconds: 25));
    }
    await tester.pumpAndSettle();

    // Anonymous conversation should NOT be persisted to store
    expect(store.conversations, isEmpty);
  });

  testWidgets('pesquisa e filtra conectores por categoria e texto', (
    tester,
  ) async {
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Conectores'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('connectors-search-field')), findsOneWidget);
    expect(find.text('Todos'), findsOneWidget);
    expect(find.text('Comunicação'), findsOneWidget);
    expect(find.text('Arquivos e conteúdo'), findsWidgets);
    expect(find.text('Conectados'), findsOneWidget);

    // Filter by 'Comunicação'
    await tester.tap(find.text('Comunicação'));
    await tester.pumpAndSettle();
    expect(find.text('Gmail'), findsOneWidget);
    expect(find.text('Google Drive'), findsNothing);

    // Search query while in 'Comunicação'
    await tester.enterText(
      find.byKey(const Key('connectors-search-field')),
      'YouTube',
    );
    await tester.pumpAndSettle();
    expect(find.text('Nenhum conector encontrado'), findsOneWidget);

    // Back to 'Todos'
    await tester.tap(find.text('Todos'));
    await tester.pumpAndSettle();
    expect(
      find.text('Dados da conta e canais (somente leitura)'),
      findsOneWidget,
    );
    expect(find.text('Gmail'), findsNothing);
  });
}

class _MemoryConversationStore implements ConversationStore {
  List<Conversation> conversations = [];

  @override
  Future<List<Conversation>> load() async => conversations;

  @override
  Future<void> save(List<Conversation> value) async {
    conversations = List.of(value);
  }
}

/// Sobe o app com o modelo padrão já "no aparelho" (estados de teste do
/// [ModelDownloadManager] e motor de inferência dublê), para os fluxos de
/// composer e envio funcionarem sem disco nem llama.cpp.
Future<void> _pumpWithReadyModel(
  WidgetTester tester,
  _MemoryConversationStore store,
) async {
  ModelDownloadManager.instance
    ..debugSetStatus(kDefaultLlmModelId, ModelDownloadStatus.completed)
    ..debugModelFilePath = '/fake/orbit.gguf';
  LocalInferenceService.debugEngineFactory = () => _FakeInferenceEngine();
  addTearDown(() {
    ModelDownloadManager.instance.debugReset();
    ModelDownloadManager.instance.debugModelFilePath = null;
    LocalInferenceService.debugEngineFactory = null;
  });
  await tester.pumpWidget(OrbitApp(store: store));
  await tester.pumpAndSettle();
}

class _FakeInferenceEngine implements LocalInferenceEngine {
  @override
  String? get loadedModelId => kDefaultLlmModelId;

  @override
  Future<void> load(LlmModel model, String modelPath) async {}

  @override
  Stream<String> complete({required List<InferenceMessage> messages}) =>
      Stream.fromIterable(['Resposta ', 'do modelo ', 'local.']);

  @override
  Future<void> unload() async {}
}
