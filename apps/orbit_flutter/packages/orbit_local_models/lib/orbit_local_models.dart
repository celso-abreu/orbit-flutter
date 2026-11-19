import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class LocalModelSource {
  const LocalModelSource({
    required this.id,
    required this.url,
    required this.bytes,
    required this.sha256,
  });

  final String id;
  final Uri url;
  final int bytes;
  final String sha256;

  Map<String, Object> get _args => {
        'model': id,
        'url': url.toString(),
        'bytes': bytes,
        'sha256': sha256,
      };
}

class LocalModelPartial {
  const LocalModelPartial({required this.bytes, required this.incompatible});

  /// Bytes persisted for this exact source; zero for incompatible files.
  final int bytes;
  final bool incompatible;
}

class LocalModelsStatus {
  const LocalModelsStatus({required this.installed, required this.downloads});

  final Set<String> installed;
  final Map<String, LocalModelPartial> downloads;
}

enum LocalModelStage { download, verify, prepare }

abstract interface class LocalModelsPlatform {
  /// Local inventory only. Null means this build/device cannot run local models.
  Future<LocalModelsStatus?> status(List<LocalModelSource> sources);

  Future<void> install(
    LocalModelSource source, {
    required void Function(LocalModelStage stage, int percent) onProgress,
  });

  Future<void> remove(String model);
  Future<void> discardDownload(String model);

  Future<void> generate({
    required String model,
    required String prompt,
    required List<String> history,
    required void Function(Uint8List bytes) onToken,
  });

  Future<void> cancel();
}

class AndroidLocalModels implements LocalModelsPlatform {
  AndroidLocalModels({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel('orbit/local_models');

  final MethodChannel _channel;
  int _nextJob = 0;
  int? _job;

  @override
  Future<LocalModelsStatus?> status(List<LocalModelSource> sources) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
    try {
      final result = await _channel.invokeMapMethod<String, Object?>(
        'status',
        [for (final source in sources) source._args],
      );
      if (result == null) return null;
      final downloads = (result['downloads']! as Map).cast<String, Map>();
      return LocalModelsStatus(
        installed: (result['installed']! as List).cast<String>().toSet(),
        downloads: {
          for (final entry in downloads.entries)
            entry.key: LocalModelPartial(
              bytes: entry.value['bytes'] as int,
              incompatible: entry.value['incompatible'] as bool,
            ),
        },
      );
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Future<void> install(
    LocalModelSource source, {
    required void Function(LocalModelStage stage, int percent) onProgress,
  }) =>
      _run('install', source._args, (event) {
        final percent = event['percent'];
        final stage = switch (event['stage']) {
          'download' => LocalModelStage.download,
          'verify' => LocalModelStage.verify,
          'prepare' => LocalModelStage.prepare,
          _ => null,
        };
        if (stage != null && percent is int) onProgress(stage, percent);
      });

  @override
  Future<void> remove(String model) =>
      _channel.invokeMethod<void>('remove', {'model': model});

  @override
  Future<void> discardDownload(String model) =>
      _channel.invokeMethod<void>('discardDownload', {'model': model});

  @override
  Future<void> generate({
    required String model,
    required String prompt,
    required List<String> history,
    required void Function(Uint8List bytes) onToken,
  }) =>
      _run('generate', {'model': model, 'prompt': prompt, 'history': history}, (
        event,
      ) {
        final token = event['token'];
        if (token is Uint8List) onToken(token);
      });

  Future<void> _run(
    String method,
    Map<String, Object?> args,
    void Function(Map<Object?, Object?>) onEvent,
  ) async {
    if (_job != null) throw PlatformException(code: 'busy');
    final job = ++_nextJob;
    _job = job;
    _channel.setMethodCallHandler((call) async {
      final event = call.arguments;
      if (call.method == 'event' && event is Map && event['job'] == job) {
        onEvent(Map<Object?, Object?>.from(event));
      }
    });
    try {
      await _channel.invokeMethod<void>(method, {...args, 'job': job});
    } finally {
      _channel.setMethodCallHandler(null);
      _job = null;
    }
  }

  @override
  Future<void> cancel() async {
    final job = _job;
    if (job != null) await _channel.invokeMethod<void>('cancel', {'job': job});
  }
}
