import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

abstract interface class LocalModelsPlatform {
  /// null means this build/device cannot run local models.
  Future<List<String>?> installed();

  Future<void> install({
    required String model,
    required Uri url,
    required int bytes,
    required String sha256,
    required void Function(bool preparing, int percent) onProgress,
  });

  Future<void> remove(String model);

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
  Future<List<String>?> installed() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
    try {
      return await _channel.invokeListMethod<String>('installed');
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Future<void> install({
    required String model,
    required Uri url,
    required int bytes,
    required String sha256,
    required void Function(bool preparing, int percent) onProgress,
  }) =>
      _run(
        'install',
        {
          'model': model,
          'url': url.toString(),
          'bytes': bytes,
          'sha256': sha256
        },
        (event) {
          final percent = event['percent'];
          if (percent is int) onProgress(event['stage'] == 'prepare', percent);
        },
      );

  @override
  Future<void> remove(String model) =>
      _channel.invokeMethod<void>('remove', {'model': model});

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
