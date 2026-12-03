import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_flutter/main.dart';
import 'package:orbit_flutter/models/conversation.dart';
import 'package:orbit_flutter/services/conversation_store.dart';
import 'package:orbit_flutter/services/model_settings_store.dart';

void main() {
  testWidgets('exibe o catálogo de modelos GGUF Q4_K_M em três níveis', (tester) async {
    await tester.pumpWidget(
      OrbitApp(store: _MemoryConversationStore()),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Modelo: Llama 3.2 3B Instruct'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Abrir navegação'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Modelos'));
    await tester.pumpAndSettle();

    expect(find.text('Modelos de IA'), findsOneWidget);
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
      'Recomendado',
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

  testWidgets('selecionar um modelo salva a escolha e atualiza a tela inicial', (tester) async {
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
    expect(find.textContaining('Modelo selecionado: Qwen3.5 0.8B'), findsOneWidget);

    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Modelo: Qwen3.5 0.8B'), findsOneWidget);
  });

  testWidgets('restaura o modelo salvo e menciona o modelo na resposta demonstrativa', (tester) async {
    final settingsStore = _MemoryModelSettingsStore(savedModelId: 'gemma-4-e2b');
    await tester.pumpWidget(
      OrbitApp(store: _MemoryConversationStore(), modelStore: settingsStore),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Modelo: Gemma 4 E2B'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('composer-input')),
      'Explique o Dimensity 7300-Ultra',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('send-button')));
    for (var index = 0; index < 90; index++) {
      await tester.pump(const Duration(milliseconds: 25));
    }
    await tester.pumpAndSettle();

    expect(
      find.textContaining(
        'o modelo Gemma 4 E2B (GGUF · Q4_K_M) ainda não está no aparelho',
      ),
      findsOneWidget,
    );
  });

  testWidgets('avisa no chat que o modelo precisa ser baixado', (tester) async {
    await tester.pumpWidget(OrbitApp(store: _MemoryConversationStore()));
    await tester.pumpAndSettle();

    expect(
      find.textContaining(
        'Modo demonstração: baixe Llama 3.2 3B Instruct',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('demo-banner-download')));
    await tester.pumpAndSettle();

    expect(find.text('Modelos de IA'), findsOneWidget);
    expect(
      find.textContaining('Nenhum modelo baixado'),
      findsOneWidget,
    );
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
