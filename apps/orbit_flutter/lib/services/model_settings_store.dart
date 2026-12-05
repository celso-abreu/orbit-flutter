import 'package:shared_preferences/shared_preferences.dart';

/// Guarda no dispositivo o modelo escolhido na tela 'Modelos de IA'.
abstract interface class ModelSettingsStore {
  Future<String?> loadSelectedModelId();

  Future<void> saveSelectedModelId(String? modelId);
}

class SharedPreferencesModelSettingsStore implements ModelSettingsStore {
  static const _storageKey = 'orbit.selected-model.v1';

  @override
  Future<String?> loadSelectedModelId() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_storageKey);
  }

  @override
  Future<void> saveSelectedModelId(String? modelId) async {
    final preferences = await SharedPreferences.getInstance();
    if (modelId == null) {
      await preferences.remove(_storageKey);
      return;
    }
    final saved = await preferences.setString(_storageKey, modelId);
    if (!saved) {
      throw StateError(
        'O dispositivo recusou a gravação do modelo selecionado.',
      );
    }
  }
}
