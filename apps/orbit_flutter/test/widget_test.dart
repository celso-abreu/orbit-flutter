import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_flutter/main.dart';
import 'package:orbit_flutter/models/conversation.dart';
import 'package:orbit_flutter/models/llm_model.dart';
import 'package:orbit_flutter/services/conversation_store.dart';
import 'package:orbit_flutter/services/local_inference.dart';
import 'package:orbit_flutter/services/model_downloads.dart';

void main() {
  testWidgets('sem modelo o composer aceita texto e o envio pede o download',
      (tester) async {
    final store = _MemoryConversationStore();
    await tester.pumpWidget(OrbitApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('O que devemos criar?'), findsOneWidget);
    expect(find.byTooltip('Abrir navegação'), findsOneWidget);
    expect(find.byTooltip('Novo chat'), findsNothing);

    // A caixa de texto e o upload funcionam sempre; sem modelo no
    // aparelho, enviar aponta para a tela Modelos em vez de responder
    // com demonstração.
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('composer-input')))
          .enabled,
      isTrue,
    );
    await tester.enterText(
      find.byKey(const Key('composer-input')),
      'Olá, Orbit',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('send-button')));
    await tester.pumpAndSettle();

    expect(
      find.text('O chat precisa de um modelo no aparelho.'),
      findsOneWidget,
    );
    expect(store.conversations, isEmpty);

    // A ação do aviso leva direto à tela Modelos para baixar.
    await tester.tap(find.widgetWithText(SnackBarAction, 'Modelos'));
    await tester.pumpAndSettle();
    expect(find.text('Rápidos'), findsOneWidget);
    expect(find.textContaining('Nenhum modelo baixado'), findsOneWidget);
  });

  testWidgets('com modelo pronto, envia a mensagem e recebe a resposta local',
      (tester) async {
    final store = _MemoryConversationStore();
    await _pumpWithReadyModel(tester, store);

    await tester.enterText(
      find.byKey(const Key('composer-input')),
      'Revise meu projeto',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('send-button')));
    for (var index = 0; index < 40; index++) {
      await tester.pump(const Duration(milliseconds: 25));
    }
    await tester.pumpAndSettle();

    expect(find.textContaining('Resposta do modelo local.'), findsOneWidget);
    expect(store.conversations, hasLength(1));
    expect(store.conversations.single.turns.single.prompt, 'Revise meu projeto');
    expect(find.byTooltip('Abrir navegação'), findsOneWidget);

    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    expect(find.text('Recentes'), findsOneWidget);
  });

  testWidgets('composer compacto move as ações para baixo ao escrever',
      (tester) async {
    await _pumpWithReadyModel(tester, _MemoryConversationStore());

    expect(find.byKey(const Key('composer-inline-actions')), findsOneWidget);
    expect(find.byKey(const Key('composer-bottom-actions')), findsNothing);
    expect(find.byTooltip('Adicionar conteúdo'), findsOneWidget);
    // O microfone stub saiu do composer: só entra quando a voz existir.
    expect(find.byTooltip('Entrada por voz em breve'), findsNothing);

    await tester.enterText(
      find.byKey(const Key('composer-input')),
      'Olá, Orbit',
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('composer-inline-actions')), findsNothing);
    expect(find.byKey(const Key('composer-bottom-actions')), findsOneWidget);
    expect(find.byTooltip('Enviar mensagem'), findsOneWidget);
  });

  testWidgets('composer compacto posiciona o botão de upload na esquerda',
      (tester) async {
    await _pumpWithReadyModel(tester, _MemoryConversationStore());

    final addMenuRect =
        tester.getRect(find.byKey(const Key('composer-add-menu')));
    final inputRect =
        tester.getRect(find.byKey(const Key('composer-input')));
    final inlineActionsRect =
        tester.getRect(find.byKey(const Key('composer-inline-actions')));

    expect(addMenuRect.right, lessThan(inputRect.left));
    expect(inputRect.right, lessThan(inlineActionsRect.left));
  });

  testWidgets('menu do compositor oferece fontes de conteúdo', (tester) async {
    await _pumpWithReadyModel(tester, _MemoryConversationStore());

    await tester.tap(find.byTooltip('Adicionar conteúdo'));
    await tester.pumpAndSettle();

    expect(find.text('Câmera'), findsOneWidget);
    expect(find.text('Galeria'), findsOneWidget);
    expect(find.text('Arquivos'), findsOneWidget);
    expect(find.text('Habilidades'), findsNothing);
    expect(find.text('Conectores'), findsOneWidget);
    // Câmera e galeria funcionam de verdade: sem legenda "Em breve".
    expect(find.text('Em breve'), findsNothing);
  });

  testWidgets('usa voltar e oculta novo chat nas páginas secundárias',
      (tester) async {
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

  testWidgets('a faixa lateral não abre a sidebar nas páginas secundárias',
      (tester) async {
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

  testWidgets('voltar do sistema retorna de um chat à área de trabalho',
      (tester) async {
    final store = _MemoryConversationStore();
    await _pumpWithReadyModel(tester, store);

    await tester.enterText(
      find.byKey(const Key('composer-input')),
      'Planejamento semanal',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('send-button')));
    await tester.pump(const Duration(milliseconds: 25));
    await tester.pump();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();

    await tester.binding.handlePopRoute();
    await tester.pump();

    expect(find.text('O que devemos criar?'), findsOneWidget);
    expect(find.byTooltip('Abrir navegação'), findsOneWidget);
  });

  testWidgets('permite alternar modo de chat anônimo na tela inicial',
      (tester) async {
    final store = _MemoryConversationStore();
    await tester.pumpWidget(OrbitApp(store: store));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('anonymous-chat-button')), findsOneWidget);
    await tester.tap(find.byKey(const Key('anonymous-chat-button')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Modo anônimo ativado'), findsOneWidget);
    // O selo "Anônimo" saiu: o estado fica no ícone do botão.
    expect(find.text('Anônimo'), findsNothing);

    // Conversas anônimas nunca são persistidas.
    expect(store.conversations, isEmpty);

    // O snackbar do modo anônimo dura 2 s; avança o tempo para descartá-lo.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('pesquisa e filtra conectores por categoria e texto',
      (tester) async {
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
      find.text('Dados da conta e canais'),
      findsOneWidget,
    );
    expect(find.text('Gmail'), findsNothing);
  });

  testWidgets('favoritar conversa fixa um atalho na tela Favoritos',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final date = DateTime.utc(2026, 12, 1);
    final store = _MemoryConversationStore()
      ..conversations = [
        Conversation(
          id: 'fav-1',
          title: 'Ideias de produto',
          createdAt: date,
          updatedAt: date,
          turns: const [],
        ),
      ];
    await tester.pumpWidget(OrbitApp(store: store));
    await tester.pumpAndSettle();

    // A conversa semeada aparece em 'Recentes' logo após o carregamento.
    expect(find.text('Ideias de produto'), findsOneWidget);

    // A estrela no menu da conversa marca a favorita.
    await tester.tap(find.byKey(const Key('conversation-row-actions')));
    await tester.pumpAndSettle();
    expect(find.text('Favoritar'), findsOneWidget);
    await tester.tap(find.text('Favoritar'));
    await tester.pumpAndSettle();
    expect(store.conversations.single.isFavorite, isTrue);

    await tester.tap(find.byTooltip('Favoritos'));
    await tester.pumpAndSettle();
    expect(find.text('Conversas com estrela, sempre à mão.'), findsOneWidget);
    expect(find.text('Conversas favoritas'), findsOneWidget);
    expect(find.byTooltip('Remover favorito'), findsOneWidget);

    // Remover a estrela esvazia a tela.
    await tester.tap(find.byTooltip('Remover favorito'));
    await tester.pumpAndSettle();
    expect(store.conversations.single.isFavorite, isFalse);
    expect(find.text('Nenhum favorito ainda.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('automações abre a tela em breve', (tester) async {
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    // Automações agora é um atalho horizontal só de ícone (tooltip).
    await tester.tap(find.byTooltip('Automações'));
    await tester.pumpAndSettle();

    expect(find.text('Automações em breve'), findsOneWidget);
    expect(
      find.text(
        'Esta tela vai receber fluxos automáticos em uma próxima versão.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}

/// Sobe o app com o modelo padrão já "no aparelho" (estados de teste do
/// [ModelDownloadManager] e motor de inferência dublê), para os fluxos de
/// composer e envio funcionarem sem disco nem llama.cpp.
Future<void> _pumpWithReadyModel(
  WidgetTester tester,
  _MemoryConversationStore store,
) async {
  ModelDownloadManager.instance
    ..debugSetStatus('llama-3.2-3b', ModelDownloadStatus.completed)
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

/// Motor de inferência dublê: responde em streaming sem carregar GGUF.
class _FakeInferenceEngine implements LocalInferenceEngine {
  @override
  String? get loadedModelId => 'llama-3.2-3b';

  @override
  Future<void> load(LlmModel model, String modelPath) async {}

  @override
  Stream<String> complete({required List<InferenceMessage> messages}) =>
      Stream.fromIterable(['Resposta ', 'do modelo ', 'local.']);

  @override
  Future<void> unload() async {}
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