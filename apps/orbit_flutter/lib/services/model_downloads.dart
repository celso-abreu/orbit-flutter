import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../models/llm_model.dart';
import 'gguf_file.dart';

/// Estado do download de um modelo GGUF em um instante.
enum ModelDownloadStatus { idle, downloading, completed, error }

/// Snapshot imutável do andamento de um download de modelo.
@immutable
class ModelDownloadState {
  const ModelDownloadState({
    required this.status,
    this.receivedBytes = 0,
    this.totalBytes = -1,
    this.bytesPerSecond = 0,
    this.errorMessage,
  });

  final ModelDownloadStatus status;

  /// Bytes já gravados no arquivo parcial (inclui o retomar de antes).
  final int receivedBytes;

  /// Tamanho total esperado em bytes, ou -1 quando o servidor não informou.
  final int totalBytes;

  /// Velocidade média recent em bytes por segundo, durante o download.
  final double bytesPerSecond;

  final String? errorMessage;

  /// Progresso entre 0 e 1, ou null quando o tamanho total é desconhecido.
  double? get progress =>
      totalBytes > 0 ? (receivedBytes / totalBytes).clamp(0.0, 1.0) : null;
}

/// Resumo agregado dos downloads concluídos, para o cartão de armazenamento.
@immutable
class DownloadOverview {
  const DownloadOverview({
    this.downloadedCount = 0,
    this.downloadedBytes = 0,
    this.activeModelId,
    this.activeReceivedBytes = 0,
    this.activeTotalBytes = -1,
    this.activeBytesPerSecond = 0,
  });

  final int downloadedCount;
  final int downloadedBytes;

  /// Identificador do modelo em download neste momento, ou `null` quando não
  /// há download ativo (alimenta o chip global de progresso).
  final String? activeModelId;
  final int activeReceivedBytes;
  final int activeTotalBytes;
  final double activeBytesPerSecond;
}

/// Gerencia o download dos modelos GGUF do catálogo direto do Hugging Face,
/// gravando em `<documentos do app>/models/<arquivo>.gguf`.
///
/// Downloads usam `dart:io` (sem dependência HTTP extra), gravam em um
/// arquivo `.part` e retomam de onde pararam com o cabeçalho `Range` quando
/// a conexão cai ou o usuário cancela.
class ModelDownloadManager {
  ModelDownloadManager({
    Future<Directory> Function()? modelsDirectory,
    String Function(LlmModel)? downloadUrlFor,
  })  : _modelsDirectory = modelsDirectory,
        _downloadUrlFor = downloadUrlFor;

  /// Instância compartilhada pela interface.
  static final ModelDownloadManager instance = ModelDownloadManager();

  final Future<Directory> Function()? _modelsDirectory;

  /// Injectable only for testing; in production, [LlmModel.downloadUrl] is used.
  final String Function(LlmModel)? _downloadUrlFor;
  final _notifiers = <String, ValueNotifier<ModelDownloadState>>{};
  final _clients = <String, HttpClient>{};
  final _cancelRequested = <String>{};
  final _overview = ValueNotifier(const DownloadOverview());
  bool _prefetched = false;

  /// Caminho devolvido por [downloadedFilePath] em testes de widget, onde o
  /// canal do `path_provider` não responde. Nulo em produção.
  @visibleForTesting
  String? debugModelFilePath;

  /// Marca o estado de um modelo sem tocar no disco (testes de widget).
  @visibleForTesting
  void debugSetStatus(String modelId, ModelDownloadStatus status) {
    _prefetched = true;
    final completed = status == ModelDownloadStatus.completed;
    _setState(
      modelId,
      ModelDownloadState(
        status: status,
        receivedBytes: completed ? 1024 : 0,
        totalBytes: completed ? 1024 : -1,
      ),
    );
  }

  /// Devolve todos os estados para idle (testes de widget).
  @visibleForTesting
  void debugReset() {
    for (final notifier in _notifiers.values) {
      notifier.value = const ModelDownloadState(
        status: ModelDownloadStatus.idle,
      );
    }
    _overview.value = const DownloadOverview();
    _prefetched = false;
  }

  /// Estado observável de um modelo; criado sob demanda como idle.
  ValueNotifier<ModelDownloadState> listenable(String modelId) =>
      _notifiers.putIfAbsent(
        modelId,
        () => ValueNotifier(
          const ModelDownloadState(status: ModelDownloadStatus.idle),
        ),
      );

  /// Total de modelos concluídos e bytes ocupados no aparelho.
  ValueListenable<DownloadOverview> get overview => _overview;

  /// Marca como concluídos os modelos cujo arquivo já existe no aparelho.
  Future<void> prefetch() async {
    if (_prefetched) return;
    _prefetched = true;
    try {
      final directory = await _resolveDirectory();
      for (final model in kOrbitModelCatalog) {
        final file = File('${directory.path}/${model.file}');
        if (!file.existsSync()) continue;
        final length = file.lengthSync();
        if (length <= 0) continue;
        _setState(
          model.id,
          ModelDownloadState(
            status: ModelDownloadStatus.completed,
            receivedBytes: length,
            totalBytes: length,
          ),
        );
      }
    } catch (_) {
      // Sem acesso ao armazenamento os cartões seguem em idle.
    }
  }

  /// Caminho do arquivo GGUF já baixado, ou `null` se ainda não há download
  /// concluído (ou o armazenamento não está acessível).
  ///
  /// Chame somente com o estado do cartão já em `completed`: em testes de
  /// widget o canal do `path_provider` não responde e a chamada não
  /// completa.
  Future<String?> downloadedFilePath(LlmModel model) async {
    final debugPath = debugModelFilePath;
    if (debugPath != null) return debugPath;
    try {
      final directory = await _resolveDirectory();
      final file = File('${directory.path}/${model.file}');
      if (file.existsSync() && file.lengthSync() > 0) return file.path;
    } catch (_) {
      // Sem acesso ao armazenamento o modelo é tratado como não baixado.
    }
    return null;
  }

  /// Inicia (ou retoma) o download do modelo. A future completa quando o
  /// download termina, falha ou é cancelado.
  Future<ModelDownloadState> start(LlmModel model) async {
    final modelId = model.id;
    final current = listenable(modelId).value;
    if (current.status == ModelDownloadStatus.downloading) return current;

    final Directory directory;
    try {
      directory = await _resolveDirectory();
    } catch (_) {
      return _setState(
        modelId,
        const ModelDownloadState(
          status: ModelDownloadStatus.error,
          errorMessage:
              'Não foi possível acessar o armazenamento do app.',
        ),
      );
    }

    final finalFile = File('${directory.path}/${model.file}');
    if (finalFile.existsSync() && finalFile.lengthSync() > 0) {
      final length = finalFile.lengthSync();
      return _setState(
        modelId,
        ModelDownloadState(
          status: ModelDownloadStatus.completed,
          receivedBytes: length,
          totalBytes: length,
        ),
      );
    }

    return _runDownload(model, finalFile, File('${finalFile.path}.part'));
  }

  /// Cancela o download em andamento mantendo o arquivo parcial para a
  /// próxima retomada.
  Future<void> cancel(String modelId) async {
    _cancelRequested.add(modelId);
    _clients[modelId]?.close(force: true);
  }

  /// Remove o arquivo baixado (ou parcial) do aparelho.
  Future<void> remove(LlmModel model) async {
    final modelId = model.id;
    await cancel(modelId);
    try {
      final directory = await _resolveDirectory();
      final base = File('${directory.path}/${model.file}');
      if (base.existsSync()) await base.delete();
      final partial = File('${base.path}.part');
      if (partial.existsSync()) await partial.delete();
    } catch (_) {
      // Ignora falhas de exclusão; o estado volta a idle do mesmo jeito.
    }
    _setState(
      modelId,
      const ModelDownloadState(status: ModelDownloadStatus.idle),
    );
  }

  Future<Directory> _resolveDirectory() async {
    final factory = _modelsDirectory ?? _defaultModelsDirectory;
    final directory = await factory();
    if (!directory.existsSync()) {
      directory.createSync(recursive: true);
    }
    return directory;
  }

  static Future<Directory> _defaultModelsDirectory() async => Directory(
        '${(await getApplicationDocumentsDirectory()).path}/models',
      );

  Future<ModelDownloadState> _runDownload(
    LlmModel model,
    File finalFile,
    File partialFile,
  ) async {
    final modelId = model.id;
    final client = HttpClient();
    _clients[modelId] = client;
    var resumedBytes =
        partialFile.existsSync() ? partialFile.lengthSync() : 0;
    IOSink? sink;
    try {
      while (true) {
        final request =
            await client.getUrl(Uri.parse(_downloadUrlFor?.call(model) ??
                model.downloadUrl));
        if (resumedBytes > 0) {
          request.headers.set(HttpHeaders.rangeHeader, 'bytes=$resumedBytes-');
        }
        final response = await request.close();
        if (response.statusCode ==
                HttpStatus.requestedRangeNotSatisfiable &&
            resumedBytes > 0) {
          // O parcial não bate com o servidor: recomeça do zero.
          resumedBytes = 0;
          if (partialFile.existsSync()) await partialFile.delete();
          continue;
        }
        if (response.statusCode != HttpStatus.ok &&
            response.statusCode != HttpStatus.partialContent) {
          throw _DownloadHttpException(response.statusCode);
        }
        final contentLength = response.contentLength;
        final resumed = response.statusCode == HttpStatus.partialContent &&
            resumedBytes > 0;
        if (!resumed) resumedBytes = 0;
        final total = contentLength > 0
            ? (resumed ? resumedBytes + contentLength : contentLength)
            : -1;
        final IOSink fileSink = partialFile.openWrite(
          mode: resumed ? FileMode.append : FileMode.write,
        );
        sink = fileSink;
        _setState(
          modelId,
          ModelDownloadState(
            status: ModelDownloadStatus.downloading,
            receivedBytes: resumedBytes,
            totalBytes: total,
          ),
        );

        var received = resumedBytes;
        var sinceFlush = 0;
        var lastSample = DateTime.now();
        var lastReceived = received;
        var speed = 0.0;
        var lastNotify = lastSample;
        await for (final chunk in response) {
          fileSink.add(chunk);
          received += chunk.length;
          sinceFlush += chunk.length;
          if (sinceFlush >= 2 * 1024 * 1024) {
            await fileSink.flush();
            sinceFlush = 0;
          }
          final now = DateTime.now();
          final elapsedMs = now.difference(lastSample).inMilliseconds;
          if (elapsedMs >= 500) {
            speed = (received - lastReceived) * 1000 / elapsedMs;
            lastSample = now;
            lastReceived = received;
          }
          if (now.difference(lastNotify) >=
              const Duration(milliseconds: 150)) {
            lastNotify = now;
            _setState(
              modelId,
              ModelDownloadState(
                status: ModelDownloadStatus.downloading,
                receivedBytes: received,
                totalBytes: total,
                bytesPerSecond: speed,
              ),
            );
          }
        }
        await fileSink.flush();
        await fileSink.close();
        sink = null;

        // O servidor informou o tamanho total e veio menos? A conexão foi
        // cortada no meio: o parcial fica no disco para a próxima retomada
        // (via cabeçalho Range) e nenhum GGUF truncado vira 'concluído'.
        if (total > 0 && received != total) {
          return _setState(
            modelId,
            ModelDownloadState(
              status: ModelDownloadStatus.error,
              receivedBytes: received,
              totalBytes: total,
              errorMessage: 'A transferência foi cortada antes do fim. '
                  'Toque em Baixar para retomar de onde parou.',
            ),
          );
        }

        // Todo GGUF começa com os bytes mágicos 'GGUF'; qualquer outra
        // coisa (página de erro, transferência cortada) vira estado de erro
        // com o arquivo descartado, em vez de um 'concluído' falso.
        if (!await hasGgufMagicFile(partialFile)) {
          await partialFile.delete();
          return _setState(
            modelId,
            const ModelDownloadState(
              status: ModelDownloadStatus.error,
              errorMessage: 'O download terminou corrompido: o arquivo não '
                  'é um GGUF válido. Toque em Baixar para tentar de novo.',
            ),
          );
        }
        if (finalFile.existsSync()) await finalFile.delete();
        await partialFile.rename(finalFile.path);
        return _setState(
          modelId,
          ModelDownloadState(
            status: ModelDownloadStatus.completed,
            receivedBytes: received,
            totalBytes: received,
          ),
        );
      }
    } catch (error) {
      if (sink != null) {
        try {
          await sink.close();
        } catch (_) {
          // O arquivo parcial já existe; seguir com o estado final.
        }
      }
      final partialSize =
          partialFile.existsSync() ? partialFile.lengthSync() : 0;
      if (_cancelRequested.remove(modelId)) {
        return _setState(
          modelId,
          ModelDownloadState(
            status: ModelDownloadStatus.idle,
            receivedBytes: partialSize,
          ),
        );
      }
      return _setState(
        modelId,
        ModelDownloadState(
          status: ModelDownloadStatus.error,
          receivedBytes: partialSize,
          errorMessage: _describeDownloadError(error),
        ),
      );
    } finally {
      _clients.remove(modelId);
      _cancelRequested.remove(modelId);
      client.close();
    }
  }

  ModelDownloadState _setState(String modelId, ModelDownloadState state) {
    listenable(modelId).value = state;
    var count = 0;
    var bytes = 0;
    String? activeModelId;
    var activeReceived = 0;
    var activeTotal = -1;
    var activeSpeed = 0.0;
    for (final model in kOrbitModelCatalog) {
      final current = _notifiers[model.id]?.value;
      if (current?.status == ModelDownloadStatus.completed) {
        count++;
        bytes += current!.totalBytes > 0
            ? current.totalBytes
            : current.receivedBytes;
      } else if (current?.status == ModelDownloadStatus.downloading) {
        activeModelId = model.id;
        activeReceived = current!.receivedBytes;
        activeTotal = current.totalBytes;
        activeSpeed = current.bytesPerSecond;
      }
    }
    _overview.value = DownloadOverview(
      downloadedCount: count,
      downloadedBytes: bytes,
      activeModelId: activeModelId,
      activeReceivedBytes: activeReceived,
      activeTotalBytes: activeTotal,
      activeBytesPerSecond: activeSpeed,
    );
    return state;
  }
}

class _DownloadHttpException implements Exception {
  const _DownloadHttpException(this.statusCode);

  final int statusCode;

  @override
  String toString() => 'HTTP $statusCode';
}

String _describeDownloadError(Object error) {
  if (error is _DownloadHttpException) {
    return 'O servidor de download respondeu ${error.statusCode}.';
  }
  if (error is SocketException) {
    return 'Sem conexão estável. Toque em Baixar para retomar quando a rede voltar.';
  }
  if (error is HttpException) {
    // O servidor fechou a conexão no meio da transferência: o parcial fica
    // no disco e o próximo toque retoma do ponto onde parou.
    return 'A conexão caiu no meio da transferência. '
        'Toque em Baixar para retomar de onde parou.';
  }
  return 'Não foi possível baixar o modelo. Toque em Tentar novamente.';
}

/// Formata bytes como '1,0 GB', '731 MB' ou '512 KB', com vírgula decimal
/// como no restante da interface.
String formatDownloadSize(int bytes) {
  if (bytes <= 0) return '0 B';
  const units = ['B', 'KB', 'MB', 'GB'];
  var value = bytes.toDouble();
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  final decimals = (unit == 0 || value >= 100) ? 0 : 1;
  final text = value.toStringAsFixed(decimals).replaceAll('.', ',');
  return '$text ${units[unit]}';
}