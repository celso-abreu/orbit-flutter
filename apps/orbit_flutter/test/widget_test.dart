import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_flutter/main.dart';
import 'package:orbit_flutter/models/conversation.dart';
import 'package:orbit_flutter/services/conversation_store.dart';

void main() {
  testWidgets('exibe a tela inicial e salva uma conversa demonstrativa', (tester) async {
    final store = _MemoryConversationStore();
    await tester.pumpWidget(OrbitApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('O que devemos criar?'), findsOneWidget);
    expect(find.byTooltip('Novo chat'), findsNothing);
    await tester.enterText(find.byKey(const Key('composer-input')), 'Revise meu projeto');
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

  testWidgets('usa voltar e oculta novo chat nas páginas secundárias', (tester) async {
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

  testWidgets('a faixa lateral não abre a sidebar nas páginas secundárias', (tester) async {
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

  testWidgets('voltar do sistema retorna da conversa à área de trabalho', (tester) async {
    final createdAt = DateTime(2026, 1, 1);
    final store = _MemoryConversationStore([
      Conversation(
        id: 'planejamento',
        title: 'Planejamento semanal',
        createdAt: createdAt,
        updatedAt: createdAt,
        turns: const [],
      ),
    ]);
    await tester.pumpWidget(OrbitApp(key: UniqueKey(), store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Planejamento semanal'));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('O que devemos criar?'), findsOneWidget);
    expect(find.byTooltip('Abrir navegação'), findsOneWidget);
  });
}

class _MemoryConversationStore implements ConversationStore {
  _MemoryConversationStore([List<Conversation>? initialConversations])
      : conversations = List.of(initialConversations ?? const []);

  List<Conversation> conversations;

  @override
  Future<List<Conversation>> load() async => conversations;

  @override
  Future<void> save(List<Conversation> value) async {
    conversations = List.of(value);
  }
}
