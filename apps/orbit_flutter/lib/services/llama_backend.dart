import 'dart:ffi' as ffi;
import 'dart:io';

import 'package:ffi/ffi.dart';

/// Resultado da inspeção (e eventual reparo) dos backends do ggml.
class BackendHealResult {
  const BackendHealResult({
    required this.registeredCount,
    required this.diagnostic,
  });

  /// Quantos backends o ggml tinha registrado no fim da inspeção.
  final int registeredCount;

  /// Relatório curto do que foi tentado, para caber na mensagem de erro.
  final String diagnostic;

  bool get ok => registeredCount > 0;
}

/// `true` quando [name] é um `.so` de backend de execução (CPU por variante
/// de ABI ou acelerador) e não o núcleo `libggml.so`/`libggml-base.so`.
bool isBackendSo(String name) =>
    name.startsWith('libggml-') &&
    name.endsWith('.so') &&
    name != 'libggml.so' &&
    name != 'libggml-base.so';

/// Percorre `/proc/self/maps` e devolve o caminho real do `libllama.so`
/// carregado no processo (ou `null` quando não há mapa legível).
String? libllamaPathFromMaps(String maps) {
  for (final line in maps.split('\n')) {
    for (final part in line.split(' ')) {
      if (part.startsWith('/') && part.endsWith('libllama.so')) return part;
    }
  }
  return null;
}

/// Diretório pai de [path] sem a última fatia após a última '/'.
String dirnameOf(String path) {
  final index = path.lastIndexOf('/');
  return index <= 0 ? '' : path.substring(0, index);
}

/// Candidatos a diretório de bibliotecas nativas no aparelho:
/// 1. onde o `libllama.so` realmente está (via `/proc/self/maps`);
/// 2. o `lib/arm64` irmão do APK (extração padrão do Android);
/// 3. o `lib` irmão do APK;
/// 4. o próprio diretório do APK.
List<String> candidateLibraryDirs(
  String resolvedExecutable,
  String? mapsLibPath,
) {
  final dirs = <String>[];
  void add(String? dir) {
    if (dir == null || dir.isEmpty) return;
    if (!dirs.contains(dir)) dirs.add(dir);
  }

  if (mapsLibPath != null) add(dirnameOf(mapsLibPath));
  final exeDir = dirnameOf(resolvedExecutable);
  add('$exeDir/lib/arm64');
  add('$exeDir/lib');
  add(exeDir);
  return dirs;
}

/// Inspeciona os backends do ggml e, quando nenhum está registrado, tenta
/// registrá-los à mão.
///
/// O `llm_llamacpp` carrega os backends como `.so` separados no Android
/// (`GGML_BACKEND_DL=ON`); a inicialização dele pode terminar silenciosamente
/// com zero backends (o caminho de fallback SELinux devolve `true` sem
/// validar e uma flag estática impede novas tentativas no processo). Sem
/// backend registrado, todo `llama_model_load_from_file` falha com 'no
/// backends are loaded' — o que este serviço diagnostica e tenta reparar
/// antes de cada carregamento de modelo.
Future<BackendHealResult> ensureExecutionBackends() async {
  final notes = <String>[];
  final ffi.DynamicLibrary lib;
  try {
    lib = ffi.DynamicLibrary.open('libllama.so');
  } catch (error) {
    return BackendHealResult(
      registeredCount: 0,
      diagnostic: 'libllama.so não aberta: $error',
    );
  }

  final int Function() registeredCount;
  try {
    registeredCount = lib.lookupFunction<ffi.Size Function(), int Function()>(
      'ggml_backend_reg_count',
    );
  } catch (error) {
    return BackendHealResult(
      registeredCount: 0,
      diagnostic: 'ggml_backend_reg_count ausente: $error',
    );
  }

  final initial = registeredCount();
  if (initial > 0) {
    return BackendHealResult(registeredCount: initial, diagnostic: 'ok');
  }
  notes.add('reg_count inicial 0');

  if (!Platform.isAndroid) {
    return BackendHealResult(
      registeredCount: 0,
      diagnostic: 'sem backends registrados (${notes.join('; ')})',
    );
  }

  String? mapsLibPath;
  try {
    mapsLibPath = libllamaPathFromMaps(
      await File('/proc/self/maps').readAsString(),
    );
  } catch (_) {
    // Sem mapa legível: seguimos com os candidatos do caminho do APK.
  }
  final dirs = candidateLibraryDirs(Platform.resolvedExecutable, mapsLibPath);
  notes.add('candidatos: ${dirs.join(' | ')}');

  final ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Char>) ggmlBackendLoad;
  try {
    ggmlBackendLoad = lib
        .lookupFunction<
          ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Char>),
          ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Char>)
        >('ggml_backend_load');
  } catch (error) {
    return BackendHealResult(
      registeredCount: registeredCount(),
      diagnostic: 'ggml_backend_load ausente: $error; ${notes.join('; ')}',
    );
  }

  final loaded = <String>[];
  for (final dir in dirs) {
    final directory = Directory(dir);
    if (!directory.existsSync()) {
      notes.add('$dir (inexistente)');
      continue;
    }
    final backends =
        directory
            .listSync()
            .whereType<File>()
            .map((file) => file.uri.pathSegments.last)
            .where(isBackendSo)
            .toList()
          ..sort();
    notes.add('$dir (${backends.length} backends)');
    for (final name in backends) {
      final pathPtr = '$dir/$name'.toNativeUtf8();
      try {
        final result = ggmlBackendLoad(pathPtr.cast<ffi.Char>());
        if (result.address != 0) loaded.add(name);
      } catch (_) {
        notes.add('$name (exceção)');
      } finally {
        calloc.free(pathPtr);
      }
    }
  }

  final finalCount = registeredCount();
  notes.add(
    'carregados à mão: ${loaded.isEmpty ? 'nenhum' : loaded.join(', ')}',
  );
  return BackendHealResult(
    registeredCount: finalCount,
    diagnostic: '${notes.join('; ')}; reg_count final $finalCount',
  );
}
