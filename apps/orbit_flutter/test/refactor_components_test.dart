import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_flutter/models/conversation.dart';
import 'package:orbit_flutter/models/google_service.dart';
import 'package:orbit_flutter/navigation/conversation_action.dart';
import 'package:orbit_flutter/orbit_apple_tokens.dart';
import 'package:orbit_flutter/orbit_icons.dart';
import 'package:orbit_flutter/screens/archive_page.dart';
import 'package:orbit_flutter/screens/connectors_page.dart';
import 'package:orbit_flutter/widgets/workspace_header.dart';

/// Cobre o que a refatoração moveu para fora de `main.dart`: os componentes
/// extraídos precisam manter textos, chaves, ícones e callbacks observáveis.
void main() {
  final date = DateTime.utc(2026, 11, 20);

  Conversation conversation({String id = 'c1', String title = 'Plano'}) =>
      Conversation(
        id: id,
        title: title,
        createdAt: date,
        updatedAt: date,
        turns: const [],
      );

  Widget host(Widget child) => MaterialApp(
    theme: ThemeData.dark(),
    home: Scaffold(body: child),
  );

  testWidgets('WorkspaceHeader alterna o modo anônimo na área de trabalho', (
    tester,
  ) async {
    var toggled = 0;
    final actions = <ConversationAction>[];
    await tester.pumpWidget(
      host(
        WorkspaceHeader(
          title: 'Orbit',
          conversation: null,
          isWorkspaceScreen: true,
          sidebarVisible: true,
          onToggleSidebar: () {},
          onBack: () {},
          onToggleAnonymous: () => toggled++,
          onConversationAction: (_, action) {},
        ),
      ),
    );

    // O botão só existe sem conversa selecionada, como no shell original.
    expect(find.byTooltip('Chat anônimo'), findsOneWidget);
    await tester.tap(find.byKey(const Key('anonymous-chat-button-desktop')));
    expect(toggled, 1);

    await tester.pumpWidget(
      host(
        WorkspaceHeader(
          title: 'Plano',
          conversation: conversation(),
          isWorkspaceScreen: true,
          sidebarVisible: true,
          onToggleSidebar: () {},
          onBack: () {},
          onToggleAnonymous: () {},
          onConversationAction: (_, action) => actions.add(action),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('anonymous-chat-button-desktop')),
      findsNothing,
    );

    await tester.tap(find.byTooltip('Ações da conversa'));
    await tester.pumpAndSettle();
    expect(find.text('Renomear'), findsOneWidget);
    expect(find.text('Arquivar'), findsOneWidget);
    expect(find.text('Excluir'), findsOneWidget);

    await tester.tap(find.text('Arquivar'));
    await tester.pumpAndSettle();
    expect(actions, [ConversationAction.archive]);
  });

  test('tokens do composer preservam os valores originais de design', () {
    expect(OrbitAppleTokens.composerSurface, const Color(0xFF1C1C1E));
    expect(OrbitAppleTokens.composerOutline, const Color(0xFF2C2C2E));
    expect(OrbitAppleTokens.composerInput, const Color(0xFFF2F2F7));
    expect(OrbitAppleTokens.composerHint, const Color(0xFF8E8E93));
    expect(OrbitAppleTokens.composerButtonLabel, const Color(0xFFE5E5E7));
    expect(
      OrbitAppleTokens.composerButtonDisabledSurface,
      const Color(0xFF242426),
    );
    expect(OrbitAppleTokens.privacyHighlight, const Color(0xFFFF9F0A));
  });

  testWidgets('ArchivePage restaura e exclui a conversa escolhida', (
    tester,
  ) async {
    final restored = <String>[];
    final deleted = <String>[];
    await tester.pumpWidget(
      host(
        ArchivePage(
          conversations: [conversation(id: 'a1', title: 'Arquivada')],
          onRestore: (item) => restored.add(item.id),
          onDelete: (item) => deleted.add(item.id),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Conversas arquivadas'), findsOneWidget);
    expect(find.text('Arquivada'), findsOneWidget);

    await tester.tap(find.byTooltip('Restaurar conversa'));
    await tester.pumpAndSettle();
    expect(restored, ['a1']);

    await tester.tap(find.byTooltip('Excluir conversa'));
    await tester.pumpAndSettle();
    expect(deleted, ['a1']);
  });

  testWidgets('ArchivePage mostra o estado vazio sem conversas', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        ArchivePage(
          conversations: const [],
          onRestore: (_) {},
          onDelete: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma conversa arquivada.'), findsOneWidget);
    expect(find.byIcon(OrbitIcons.archive), findsOneWidget);
  });

  testWidgets('ConnectorsPage filtra por categoria e conecta o serviço', (
    tester,
  ) async {
    final connected = <String>[];
    await tester.pumpWidget(
      host(
        ConnectorsPage(
          connectors: googleServices,
          connectedServices: const <String>{},
          accountEmail: null,
          connectingServiceId: null,
          onConnect: (connector) => connected.add(connector.id),
          onDisconnect: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Gmail'), findsOneWidget);
    await tester.tap(find.text('Arquivos e conteúdo'));
    await tester.pumpAndSettle();
    expect(find.text('Gmail'), findsNothing);
    expect(find.text('Google Drive'), findsOneWidget);

    await tester.tap(find.text('Conectar').first);
    await tester.pumpAndSettle();
    expect(connected, ['drive']);
  });

  testWidgets('ConnectorsPage mostra conta conectada e selo de conectado', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        ConnectorsPage(
          connectors: googleServices,
          connectedServices: const <String>{'gmail'},
          accountEmail: 'pessoa@example.com',
          connectingServiceId: null,
          onConnect: (_) {},
          onDisconnect: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('pessoa@example.com'), findsOneWidget);
    expect(find.text('Conectado'), findsOneWidget);
    expect(find.byIcon(OrbitIcons.checkCircle), findsWidgets);
    expect(find.textContaining('somente leitura'), findsWidgets);
  });
}
