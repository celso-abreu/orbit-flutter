import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:orbit_local_models/orbit_local_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/conversation.dart';
import '../models/falcon_model.dart';

/// One controller per app; model files and selection are device-wide, not chats.
class LocalModelsController extends ChangeNotifier {
  LocalModelsController(this._platform);

  static const _preferenceKey = 'orbit.local-model.v1';
  static final _sources = {
    for (final model in FalconModel.values)
      model: LocalModelSource(
        id: model.id,
        url: model.downloadUri,
        bytes: model.downloadBytes,
        sha256: model.sha256,
      ),
  };

  final LocalModelsPlatform _platform;
  final Set<FalconModel> _installed = {};
  final Map<String, LocalModelPartial> _downloads = {};
  bool _disposed = false;
  bool _checking = true;
  bool _supported = false;
  bool _changingSelection = false;
  bool _generating = false;
  bool _stopRequested = false;
  bool _cancellingInstall = false;
  LocalModelStage _installStage = LocalModelStage.download;
  int _percent = 0;
  String? _error;
  FalconModel? _active;
  FalconModel? _installing;

  bool get checking => _checking;
  bool get supported => _supported;
  bool get busy =>
      _checking || _changingSelection || _generating || _installing != null;
  bool get cancellingInstall => _cancellingInstall;
  LocalModelStage get installStage => _installStage;
  int get percent => _percent;
  String? get error => _error;
  FalconModel? get activeModel => _active;
  FalconModel? get installing => _installing;

  bool isInstalled(FalconModel model) => _installed.contains(model);
  LocalModelPartial? partialFor(FalconModel model) => _downloads[model.id];

  Future<void> _refreshStatus() async {
    final status = await _platform.status(_sources.values.toList());
    _supported = status != null;
    _installed.clear();
    _downloads.clear();
    if (status != null) {
      _installed.addAll(
        FalconModel.values
            .where((model) => status.installed.contains(model.id)),
      );
      _downloads.addAll(status.downloads);
    }
    if (!_installed.contains(_active)) _active = null;
  }

  Future<void> initialize() async {
    try {
      await _refreshStatus();
      if (_supported) {
        final preferences = await SharedPreferences.getInstance();
        final saved = preferences.getString(_preferenceKey);
        for (final model in _installed) {
          if (model.id == saved) _active = model;
        }
      }
    } catch (_) {
      _error = 'Não foi possível consultar os modelos instalados.';
    } finally {
      _checking = false;
      _notify();
    }
  }

  Future<void> install(FalconModel model) async {
    final partial = partialFor(model);
    if (!_supported ||
        busy ||
        isInstalled(model) ||
        partial?.incompatible == true) {
      return;
    }
    _installing = model;
    final saved = partial?.bytes ?? 0;
    _installStage = saved == model.downloadBytes
        ? LocalModelStage.verify
        : LocalModelStage.download;
    _percent = _installStage == LocalModelStage.download
        ? saved * 100 ~/ model.downloadBytes
        : 0;
    _error = null;
    _notify();
    try {
      await _platform.install(
        _sources[model]!,
        onProgress: (stage, percent) {
          _installStage = stage;
          _percent = percent.clamp(0, 100).toInt();
          _notify();
        },
      );
      _downloads.remove(model.id);
      _installed.add(model);
      if (_active == null) await _saveSelection(model);
    } on PlatformException catch (error) {
      if (error.code != 'cancelled') _error = _installError(error.code);
    } catch (_) {
      _error = 'Não foi possível instalar o modelo. Tente novamente.';
    } finally {
      if (!_disposed && !isInstalled(model)) {
        try {
          await _refreshStatus();
        } catch (_) {
          // Keep the last known status and the installation error, if any.
        }
      }
      _installing = null;
      _cancellingInstall = false;
      _notify();
    }
  }

  Future<void> discardDownload(FalconModel model) async {
    if (!_supported ||
        busy ||
        isInstalled(model) ||
        partialFor(model) == null) {
      return;
    }
    await _change(() async {
      await _platform.discardDownload(model.id);
      _downloads.remove(model.id);
    });
  }

  Future<void> cancelInstall() async {
    if (_installing == null || _cancellingInstall) return;
    _cancellingInstall = true;
    _notify();
    try {
      await _platform.cancel();
    } catch (_) {
      _cancellingInstall = false;
      _error = 'Não foi possível cancelar a instalação.';
      _notify();
    }
  }

  Future<void> select(FalconModel? model) async {
    if (busy || (model != null && !isInstalled(model))) return;
    await _change(() => _saveSelection(model));
  }

  Future<void> remove(FalconModel model) async {
    if (busy || !isInstalled(model)) return;
    await _change(() async {
      await _platform.remove(model.id);
      _installed.remove(model);
      if (_active == model) await _saveSelection(null);
    });
  }

  Future<void> _change(Future<void> Function() action) async {
    _changingSelection = true;
    _error = null;
    _notify();
    try {
      await action();
    } catch (_) {
      _error = 'Não foi possível atualizar o modelo local.';
    } finally {
      _changingSelection = false;
      _notify();
    }
  }

  Future<void> _saveSelection(FalconModel? model) async {
    _active = model;
    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = model == null
          ? await preferences.remove(_preferenceKey)
          : await preferences.setString(_preferenceKey, model.id);
      if (!saved) throw StateError('selection');
    } catch (_) {
      _error =
          'A seleção do modelo vale para esta sessão, mas não pôde ser salva.';
    }
  }

  Future<void> generate({
    required FalconModel model,
    required String prompt,
    required List<ChatTurn> history,
    required void Function(String) onText,
  }) async {
    if (busy) throw PlatformException(code: 'busy');
    if (!isInstalled(model)) throw PlatformException(code: 'load_failed');
    _generating = true;
    _stopRequested = false;
    _notify();
    final recent = history.reversed
        .where((turn) =>
            turn.localModelId != null &&
            turn.prompt.isNotEmpty &&
            turn.response.trim().isNotEmpty &&
            turn.prompt.length <= 4000 &&
            turn.response.length <= 4000)
        .take(4)
        .toList()
        .reversed;
    final decoder =
        const Utf8Decoder(allowMalformed: true).startChunkedConversion(
      _TokenTextSink((text) {
        if (!_stopRequested && !_disposed && text.isNotEmpty) onText(text);
      }),
    );
    try {
      await _platform.generate(
        model: model.id,
        prompt: prompt,
        history: [
          for (final turn in recent) ...[turn.prompt, turn.response]
        ],
        onToken: decoder.add,
      );
    } finally {
      // Flush any split UTF-8 character without waiting on another stream.
      decoder.close();
      _generating = false;
      _notify();
    }
  }

  Future<void> stopGeneration() async {
    // Other callers must not cancel a download in order to stop a chat.
    if (!_generating || _stopRequested) return;
    _stopRequested = true;
    try {
      await _platform.cancel();
    } catch (_) {
      // Ignore pending tokens even if the native job is already finishing.
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    if (_generating) unawaited(stopGeneration());
    if (_installing != null) unawaited(cancelInstall());
    super.dispose();
  }

  static String _installError(String code) => switch (code) {
        'no_space' =>
          'Espaço insuficiente. Libere espaço para o download e para uma cópia temporária.',
        'integrity' =>
          'O arquivo baixado não passou na verificação. Baixe novamente.',
        'resume_unavailable' =>
          'O servidor não aceitou a retomada. O download salvo foi mantido. Tente novamente ou descarte-o para começar do zero.',
        'resume_incompatible' =>
          'Este download salvo não pôde ser associado à versão atual. Descarte-o para começar do zero.',
        'prepare_failed' =>
          'Não foi possível preparar o modelo. O download foi mantido para outra tentativa.',
        'invalid_model' => 'Este modelo não está disponível para instalação.',
        'storage' =>
          'Não foi possível gravar o modelo. Verifique o espaço livre.',
        _ => 'O download não terminou. Verifique a conexão e tente novamente.',
      };

  static String generationError(Object error) => switch (error) {
        PlatformException(code: 'context_limit') =>
          'A mensagem é longa demais para o modelo local. Envie um texto mais curto.',
        PlatformException(code: 'empty_response') =>
          'O modelo não gerou texto. Tente reformular a mensagem.',
        PlatformException(code: 'busy') =>
          'Aguarde a operação atual do modelo local.',
        PlatformException(code: 'load_failed') =>
          'Não foi possível abrir o modelo. Tente um modelo menor ou baixe o arquivo novamente.',
        _ => 'Não foi possível gerar uma resposta local. Tente novamente.',
      };
}

class _TokenTextSink implements Sink<String> {
  const _TokenTextSink(this.onText);

  final void Function(String) onText;

  @override
  void add(String data) => onText(data);

  @override
  void close() {}
}
