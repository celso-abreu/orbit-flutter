import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:orbit_flutter/services/model_settings_store.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('salva, recupera e limpa o modelo selecionado', () async {
    final store = SharedPreferencesModelSettingsStore();

    expect(await store.loadSelectedModelId(), isNull);

    await store.saveSelectedModelId('qwen3.5-0.8b');
    expect(await store.loadSelectedModelId(), 'qwen3.5-0.8b');

    await store.saveSelectedModelId('gemma-4-e2b');
    expect(await store.loadSelectedModelId(), 'gemma-4-e2b');

    await store.saveSelectedModelId(null);
    expect(await store.loadSelectedModelId(), isNull);
  });
}
