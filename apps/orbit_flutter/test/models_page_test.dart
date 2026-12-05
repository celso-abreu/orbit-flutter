import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_flutter/app.dart';
import 'package:orbit_flutter/models/conversation.dart';
import 'package:orbit_flutter/orbit_icons.dart';
import 'package:orbit_flutter/services/conversation_store.dart';
import 'package:orbit_flutter/services/model_settings_store.dart';

void main() {
  testWidgets('exibe o catálogo de modelos GGUF Q4_K_M em três níveis', (
    tester,
  ) async {
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();

    expect(find.text('O que devemos criar?'), findsOneWidget);

    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Modelos'));
    await tester.pumpAndSettle();

    expect(find.textContaining('GGUF Q4_K_M escolhidos'), findsOneWidget);
    expect(find.text('Rápidos'), findsOneWidget);
    expect(find.text('Qwen3.5 0.8B'), findsOneWidget);
    expect(find.text('LFM2.5 1.2B Instruct'), findsOneWidget);

    // A lista constrói os cartões sob demanda: rola até o fim coletando
    // todos os textos esperados. Os SelectableText dos cartões também
    // criam Scrollables, então o arrasto usa a ListView nomeada diretamente.
    const alvos = [
      'Llama 3.2 1B Instruct',
      'Qwen3 1.7B',
      'Equilibrados',
      'Qwen2.5 3B Instruct',
      'Llama 3.2 3B Instruct',
      'SmolLM3 3B',
      'Inteligentes',
      'Qwen3.5 4B',
      'Phi-4-mini Instruct',
      'Gemma 3 4B',
      'Gemma 4 E2B',
    ];
    final encontrados = <String>{};
    for (var passo = 0; passo < 30; passo++) {
      for (final alvo in alvos) {
        if (find.text(alvo).evaluate().isNotEmpty) {
          encontrados.add(alvo);
        }
      }
      if (encontrados.length == alvos.length) break;
      await tester.drag(
        find.byKey(const Key('models-list')),
        const Offset(0, -260),
      );
      await tester.pumpAndSettle();
    }
    expect(encontrados, containsAll(alvos));

    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(find.text('O que devemos criar?'), findsOneWidget);
  });

  testWidgets('selecionar um modelo salva a escolha', (tester) async {
    final settingsStore = _MemoryModelSettingsStore();
    await tester.pumpWidget(
      OrbitApp(store: _MemoryConversationStore(), modelStore: settingsStore),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Modelos'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Qwen3.5 0.8B'));
    await tester.pumpAndSettle();

    expect(settingsStore.savedModelId, 'qwen3.5-0.8b');
    expect(
      find.textContaining('Modelo selecionado: Qwen3.5 0.8B'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(find.text('O que devemos criar?'), findsOneWidget);
  });

  testWidgets('restaura o modelo salvo como selecionado', (tester) async {
    final settingsStore = _MemoryModelSettingsStore(
      savedModelId: 'gemma-4-e2b',
    );
    await tester.pumpWidget(
      OrbitApp(store: _MemoryConversationStore(), modelStore: settingsStore),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Modelos'));
    await tester.pumpAndSettle();

    // O card do modelo salvo volta com a marca de seleção; a lista constrói
    // os cartões sob demanda, então rola até ele aparecer.
    final card = find.byKey(const Key('model-card-gemma-4-e2b'));
    for (var passo = 0; passo < 30 && card.evaluate().isEmpty; passo++) {
      await tester.drag(
        find.byKey(const Key('models-list')),
        const Offset(0, -260),
      );
      await tester.pumpAndSettle();
    }
    expect(card, findsOneWidget);
    expect(
      find.descendant(of: card, matching: find.byIcon(OrbitIcons.checkCircle)),
      findsOneWidget,
    );
  });

  testWidgets('navegação leva ao download do modelo', (tester) async {
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();

    // Sem demo e sem chip na tela inicial: a navegação leva à tela Modelos,
    // onde o modelo pendente aparece com o botão de download.
    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Modelos'));
    await tester.pumpAndSettle();

    expect(find.text('Rápidos'), findsOneWidget);
    expect(find.textContaining('Nenhum modelo baixado'), findsOneWidget);
  });

  testWidgets('cartões de modelo mostram o botão de download', (tester) async {
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Modelos'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('model-download-qwen3.5-0.8b')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('model-card-qwen3.5-0.8b')),
        matching: find.text('Baixar'),
      ),
      findsOneWidget,
    );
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

class _MemoryModelSettingsStore implements ModelSettingsStore {
  _MemoryModelSettingsStore({this.savedModelId});

  String? savedModelId;

  @override
  Future<String?> loadSelectedModelId() async => savedModelId;

  @override
  Future<void> saveSelectedModelId(String? modelId) async {
    savedModelId = modelId;
  }
}
