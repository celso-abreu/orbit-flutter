import 'package:flutter/foundation.dart';
import 'package:llm_llamacpp/llm_llamacpp.dart';

import '../models/conversation.dart';
import '../models/llm_model.dart';
import 'gguf_file.dart';
import 'llama_backend.dart';

/// Papel de uma mensagem no histórico enviado ao modelo.
enum InferenceRole { system, user, assistant }

/// Uma mensagem de conversa para o motor de inferência.
class InferenceMessage {
  const InferenceMessage({required this.role, required this.content});

  final InferenceRole role;
  final String content;
}

/// Prompt de sistema usado em todas as conversas com o modelo local.
const kOrbitSystemPrompt =
    'Você é o Orbit, assistente de IA que roda 100% '
    'no aparelho do usuário, sem internet. Responda sempre em português do '
    'Brasil, de forma clara, direta e honesta. Se não souber algo, diga que '
    'não sabe em vez de inventar.';

/// Quantas trocas de conversa anterior vão para o modelo (além da atual).
const kInferenceHistoryTurns = 8;

/// Erro de carregamento ou geração do motor local, com mensagem amigável.
class InferenceException implements Exception {
  const InferenceException(this.message, {this.corruptFile = false});

  final String message;

  /// `true` quando o GGUF no aparelho está corrompido: a UI apaga o arquivo
  /// e oferece um novo download, sem ação manual.
  final bool corruptFile;

  @override
  String toString() => message;
}

/// Monta o histórico enviado ao modelo: prompt de sistema, trocas recentes
/// da conversa (sem respostas vazias) e a pergunta atual.
List<InferenceMessage> buildInferenceHistory({
  required List<ChatTurn> turns,
  required String prompt,
  int maxTurns = kInferenceHistoryTurns,
}) {
  final messages = <InferenceMessage>[
    const InferenceMessage(
      role: InferenceRole.system,
      content: kOrbitSystemPrompt,
    ),
  ];
  final start = turns.length > maxTurns ? turns.length - maxTurns : 0;
  for (final turn in turns.sublist(start)) {
    if (turn.prompt.trim().isNotEmpty) {
      messages.add(
        InferenceMessage(role: InferenceRole.user, content: turn.prompt),
      );
    }
    if (turn.response.trim().isNotEmpty) {
      messages.add(
        InferenceMessage(role: InferenceRole.assistant, content: turn.response),
      );
    }
  }
  if (prompt.trim().isNotEmpty) {
    messages.add(InferenceMessage(role: InferenceRole.user, content: prompt));
  }
  return messages;
}

/// Contrato do motor de inferência local usado pelo chat.
///
/// A implementação de produção carrega o GGUF com llama.cpp; os testes
/// injetam um dublê por [LocalInferenceService.newWithEngine].
abstract interface class LocalInferenceEngine {
  /// Id do modelo atualmente carregado, ou `null` quando ocioso.
  String? get loadedModelId;

  /// Carrega o arquivo GGUF do modelo no aparelho.
  Future<void> load(LlmModel model, String modelPath);

  /// Gera a resposta em streaming; cada evento traz um pedaço de texto.
  Stream<String> complete({required List<InferenceMessage> messages});

  /// Libera a memória do modelo carregado.
  Future<void> unload();
}

/// Mantém exatamente um modelo carregado por vez e troca sob demanda.
class LocalInferenceService {
  LocalInferenceService({LocalInferenceEngine Function()? engineFactory})
    : _engineFactory = engineFactory;

  /// Instância compartilhada pela interface.
  static final LocalInferenceService instance = LocalInferenceService();

  /// Dublê de motor usado por [instance] apenas em testes de widget; em
  /// produção permanece nulo e o llama.cpp é usado.
  @visibleForTesting
  static LocalInferenceEngine Function()? debugEngineFactory;

  final LocalInferenceEngine Function()? _engineFactory;
  LocalInferenceEngine? _engine;
  String? _loadedModelId;

  /// Id do modelo carregado agora, ou `null` quando nenhum está em memória.
  String? get loadedModelId => _loadedModelId;

  /// Garante que [model] esteja carregado a partir de [modelPath],
  /// descarregando o anterior quando for outro modelo.
  Future<void> ensureLoaded(LlmModel model, String modelPath) async {
    if (_loadedModelId == model.id && _engine != null) return;
    await release();
    final engine =
        _engineFactory?.call() ??
        debugEngineFactory?.call() ??
        LlamaCppEngine();
    try {
      await engine.load(model, modelPath);
    } catch (_) {
      await engine.unload();
      rethrow;
    }
    _engine = engine;
    _loadedModelId = model.id;
  }

  /// Responde com o modelo carregado; lança [InferenceException] se ocioso.
  Stream<String> respond(List<InferenceMessage> messages) {
    final engine = _engine;
    if (engine == null) {
      throw const InferenceException('Nenhum modelo carregado no aparelho.');
    }
    return engine.complete(messages: messages);
  }

  /// Descarrega o modelo atual e libera a memória.
  Future<void> release() async {
    final engine = _engine;
    _engine = null;
    _loadedModelId = null;
    if (engine != null) await engine.unload();
  }
}

/// Motor de produção: llama.cpp via `llm_llamacpp` (inferência em isolate).
class LlamaCppEngine implements LocalInferenceEngine {
  LlamaCppRepository? _repo;
  LlamaCppChatRepository? _chat;
  String? _modelId;
  String _modelPath = '';

  @override
  String? get loadedModelId => _modelId;

  @override
  Future<void> load(LlmModel model, String modelPath) async {
    await unload();
    try {
      // Só marcamos o arquivo como corrompido quando a nossa própria
      // inspeção falha: a mágia 'GGUF' no início do arquivo é a prova
      // concreta de que o download chegou inteiro. Sem isso, qualquer
      // texto de erro do llama.cpp (que cita o caminho '*.gguf') era
      // confundido com arquivo danificado e o app apagava um GGUF válido.
      try {
        if (await ggufFileLooksInvalid(modelPath)) {
          throw const InferenceException(
            'o arquivo do modelo veio corrompido e foi removido. '
            'Baixe de novo na tela Modelos.',
            corruptFile: true,
          );
        }
      } on InferenceException {
        rethrow;
      } catch (_) {
        // Sem leitura do arquivo (permissão etc.): deixa o llama.cpp julgar.
      }
      // Sem backend registrado nenhum modelo carrega ('no backends are
      // loaded'): inspeciona e, se preciso, registra os backends à mão
      // antes de entregar o arquivo ao llama.cpp.
      final backend = await ensureExecutionBackends();
      if (!backend.ok) {
        throw InferenceException(
          'o motor de inferência não conseguiu registrar um backend de '
          'execução neste aparelho. Detalhes: ${backend.diagnostic}',
        );
      }
      final repo = LlamaCppRepository();
      final loaded = await repo.loadModel(modelPath);
      final chat = LlamaCppChatRepository.withModel(
        loaded,
        repo.bindings,
        contextSize: 2048,
        batchSize: 512,
      );
      _repo = repo;
      _chat = chat;
      _modelId = model.id;
      _modelPath = loaded.path;
    } catch (error) {
      await _disposeQuietly();
      if (error is InferenceException) rethrow;
      final (message, corruptFile) = describeLoadError(
        error,
        modelPath: modelPath,
      );
      throw InferenceException(message, corruptFile: corruptFile);
    }
  }

  @override
  Stream<String> complete({required List<InferenceMessage> messages}) {
    final chat = _chat;
    if (chat == null) {
      throw const InferenceException('O modelo ainda não foi carregado.');
    }
    return chat
        .streamChat(
          _modelId ?? 'orbit',
          messages: [
            for (final message in messages)
              LLMMessage(
                role: switch (message.role) {
                  InferenceRole.system => LLMRole.system,
                  InferenceRole.user => LLMRole.user,
                  InferenceRole.assistant => LLMRole.assistant,
                },
                content: message.content,
              ),
          ],
        )
        .map((chunk) => chunk.message?.content ?? '')
        .where((token) => token.isNotEmpty);
  }

  @override
  Future<void> unload() => _disposeQuietly();

  Future<void> _disposeQuietly() async {
    _chat?.dispose();
    _chat = null;
    final repo = _repo;
    _repo = null;
    _modelId = null;
    final path = _modelPath;
    _modelPath = '';
    if (repo != null) {
      if (path.isNotEmpty) repo.unloadModel(path);
      repo.dispose();
    }
  }
}

/// Classifica o erro de carregamento em mensagem amigável e informa se o
/// arquivo GGUF local está corrompido (caso a UI o apague para novo download).
///
/// O caminho do arquivo é removido do texto antes das comparações: todo
/// modelo termina em `.gguf`, e um `contains('gguf')` ingênuo transformava
/// qualquer falha do llama.cpp (que cita o caminho) em 'arquivo corrompido'
/// — apagando um GGUF válido e prendendo o usuário num loop de download.
///
/// Retorna `(mensagem, arquivoCorrompido)`.
(String, bool) describeLoadError(Object error, {String modelPath = ''}) {
  final raw = '$error';
  var text = raw.toLowerCase();
  if (modelPath.isNotEmpty) {
    text = text.replaceAll(modelPath.toLowerCase(), ' ');
    final fileName = modelPath.split('/').last.toLowerCase();
    if (fileName.isNotEmpty) text = text.replaceAll(fileName, ' ');
    // Sobras do caminho sem a barra completa (ex.: 'files/models/...').
    text = text.replaceAll('.gguf', ' ');
  }
  if (text.contains('architecture')) {
    return (
      'a versão do app ainda não suporta a arquitetura deste modelo. '
          'Escolha outro modelo na tela Modelos.',
      false,
    );
  }
  // 'ram' com fronteira de palavra: sem isso, 'hyperparameters' (comum em
  // erros do llama.cpp) dispara o ramo de memória por engano.
  if (text.contains('memory') ||
      text.contains('alloc') ||
      RegExp(r'\bram\b').hasMatch(text) ||
      text.contains('memória')) {
    return (
      'o aparelho ficou sem memória para carregar este modelo. '
          'Feche outros apps ou escolha um modelo menor.',
      false,
    );
  }
  // Só marcamos como corrompido com indícios explícitos de arquivo danificado
  // (mágia invalidada, dados de tensor ilegíveis, transferência cortada).
  // A prova principal é a inspeção própria feita antes de carregar. 'tensor'
  // sozinho não basta: 'missing tensor' é incompatibilidade de GGUF, não
  // corrupção — re-baixar o mesmo arquivo não mudaria nada.
  if (text.contains('magic') ||
      text.contains('corrupt') ||
      text.contains('truncat') ||
      text.contains('failed to read tensor') ||
      text.contains('tensor data')) {
    return (
      'o arquivo do modelo veio corrompido e foi removido. '
          'Baixe de novo na tela Modelos.',
      true,
    );
  }
  if (text.contains('key not found in model') ||
      text.contains('missing tensor')) {
    return (
      'este modelo é incompatível com o motor de inferência do app: faltam '
          'informações no arquivo GGUF. Escolha outro modelo na tela Modelos.',
      false,
    );
  }
  if (text.contains('no backends are loaded')) {
    return (
      'o motor de inferência não encontrou um backend de execução neste '
          'aparelho. Reabra o app ou escolha outro modelo na tela Modelos.',
      false,
    );
  }
  final detail = _loadFailureDetail(raw);
  return (
    'não foi possível carregar o modelo no aparelho. '
        'Tente novamente em instantes ou escolha outro modelo na tela Modelos.'
        '${detail.isNotEmpty ? ' (llama.cpp: $detail)' : ''}',
    false,
  );
}

/// A parte da mensagem do plugin que mostra ONDE falhou: as linhas capturadas
/// do llama.cpp (seção 'llama.cpp errors:'), descartando avisos e o prefixo
/// 'Failed to load model from: <caminho>'. Sem o corte, o motivo real — que
/// vem depois da linha genérica 'failed to load model' — sumia do balcão.
String _loadFailureDetail(String raw) {
  var detail = raw;
  final lower = raw.toLowerCase();
  const errorsMarker = 'llama.cpp errors:';
  final errorsAt = lower.indexOf(errorsMarker);
  if (errorsAt >= 0) {
    detail = raw.substring(errorsAt + errorsMarker.length);
  }
  const warningsMarker = 'llama.cpp warnings:';
  final warningsAt = detail.toLowerCase().indexOf(warningsMarker);
  if (warningsAt >= 0) {
    detail = detail.substring(0, warningsAt);
  }
  detail = detail.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (detail.length <= 500) return detail;
  return '${detail.substring(0, 180)} … ${detail.substring(detail.length - 300)}';
}
