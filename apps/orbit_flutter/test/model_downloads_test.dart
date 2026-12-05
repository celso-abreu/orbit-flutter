import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_flutter/models/llm_model.dart';
import 'package:orbit_flutter/services/model_downloads.dart';

const _model = LlmModel(
  id: 'teste-1b',
  name: 'Teste 1B',
  developer: 'Órbita',
  tier: ModelTier.fast,
  parameters: '1B',
  sizeLabel: '64 KB',
  description: 'Arquivo usado pelos testes de download.',
  repository: 'local/teste',
  file: 'teste.gguf',
);

List<int> _expectedBody() => <int>[
  0x47,
  0x47,
  0x55,
  0x46, // mágia 'GGUF' que todo arquivo real começa
  ...List<int>.generate(64 * 1024 - 4, (index) => index % 251),
];

void main() {
  late Directory tempDir;
  late HttpServer server;
  late String baseUrl;
  late List<String> rangeHeaders;
  late int statusCode;
  late bool slowChunks;
  late bool serveInvalidGguf;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('model_downloads');
    rangeHeaders = <String>[];
    statusCode = HttpStatus.ok;
    slowChunks = false;
    serveInvalidGguf = false;
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    baseUrl = 'http://127.0.0.1:${server.port}';
    server.listen((request) async {
      rangeHeaders.add(request.headers.value(HttpHeaders.rangeHeader) ?? '');
      if (statusCode != HttpStatus.ok) {
        request.response.statusCode = statusCode;
        await request.response.close();
        return;
      }
      final body = serveInvalidGguf
          ? List<int>.filled(64 * 1024, 7)
          : _expectedBody();
      final range = request.headers.value(HttpHeaders.rangeHeader);
      if (range != null && range.startsWith('bytes=')) {
        final start =
            int.tryParse(range.substring('bytes='.length).split('-').first) ??
            0;
        if (start >= body.length) {
          request.response.statusCode = HttpStatus.requestedRangeNotSatisfiable;
          await request.response.close();
          return;
        }
        request.response.statusCode = HttpStatus.partialContent;
        request.response.headers.set(
          HttpHeaders.contentRangeHeader,
          'bytes $start-${body.length - 1}/${body.length}',
        );
        request.response.add(body.sublist(start));
      } else {
        request.response.headers.set(
          HttpHeaders.contentLengthHeader,
          body.length,
        );
        if (slowChunks) {
          for (var offset = 0; offset < body.length; offset += 4096) {
            final end = offset + 4096 < body.length
                ? offset + 4096
                : body.length;
            request.response.add(body.sublist(offset, end));
            await request.response.flush();
            await Future<void>.delayed(const Duration(milliseconds: 30));
          }
        } else {
          request.response.add(body);
        }
      }
      await request.response.close();
    });
  });

  tearDown(() async {
    server.close(force: true);
    await tempDir.delete(recursive: true);
  });

  ModelDownloadManager manager() => ModelDownloadManager(
    modelsDirectory: () async => tempDir,
    downloadUrlFor: (_) => '$baseUrl/teste.gguf',
  );

  test('baixa o arquivo completo e troca o .part pelo arquivo final', () async {
    final state = await manager().start(_model);

    expect(state.status, ModelDownloadStatus.completed);
    final file = File('${tempDir.path}/teste.gguf');
    expect(file.existsSync(), isTrue);
    expect(file.readAsBytesSync(), _expectedBody());
    expect(File('${file.path}.part').existsSync(), isFalse);
  });

  test('download sem mágia GGUF vira erro e descarta o arquivo', () async {
    serveInvalidGguf = true;

    final state = await manager().start(_model);

    expect(state.status, ModelDownloadStatus.error);
    expect(state.errorMessage, contains('GGUF'));
    expect(File('${tempDir.path}/teste.gguf').existsSync(), isFalse);
    expect(File('${tempDir.path}/teste.gguf.part').existsSync(), isFalse);
  });

  test(
    'transferência cortada vira erro mantendo o parcial para retomada',
    () async {
      // Servidor cru que anuncia mais bytes do que envia e fecha a conexão
      // (queda de rede no meio da transferência): nenhum GGUF truncado pode
      // virar 'concluído', senão o llama.cpp depois diria 'tensor corrompido'
      // e o app apagaria o arquivo à toa.
      final raw = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(raw.close);
      raw.listen((socket) async {
        // Consome o cabeçalho da requisição pausando a assinatura (cancelar
        // fecharia o socket e o cliente receberia RST em vez de EOF).
        final headersDone = Completer<void>();
        final buffer = <int>[];
        final subscription = socket.listen((chunk) {
          if (headersDone.isCompleted) return;
          buffer.addAll(chunk);
          for (var i = 0; i + 3 < buffer.length; i++) {
            if (buffer[i] == 13 &&
                buffer[i + 1] == 10 &&
                buffer[i + 2] == 13 &&
                buffer[i + 3] == 10) {
              headersDone.complete();
              return;
            }
          }
        });
        await headersDone.future.timeout(
          const Duration(seconds: 2),
          onTimeout: () {},
        );
        subscription.pause();
        final declared = _expectedBody().length + 1024;
        final headers =
            'HTTP/1.1 200 OK\r\n'
            'Content-Type: application/octet-stream\r\n'
            'Content-Length: $declared\r\n'
            '\r\n';
        socket.add(headers.codeUnits);
        socket.add(_expectedBody());
        await socket.flush();
        await Future<void>.delayed(const Duration(milliseconds: 80));
        await socket.close();
      });

      final cutManager = ModelDownloadManager(
        modelsDirectory: () async => tempDir,
        downloadUrlFor: (_) => 'http://127.0.0.1:${raw.port}/teste.gguf',
      );
      final state = await cutManager.start(_model);

      expect(state.status, ModelDownloadStatus.error);
      expect(state.errorMessage, isNotNull);
      expect(File('${tempDir.path}/teste.gguf').existsSync(), isFalse);
      final partial = File('${tempDir.path}/teste.gguf.part');
      expect(partial.existsSync(), isTrue);
      expect(partial.lengthSync(), greaterThan(0));

      // Rede voltou (servidor honesto do setUp): retomar do parcial completa.
      final retried = await manager().start(_model);

      expect(retried.status, ModelDownloadStatus.completed);
      expect(
        File('${tempDir.path}/teste.gguf').readAsBytesSync(),
        _expectedBody(),
      );
      expect(File('${tempDir.path}/teste.gguf.part').existsSync(), isFalse);
    },
  );

  test('retoma um download parcial usando o cabeçalho Range', () async {
    final partial = File('${tempDir.path}/teste.gguf.part');
    await partial.writeAsBytes(_expectedBody().sublist(0, 10 * 1024));

    final state = await manager().start(_model);

    expect(state.status, ModelDownloadStatus.completed);
    expect(
      rangeHeaders.any((header) => header == 'bytes=${10 * 1024}-'),
      isTrue,
    );
    expect(
      File('${tempDir.path}/teste.gguf').readAsBytesSync(),
      _expectedBody(),
    );
  });

  test('parcial maior que o arquivo do servidor recomeça do zero', () async {
    final partial = File('${tempDir.path}/teste.gguf.part');
    await partial.writeAsBytes(List<int>.filled(128 * 1024, 7));

    final state = await manager().start(_model);

    expect(state.status, ModelDownloadStatus.completed);
    expect(
      File('${tempDir.path}/teste.gguf').readAsBytesSync(),
      _expectedBody(),
    );
  });

  test('cancelar mantém o arquivo parcial para retomada', () async {
    slowChunks = true;
    final downloads = manager();
    final future = downloads.start(_model);

    final listenable = downloads.listenable(_model.id);
    for (
      var tentativa = 0;
      tentativa < 150 &&
          listenable.value.status != ModelDownloadStatus.downloading;
      tentativa++
    ) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(listenable.value.status, ModelDownloadStatus.downloading);
    await Future<void>.delayed(const Duration(milliseconds: 120));

    await downloads.cancel(_model.id);
    final state = await future;

    expect(state.status, ModelDownloadStatus.idle);
    final partial = File('${tempDir.path}/teste.gguf.part');
    expect(partial.existsSync(), isTrue);
    expect(partial.lengthSync(), greaterThan(0));
    expect(partial.lengthSync(), lessThan(64 * 1024));
    expect(File('${tempDir.path}/teste.gguf').existsSync(), isFalse);
  });

  test('erro do servidor vira estado de erro com mensagem', () async {
    statusCode = HttpStatus.internalServerError;

    final state = await manager().start(_model);

    expect(state.status, ModelDownloadStatus.error);
    expect(state.errorMessage, contains('500'));
    expect(File('${tempDir.path}/teste.gguf').existsSync(), isFalse);
  });

  test('remove apaga o arquivo concluído e volta para idle', () async {
    final downloads = manager();
    await downloads.start(_model);

    await downloads.remove(_model);

    expect(File('${tempDir.path}/teste.gguf').existsSync(), isFalse);
    expect(
      downloads.listenable(_model.id).value.status,
      ModelDownloadStatus.idle,
    );
  });

  test('formata tamanhos com vírgula decimal', () {
    expect(formatDownloadSize(1024 * 1024 * 1024), '1,0 GB');
    expect(formatDownloadSize(731 * 1024 * 1024), '731 MB');
    expect(formatDownloadSize(512 * 1024), '512 KB');
  });
}
