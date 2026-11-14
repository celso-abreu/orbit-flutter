// "Reduzir movimento" (Configurações › Acessibilidade › Remover animações no
// Android). O Flutter expõe isso como MediaQuery.disableAnimations; o Orbit lê
// via OrbitMotion.reduced/of.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_flutter/main.dart';
import 'package:orbit_flutter/models/conversation.dart';
import 'package:orbit_flutter/services/conversation_store.dart';
import 'package:orbit_flutter/ui/components/orbit_mark.dart';
import 'package:orbit_flutter/ui/theme/orbit_theme.dart';

Widget _withMotion({required bool reduced, required Widget child}) =>
    MediaQuery(
      data: MediaQueryData(disableAnimations: reduced),
      child: MaterialApp(
        theme: buildOrbitTheme(),
        home: Scaffold(body: Center(child: child)),
      ),
    );

void main() {
  testWidgets('OrbitMotion.of zera durações quando o sistema pede', (
    tester,
  ) async {
    late Duration normal;
    late Duration reduced;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(),
        child: Builder(
          builder: (context) {
            normal = OrbitMotion.of(context, OrbitMotion.base);
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Builder(
          builder: (context) {
            reduced = OrbitMotion.of(context, OrbitMotion.base);
            return const SizedBox();
          },
        ),
      ),
    );

    expect(normal, OrbitMotion.base);
    expect(reduced, Duration.zero);
  });

  testWidgets('indicador de atividade gira normalmente', (tester) async {
    await tester.pumpWidget(
      _withMotion(reduced: false, child: const OrbitActivity()),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('indicador de atividade fica parado com movimento reduzido', (
    tester,
  ) async {
    await tester.pumpWidget(
      _withMotion(reduced: true, child: const OrbitActivity()),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isFalse);
    // Com a rotação parada, a árvore assenta (com rotação, nunca assentaria).
    await tester.pumpAndSettle();
  });

  testWidgets('app inteiro: resposta aparece sem streaming nem animação', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    tester.view
      ..physicalSize = const Size(412, 892)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(OrbitApp(store: _MemoryStore()));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('composer-input')),
      'Explique órbitas',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('send-button')));
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump(const Duration(milliseconds: 200));

    // Sem revelação palavra por palavra: aos 200 ms a resposta já está
    // completa (com streaming, só ~8 palavras teriam aparecido) e o indicador
    // de atividade já saiu.
    expect(find.textContaining('inteligência artificial.'), findsOneWidget);
    expect(find.byTooltip('Parar resposta'), findsNothing);
    expect(find.byType(OrbitActivity), findsNothing);

    // Ripple do toque e cursor são animações do Material (não seguem
    // disableAnimations) e duram < 1 s. Uma animação contínua do Orbit ainda
    // estaria rodando aqui.
    await tester.pump(const Duration(seconds: 1));
    expect(tester.hasRunningAnimations, isFalse);
  });
}

class _MemoryStore implements ConversationStore {
  List<Conversation> conversations = [];

  @override
  Future<List<Conversation>> load() async => conversations;

  @override
  Future<void> save(List<Conversation> value) async {
    conversations = List.of(value);
  }
}
