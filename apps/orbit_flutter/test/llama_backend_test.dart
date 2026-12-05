import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_flutter/services/llama_backend.dart';

void main() {
  group('isBackendSo', () {
    test('aceita variantes de CPU e aceleradores, descarta o núcleo', () {
      expect(isBackendSo('libggml-cpu-android_armv9.2_2.so'), isTrue);
      expect(isBackendSo('libggml-cpu-android_armv8.0_1.so'), isTrue);
      expect(isBackendSo('libggml-vulkan.so'), isTrue);
      expect(isBackendSo('libggml-cuda.so'), isTrue);
      expect(isBackendSo('libggml.so'), isFalse);
      expect(isBackendSo('libggml-base.so'), isFalse);
      expect(isBackendSo('libllama.so'), isFalse);
      expect(isBackendSo('libapp.so'), isFalse);
      expect(isBackendSo('libggml-cpu-android_armv9.2_2.so.txt'), isFalse);
    });
  });

  group('libllamaPathFromMaps', () {
    test('encontra o caminho real do libllama.so no mapa do processo', () {
      const maps = '''
7a1b000000-7a1b001000 r--p 00000000 08:01 123  /apex/com.android.runtime/lib64/bionic/libc.so
7a1c000000-7a1c001000 r-xp 00000000 08:01 456  /data/app/~~abc/pkg-xyz/lib/arm64/libllama.so
7a1d000000-7a1d001000 r--p 00000000 08:01 789  /data/app/~~abc/pkg-xyz/lib/arm64/libggml.so
''';

      expect(
        libllamaPathFromMaps(maps),
        '/data/app/~~abc/pkg-xyz/lib/arm64/libllama.so',
      );
    });

    test('devolve null quando o mapa não menciona o libllama.so', () {
      expect(
        libllamaPathFromMaps(
          '7a1b000000 r-xp 0 00:00 0 /system/bin/app_process64',
        ),
        isNull,
      );
    });
  });

  group('candidateLibraryDirs', () {
    test('prioriza o diretório real do mapa e completa com os do APK', () {
      final dirs = candidateLibraryDirs(
        '/data/app/~~abc/pkg-xyz/base.apk',
        '/data/app/~~abc/pkg-xyz/lib/arm64/libllama.so',
      );

      expect(dirs.first, '/data/app/~~abc/pkg-xyz/lib/arm64');
      expect(dirs, contains('/data/app/~~abc/pkg-xyz/lib'));
      expect(dirs, contains('/data/app/~~abc/pkg-xyz'));
      // Sem duplicatas quando o mapa aponta para o mesmo lugar.
      expect(
        dirs.where((dir) => dir == '/data/app/~~abc/pkg-xyz/lib/arm64'),
        hasLength(1),
      );
    });

    test('sem mapa, usa os candidatos derivados do APK', () {
      final dirs = candidateLibraryDirs(
        '/data/app/~~abc/pkg-xyz/base.apk',
        null,
      );

      expect(dirs, [
        '/data/app/~~abc/pkg-xyz/lib/arm64',
        '/data/app/~~abc/pkg-xyz/lib',
        '/data/app/~~abc/pkg-xyz',
      ]);
    });
  });

  group('dirnameOf', () {
    test('corta a última fatia', () {
      expect(dirnameOf('/a/b/c.so'), '/a/b');
      expect(dirnameOf('base.apk'), '');
      expect(dirnameOf('/base.apk'), '');
    });
  });
}
