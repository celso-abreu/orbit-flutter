import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_flutter/app.dart';
import 'package:orbit_flutter/models/conversation.dart';
import 'package:orbit_flutter/services/conversation_store.dart';
import 'package:orbit_flutter/widgets/orbit_conversation_row.dart';

void main() {
  testWidgets('exibe a tela inicial e salva uma conversa demonstrativa', (
    tester,
  ) async {
    final store = _MemoryConversationStore();
    await tester.pumpWidget(OrbitApp(store: store));
    await tester.pumpAndSettle();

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

    expect(find.textContaining('Entendi o pedido sobre'), findsOneWidget);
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

  testWidgets('renomear não usa o controlador depois de descartado', (
    tester,
  ) async {
    // Em desktop a lista de conversas fica na sidebar, sem abrir o drawer.
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.reset);

    final store = _MemoryConversationStore()
      ..conversations = [
        Conversation(
          id: 'c1',
          title: 'Conversa antiga',
          createdAt: DateTime.utc(2026, 12, 1),
          updatedAt: DateTime.utc(2026, 12, 2),
          turns: const [],
        ),
      ];
    await tester.pumpWidget(OrbitApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Ações da conversa').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Renomear'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    // Fecha a rota por completo: era aqui que o diálogo voltava a ler o
    // controlador já descartado pela função que chamou `showDialog`.
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Renomear conversa'), findsNothing);
  });

  testWidgets('histórico carregado aparece na sidebar sem ação do usuário', (
    tester,
  ) async {
    // Regressão: `_loadConversations` gravava a lista sem `setState`, então a
    // sidebar só era preenchida depois de qualquer outra interação.
    // Em telas >= 900 px a sidebar é montada direto no shell (no mobile ela
    // vive no drawer e só aparece quando aberta).
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.reset);

    final store = _MemoryConversationStore()
      ..conversations = [
        Conversation(
          id: 'c1',
          title: 'Conversa carregada',
          createdAt: DateTime.utc(2026, 12, 1),
          updatedAt: DateTime.utc(2026, 12, 2),
          turns: const [],
        ),
      ];
    await tester.pumpWidget(OrbitApp(store: store));
    await tester.pumpAndSettle();

    expect(find.byType(OrbitConversationRow), findsOneWidget);
    expect(find.text('Conversa carregada'), findsOneWidget);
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
