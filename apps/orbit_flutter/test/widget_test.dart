import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_flutter/main.dart';
import 'package:orbit_flutter/models/conversation.dart';
import 'package:orbit_flutter/services/conversation_store.dart';

void main() {
  testWidgets('exibe a tela inicial e salva uma conversa demonstrativa', (tester) async {
    _usePhone(tester);
    final store = _MemoryConversationStore();
    await tester.pumpWidget(OrbitApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('Pergunte o que quiser.'), findsOneWidget);
    expect(find.byTooltip('Novo chat'), findsNothing);
    await tester.enterText(find.byKey(const Key('composer-input')), 'Revise meu projeto');
    await tester.pump();
    await tester.tap(find.byKey(const Key('send-button')));
    for (var index = 0; index < 60; index++) {
      await tester.pump(const Duration(milliseconds: 25));
    }
    await tester.pumpAndSettle();

    expect(find.textContaining('Entendi o pedido sobre'), findsOneWidget);
    expect(store.conversations, hasLength(1));
    expect(store.conversations.single.turns.single.prompt, 'Revise meu projeto');
    expect(find.byTooltip('Abrir navegação'), findsOneWidget);
    expect(find.byTooltip('Novo chat'), findsNothing);

    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    expect(find.text('Recentes'), findsOneWidget);
  });

  testWidgets('composer compacto move as ações para baixo ao escrever', (tester) async {
    _usePhone(tester);
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('composer-inline-actions')), findsOneWidget);
    expect(find.byKey(const Key('composer-bottom-actions')), findsNothing);
    expect(find.byTooltip('Adicionar conteúdo'), findsOneWidget);
    // Microfone oculto até a entrada por voz existir de verdade.
    expect(find.byTooltip('Entrada por voz em breve'), findsNothing);

    await tester.enterText(find.byKey(const Key('composer-input')), 'Olá, Orbit');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('composer-inline-actions')), findsNothing);
    expect(find.byKey(const Key('composer-bottom-actions')), findsOneWidget);
    expect(find.byTooltip('Enviar mensagem'), findsOneWidget);
  });

  testWidgets('composer compacto posiciona o botão de upload na esquerda', (tester) async {
    _usePhone(tester);
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();

    final addMenuRect = tester.getRect(find.byKey(const Key('composer-add-menu')));
    final inputRect = tester.getRect(find.byKey(const Key('composer-input')));
    final inlineActionsRect = tester.getRect(find.byKey(const Key('composer-inline-actions')));

    expect(addMenuRect.right, lessThan(inputRect.left));
    expect(inputRect.right, lessThan(inlineActionsRect.left));
  });

  testWidgets('menu do compositor oferece fontes de conteúdo', (tester) async {
    _usePhone(tester);
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Adicionar conteúdo'));
    await tester.pumpAndSettle();

    // Câmera e galeria ficam ocultas até serem implementadas.
    expect(find.text('Câmera'), findsNothing);
    expect(find.text('Galeria'), findsNothing);
    expect(find.text('Arquivos'), findsOneWidget);
    expect(find.text('Habilidades'), findsNothing);
    expect(find.text('Conectores'), findsOneWidget);
  });

  testWidgets('usa voltar e oculta novo chat nas páginas secundárias', (tester) async {
    _usePhone(tester);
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

    expect(find.text('Pergunte o que quiser.'), findsOneWidget);
  });

  testWidgets('a faixa lateral não abre a sidebar nas páginas secundárias', (tester) async {
    _usePhone(tester);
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
    _usePhone(tester);
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();

    await tester.dragFrom(const Offset(32, 300), const Offset(80, 0));
    await tester.pumpAndSettle();

    expect(find.text('Recentes'), findsOneWidget);
  });

  testWidgets('voltar do sistema restaura a tela anterior', (tester) async {
    _usePhone(tester);
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Conectores'));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Pergunte o que quiser.'), findsOneWidget);
  });

  testWidgets('voltar do sistema retorna de um chat à área de trabalho', (tester) async {
    _usePhone(tester);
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

    expect(find.text('Pergunte o que quiser.'), findsOneWidget);
    expect(find.byTooltip('Abrir navegação'), findsOneWidget);
  });

  testWidgets('permite alternar modo de chat anônimo na tela inicial', (tester) async {
    _usePhone(tester);
    final store = _MemoryConversationStore();
    await tester.pumpWidget(OrbitApp(store: store));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('anonymous-chat-button')), findsOneWidget);
    await tester.tap(find.byKey(const Key('anonymous-chat-button')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Modo anônimo ativado'), findsOneWidget);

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

  testWidgets('histórico salvo aparece na barra lateral ao abrir o app', (
    tester,
  ) async {
    _usePhone(tester);
    final at = DateTime(2026, 11, 14, 9);
    final store = _MemoryConversationStore()
      ..conversations = [
        Conversation(
          id: 'salva',
          title: 'Conversa salva',
          createdAt: at,
          updatedAt: at,
          turns: const [],
        ),
      ];
    await tester.pumpWidget(OrbitApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    expect(find.text('Conversa salva'), findsOneWidget);
    expect(find.text('Seus chats aparecerão aqui'), findsNothing);
  });

  testWidgets('ponto de partida só preenche o composer', (tester) async {
    _usePhone(tester);
    final store = _MemoryConversationStore();
    await tester.pumpWidget(OrbitApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Planejar minha semana'));
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(
      find.byKey(const Key('composer-input')),
    );
    expect(field.controller!.text, startsWith('Ajude-me a planejar'));
    expect(store.conversations, isEmpty);
    expect(find.text('Pergunte o que quiser.'), findsOneWidget);
  });

  testWidgets('composer continua editável enquanto o Orbit responde', (
    tester,
  ) async {
    _usePhone(tester);
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('composer-input')), 'Oi');
    await tester.pump();
    await tester.tap(find.byKey(const Key('send-button')));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byTooltip('Parar resposta'), findsOneWidget);
    final field = tester.widget<TextField>(
      find.byKey(const Key('composer-input')),
    );
    expect(field.enabled, isNot(false));
    await tester.enterText(find.byKey(const Key('composer-input')), 'E mais');
    await tester.pump();
    expect(find.text('E mais'), findsOneWidget);
    // Enquanto gera, o botão continua sendo "Parar", mesmo com rascunho.
    expect(find.byTooltip('Parar resposta'), findsOneWidget);

    for (var index = 0; index < 60; index++) {
      await tester.pump(const Duration(milliseconds: 25));
    }
    await tester.pumpAndSettle();
    expect(find.byTooltip('Enviar mensagem'), findsOneWidget);
    expect(find.text('E mais'), findsOneWidget);
  });

  testWidgets('modo anônimo fica visível de forma persistente', (tester) async {
    _usePhone(tester);
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('anonymous-chat-button')));
    await tester.pumpAndSettle();
    expect(find.text('Conversa anônima.'), findsOneWidget);
    expect(find.byTooltip('Desativar chat anônimo'), findsOneWidget);

    // O aviso não some sozinho (não é um snackbar).
    await tester.pump(const Duration(seconds: 5));
    expect(find.textContaining('Modo anônimo ativado'), findsOneWidget);

    await tester.tap(find.byKey(const Key('anonymous-chat-button')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Modo anônimo ativado'), findsNothing);
    expect(find.text('Pergunte o que quiser.'), findsOneWidget);
  });

  testWidgets('conectores: busca é o único controle; sem título duplicado', (
    tester,
  ) async {
    _usePhone(tester);
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Conectores'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('connectors-search-field')), findsOneWidget);
    // Título só na barra do app (auditoria C6); sem chips de filtro.
    expect(find.text('Conectores'), findsOneWidget);
    expect(find.text('Serviços Google'), findsNothing);
    expect(find.text('Todos'), findsNothing);
    expect(find.text('Comunicação e agenda'), findsOneWidget);
    expect(find.text('Arquivos e conteúdo'), findsOneWidget);
    expect(find.text('Conectar'), findsWidgets);

    await tester.enterText(
      find.byKey(const Key('connectors-search-field')),
      'gmail',
    );
    await tester.pumpAndSettle();
    expect(find.text('Gmail'), findsOneWidget);
    expect(find.text('Google Drive'), findsNothing);

    await tester.enterText(
      find.byKey(const Key('connectors-search-field')),
      'Notion',
    );
    await tester.pumpAndSettle();
    expect(find.text('Nenhum conector encontrado'), findsOneWidget);

    await tester.tap(find.byTooltip('Limpar busca'));
    await tester.pumpAndSettle();
    expect(find.text('Dados da conta e canais'), findsOneWidget);
    expect(find.text('Gmail'), findsOneWidget);
  });

  testWidgets('conectar sem Google configurado mostra mensagem simples', (
    tester,
  ) async {
    _usePhone(tester);
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Conectores'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Conectar Gmail'));
    await tester.pump();

    expect(
      find.textContaining('ainda não está disponível neste aparelho'),
      findsOneWidget,
    );
    expect(find.textContaining('OAuth'), findsNothing);
    expect(find.textContaining('Exception'), findsNothing);
  });

  testWidgets('arquivar mostra desfazer e a conversa volta para Recentes', (
    tester,
  ) async {
    _usePhone(tester);
    final store = _MemoryConversationStore()
      ..conversations = [_conversation('a', 'Plano de viagem')];
    await tester.pumpWidget(OrbitApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Ações da conversa Plano de viagem'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Arquivar'));
    await tester.pumpAndSettle();

    expect(store.conversations.single.isArchived, isTrue);
    expect(find.text('Conversa arquivada.'), findsOneWidget);

    await tester.tap(find.text('Desfazer'));
    await tester.pumpAndSettle();
    expect(store.conversations.single.isArchived, isFalse);
  });

  testWidgets('restaurar mantém a pessoa em Arquivadas e oferece abrir', (
    tester,
  ) async {
    _usePhone(tester);
    final store = _MemoryConversationStore()
      ..conversations = [
        _conversation('a', 'Plano de viagem', archived: true),
        _conversation('b', 'Lista de compras', archived: true),
      ];
    await tester.pumpWidget(OrbitApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Arquivadas'));
    await tester.pumpAndSettle();

    // Título uma vez só (barra do app); sem "Conversas arquivadas".
    expect(find.text('Arquivadas'), findsOneWidget);
    expect(find.text('Conversas arquivadas'), findsNothing);

    await tester.tap(find.bySemanticsLabel('Restaurar Plano de viagem'));
    await tester.pumpAndSettle();

    expect(find.text('Conversa restaurada.'), findsOneWidget);
    expect(find.text('Lista de compras'), findsOneWidget);
    expect(find.text('Plano de viagem'), findsNothing);
    expect(
      store.conversations.firstWhere((c) => c.id == 'a').isArchived,
      isFalse,
    );

    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    expect(find.text('Plano de viagem'), findsWidgets);
    expect(find.byTooltip('Abrir navegação'), findsOneWidget);
  });

  testWidgets('arquivada abre prévia somente leitura com restaurar e abrir', (
    tester,
  ) async {
    _usePhone(tester);
    final store = _MemoryConversationStore()
      ..conversations = [
        _conversation('a', 'Plano de viagem', archived: true),
      ];
    await tester.pumpWidget(OrbitApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Arquivadas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plano de viagem'));
    await tester.pumpAndSettle();

    expect(find.text('Roteiro de 3 dias'), findsOneWidget);
    expect(find.byKey(const Key('composer-input')), findsNothing);
    await tester.tap(find.text('Restaurar e abrir'));
    await tester.pumpAndSettle();

    expect(store.conversations.single.isArchived, isFalse);
    expect(find.byKey(const Key('composer-input')), findsOneWidget);
  });

  testWidgets('arquivadas vazia explica como arquivar', (tester) async {
    _usePhone(tester);
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Arquivadas'));
    await tester.pumpAndSettle();

    expect(find.text('Nenhuma conversa arquivada'), findsOneWidget);
  });

  testWidgets('tablet: rail com destinos e conta; sem AppBar de celular', (
    tester,
  ) async {
    _useSize(tester, const Size(800, 1280));
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();

    expect(find.byType(OrbitSidebar), findsNothing);
    expect(find.text('Conectores'), findsOneWidget);
    expect(find.text('Arquivadas'), findsOneWidget);
    expect(find.byTooltip('Nova conversa'), findsOneWidget);
    expect(find.byTooltip('Abrir navegação'), findsOneWidget);

    await tester.tap(find.text('Conectores'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Voltar'), findsOneWidget);
    expect(find.text('Comunicação e agenda'), findsOneWidget);

    // O menu do rail abre a barra completa, com Recentes.
    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    expect(find.byType(OrbitSidebar), findsOneWidget);
    expect(find.text('Recentes'), findsOneWidget);
  });

  testWidgets('início: ancorado embaixo no celular, centrado no tablet', (
    tester,
  ) async {
    _usePhone(tester);
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();
    final phoneTitle = tester.getCenter(find.text('Pergunte o que quiser.'));
    final phoneComposer = tester.getTopLeft(find.byKey(const Key('composer')));

    _useSize(tester, const Size(800, 1280));
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();
    final tabletTitle = tester.getCenter(find.text('Pergunte o que quiser.'));
    final tabletComposer =
        tester.getTopLeft(find.byKey(const Key('composer')));

    // No celular o bloco encosta no composer; no tablet sobra espaço entre.
    final phoneGap = phoneComposer.dy - phoneTitle.dy;
    final tabletGap = tabletComposer.dy - tabletTitle.dy;
    expect(tabletGap, greaterThan(phoneGap + 150));
  });
}

Conversation _conversation(String id, String title, {bool archived = false}) {
  final at = DateTime.now().subtract(const Duration(hours: 1));
  return Conversation(
    id: id,
    title: title,
    createdAt: at,
    updatedAt: at,
    isArchived: archived,
    turns: [
      ChatTurn(
        id: '$id-1',
        prompt: 'Roteiro de 3 dias',
        response: 'Dia 1: centro histórico.',
        createdAt: at,
      ),
    ],
  );
}

void _usePhone(WidgetTester tester) => _useSize(tester, const Size(412, 892));

void _useSize(WidgetTester tester, Size size) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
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
