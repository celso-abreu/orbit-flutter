import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_flutter/main.dart';
import 'package:orbit_flutter/models/conversation.dart';
import 'package:orbit_flutter/orbit_apple_tokens.dart';
import 'package:orbit_flutter/services/conversation_store.dart';

const _separatorKey = Key('workspace-sidebar-separator');
const _headerKey = Key('workspace-header');

void main() {
  testWidgets('desktop mantém só uma divisão vertical discreta',
      (tester) async {
    _useViewport(tester, const Size(1280, 900), pixelRatio: 3);
    await tester.pumpWidget(OrbitApp(store: _EmptyConversationStore()));
    await tester.pumpAndSettle();

    final sidebar = find.byType(OrbitSidebar);
    final separator = find.byKey(_separatorKey);
    final divider = tester.widget<VerticalDivider>(separator);
    final header = tester.widget<Container>(find.byKey(_headerKey));

    expect(find.byType(VerticalDivider), findsOneWidget);
    expect(divider.color, OrbitAppleTokens.workspaceSeparator);
    // Espessura zero é a hairline de um pixel físico do Flutter.
    expect(divider.thickness, 0);
    expect(divider.width, 1);
    expect(tester.getSize(separator).width, 1);
    expect(tester.getRect(separator).left, tester.getRect(sidebar).right);
    expect(tester.getSize(separator).height, tester.getSize(sidebar).height);
    expect(header.decoration, isNull);
    expect(header.constraints!.minHeight, 64);
    expect(
      find.descendant(of: sidebar, matching: find.byType(Divider)),
      findsNothing,
    );
    expect(find.text('Demonstração local'), findsOneWidget);
    expect(find.byKey(const Key('composer-input')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ocultar a sidebar remove a divisão e preserva a navegação',
      (tester) async {
    _useViewport(tester, const Size(1280, 900));
    await tester.pumpWidget(OrbitApp(store: _EmptyConversationStore()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Ocultar barra lateral'));
    await tester.pumpAndSettle();
    expect(find.byType(OrbitSidebar), findsNothing);
    expect(find.byKey(_separatorKey), findsNothing);
    expect(find.byKey(_headerKey), findsOneWidget);
    expect(find.byKey(const Key('composer-input')), findsOneWidget);

    await tester.tap(find.byTooltip('Mostrar barra lateral'));
    await tester.pumpAndSettle();
    expect(find.byKey(_separatorKey), findsOneWidget);
    expect(find.text('Demonstração local'), findsOneWidget);

    await tester.tap(find.text('Conectores'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Voltar'), findsOneWidget);
    expect(
      tester.widget<Container>(find.byKey(_headerKey)).decoration,
      isNull,
    );
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(find.text('O que devemos criar?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('drawer compacto mantém perfil sem separador horizontal',
      (tester) async {
    _useViewport(tester, const Size(390, 844), pixelRatio: 3);
    await tester.pumpWidget(OrbitApp(store: _EmptyConversationStore()));
    await tester.pumpAndSettle();

    expect(find.byKey(_headerKey), findsNothing);
    expect(find.byKey(_separatorKey), findsNothing);
    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();

    final sidebar = find.byType(OrbitSidebar);
    expect(sidebar, findsOneWidget);
    expect(
      find.descendant(of: sidebar, matching: find.byType(Divider)),
      findsNothing,
    );
    expect(find.text('Demonstração local'), findsOneWidget);
    expect(find.byType(VerticalDivider), findsNothing);

    await tester.tap(find.text('Conectores'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Voltar'), findsOneWidget);
    expect(find.text('Comunicação e agenda'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('alto contraste reforça só a divisão vertical com texto ampliado',
      (tester) async {
    _useViewport(tester, const Size(1280, 1000), pixelRatio: 3);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(highContrast: true);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(OrbitApp(store: _EmptyConversationStore()));
    await tester.pumpAndSettle();

    final divider = tester.widget<VerticalDivider>(find.byKey(_separatorKey));
    expect(divider.color, OrbitAppleTokens.primaryLabel);
    expect(divider.thickness, 1);
    expect(divider.width, 1);
    expect(
      tester.widget<Container>(find.byKey(_headerKey)).decoration,
      isNull,
    );
    expect(
      find.descendant(
        of: find.byType(OrbitSidebar),
        matching: find.byType(Divider),
      ),
      findsNothing,
    );
    expect(find.byKey(const Key('composer-input')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

void _useViewport(
  WidgetTester tester,
  Size logicalSize, {
  double pixelRatio = 1,
}) {
  tester.view.devicePixelRatio = pixelRatio;
  tester.view.physicalSize = logicalSize * pixelRatio;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

class _EmptyConversationStore implements ConversationStore {
  @override
  Future<List<Conversation>> load() async => [];

  @override
  Future<void> save(List<Conversation> conversations) async {}
}
