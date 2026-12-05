import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_flutter/models/conversation.dart';
import 'package:orbit_flutter/models/llm_model.dart';
import 'package:orbit_flutter/services/local_inference.dart';

void main() {
  group('buildInferenceHistory', () {
    test('coloca o prompt de sistema primeiro e a pergunta por último', () {
      final history = buildInferenceHistory(turns: const [], prompt: 'Olá');
      expect(history.first.role, InferenceRole.system);
      expect(history.first.content, kOrbitSystemPrompt);
      expect(history.last.role, InferenceRole.user);
      expect(history.last.content, 'Olá');
    });

    test('inclui trocas anteriores sem respostas vazias', () {
      final when = DateTime.utc(2026);
      final turns = [
        ChatTurn(id: '1', prompt: 'P1', response: 'R1', createdAt: when),
        ChatTurn(id: '2', prompt: 'P2', response: '', createdAt: when),
      ];
      final history = buildInferenceHistory(turns: turns, prompt: 'P3');
      expect(
        history.map((message) => '${message.role.name}:${message.content}'),
        [
          'system:$kOrbitSystemPrompt',
          'user:P1',
          'assistant:R1',
          'user:P2',
          'user:P3',
        ],
      );
    });

    test('limita o histórico às trocas mais recentes', () {
      final turns = [
        for (var index = 0; index < 20; index++)
          ChatTurn(
            id: '$index',
            prompt: 'P$index',
            response: 'R$index',
            createdAt: DateTime.utc(2026),
          ),
      ];
      final history = buildInferenceHistory(
        turns: turns,
        prompt: 'Atual',
        maxTurns: 8,
      );
      final users = history
          .where((message) => message.role == InferenceRole.user)
          .map((message) => message.content)
          .toList();
      expect(users.first, 'P12');
      expect(users.last, 'Atual');
      expect(users.length, 9);
    });
  });

  group('describeLoadError', () {
    // Regressão do LFM2.5 1.2B / Qwen3.5 0.8B: o caminho do modelo termina
    // em '.gguf' e vazava para qualquer mensagem do llama.cpp, que classifi-
    // cava a falha como 'arquivo corrompido' e apagava um GGUF válido.
    const path =
        '/data/user/0/ai.orbit/app/files/models/'
        'LFM2.5-1.2B-Instruct-Q4_K_M.gguf';

    test('caminho .gguf na mensagem não vira '
        'falso positivo de arquivo corrompido', () {
      final (message, corrupt) = describeLoadError(
        Exception(
          'ModelLoadException: error loading model hyperparameters: '
          'key not found in model: lfm2.rope.dimension_sections ($path)',
        ),
        modelPath: path,
      );

      expect(corrupt, isFalse);
      expect(message, contains('incompatível'));
      expect(message, isNot(contains('corrompido')));
    });

    test('arquitetura desconhecida aponta para outro modelo', () {
      final (message, corrupt) = describeLoadError(
        Exception('llama_model_load: unknown model architecture: qwen35'),
        modelPath: path,
      );

      expect(corrupt, isFalse);
      expect(message, contains('arquitetura'));
    });

    test('mágia inválida é o único caminho a sugerir novo download', () {
      final (message, corrupt) = describeLoadError(
        Exception('invalid magic: expected GGUF header'),
        modelPath: path,
      );

      expect(corrupt, isTrue);
      expect(message, contains('corrompido'));
    });

    test('tensor ilegível (download truncado) pede novo download', () {
      final (message, corrupt) = describeLoadError(
        Exception('gguf_file_create: failed to read tensor data'),
        modelPath: path,
      );

      expect(corrupt, isTrue);
      expect(message, contains('corrompido'));
    });

    test('falta de memória não apaga o arquivo', () {
      final (message, corrupt) = describeLoadError(
        Exception('failed to allocate tensor buffer: out of memory'),
        modelPath: path,
      );

      expect(corrupt, isFalse);
      expect(message, contains('memória'));
    });

    test('erro desconhecido mostra o detalhe do llama.cpp', () {
      final (message, corrupt) = describeLoadError(
        Exception('algo inesperado aconteceu'),
        modelPath: path,
      );

      expect(corrupt, isFalse);
      expect(message, contains('llama.cpp:'));
      expect(message, contains('algo inesperado aconteceu'));
    });

    test(
      'formato real do plugin: motivo vira mensagem honesta, sem apagar',
      () {
        // Formato real do llm_llamacpp: prefixo com caminho/tamanho, depois a
        // seção 'llama.cpp errors:' com as linhas capturadas do llama.cpp e
        // por fim 'llama.cpp warnings:'. 'missing tensor' é incompatibilidade
        // de GGUF: mensagem clara e o arquivo permanece no aparelho.
        final (message, corrupt) = describeLoadError(
          Exception(
            'ModelLoadException: Failed to load model from: $path\n'
            'File size: 532517120 bytes\n'
            '\n'
            'llama.cpp errors:\n'
            'llama_model_load_from_file_impl: failed to load model\n'
            'qwen35: missing tensor blk.0.attn_qkv.weight\n'
            '\n'
            'llama.cpp warnings:\n'
            'aviso que não deve dominar a mensagem',
          ),
          modelPath: path,
        );

        expect(corrupt, isFalse);
        expect(message, contains('incompatível com o motor de inferência'));
        expect(message, isNot(contains('corrompido')));
      },
    );

    test('motivo genérico aparece inteiro, sem cortar nem incluir avisos', () {
      final (message, corrupt) = describeLoadError(
        Exception(
          'ModelLoadException: Failed to load model from: $path\n'
          'File size: 532517120 bytes\n'
          '\n'
          'llama.cpp errors:\n'
          'llama_model_load_from_file_impl: failed to load model\n'
          'qwen35: unexpected state in ctx0 during load\n'
          '\n'
          'llama.cpp warnings:\n'
          'aviso que não deve dominar a mensagem',
        ),
        modelPath: path,
      );

      expect(corrupt, isFalse);
      expect(message, contains('unexpected state in ctx0 during load'));
      expect(message, contains('failed to load model'));
      expect(message, isNot(contains('aviso que não deve dominar')));
    });

    test('backend ausente no aparelho tem mensagem própria', () {
      final (message, corrupt) = describeLoadError(
        Exception(
          'llama.cpp errors:\n'
          'llama_model_load_from_file_impl: no backends are loaded. hint: '
          'use ggml_backend_load()',
        ),
        modelPath: path,
      );

      expect(corrupt, isFalse);
      expect(message, contains('backend de execução'));
    });
  });

  group('LocalInferenceService', () {
    test('carrega o modelo uma única vez e troca ao mudar', () async {
      final engines = <_FakeEngine>[];
      final service = LocalInferenceService(
        engineFactory: () {
          final engine = _FakeEngine(['ok']);
          engines.add(engine);
          return engine;
        },
      );
      final first = llmModelById('qwen3.5-0.8b')!;
      final second = llmModelById('llama-3.2-3b')!;

      await service.ensureLoaded(first, '/tmp/a.gguf');
      await service.ensureLoaded(first, '/tmp/a.gguf');
      expect(engines.length, 1);
      expect(engines.single.loadCalls, ['qwen3.5-0.8b:/tmp/a.gguf']);

      final stream = service.respond(const [
        InferenceMessage(role: InferenceRole.user, content: 'Oi'),
      ]);
      expect(await stream.toList(), ['ok']);

      await service.ensureLoaded(second, '/tmp/b.gguf');
      expect(engines.length, 2);
      expect(engines.first.unloadCalls, ['qwen3.5-0.8b']);
      expect(service.loadedModelId, 'llama-3.2-3b');
    });

    test('descarta o motor quando o carregamento falha', () async {
      final service = LocalInferenceService(
        engineFactory: () => _ThrowingEngine(),
      );
      final model = llmModelById('qwen3.5-0.8b')!;
      await expectLater(
        service.ensureLoaded(model, '/tmp/a.gguf'),
        throwsA(isA<InferenceException>()),
      );
      expect(service.loadedModelId, isNull);
      expect(
        () => service.respond(const []),
        throwsA(isA<InferenceException>()),
      );
    });

    test('release descarrega o modelo atual', () async {
      final engine = _FakeEngine(['x']);
      final service = LocalInferenceService(engineFactory: () => engine);
      await service.ensureLoaded(llmModelById('phi-4-mini')!, '/tmp/p.gguf');
      await service.release();
      expect(service.loadedModelId, isNull);
      expect(engine.unloadCalls, ['phi-4-mini']);
    });
  });
}

class _FakeEngine implements LocalInferenceEngine {
  _FakeEngine(this.tokens);

  final List<String> tokens;
  final List<String> loadCalls = [];
  final List<String> unloadCalls = [];
  String? loaded;

  @override
  String? get loadedModelId => loaded;

  @override
  Future<void> load(LlmModel model, String modelPath) async {
    loadCalls.add('${model.id}:$modelPath');
    loaded = model.id;
  }

  @override
  Stream<String> complete({required List<InferenceMessage> messages}) =>
      Stream.fromIterable(tokens);

  @override
  Future<void> unload() async {
    unloadCalls.add(loaded ?? 'none');
    loaded = null;
  }
}

class _ThrowingEngine implements LocalInferenceEngine {
  @override
  String? get loadedModelId => null;

  @override
  Future<void> load(LlmModel model, String modelPath) async {
    throw const InferenceException('falha simulada');
  }

  @override
  Stream<String> complete({required List<InferenceMessage> messages}) =>
      const Stream.empty();

  @override
  Future<void> unload() async {}
}
