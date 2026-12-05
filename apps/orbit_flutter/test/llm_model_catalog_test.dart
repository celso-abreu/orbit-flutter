import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_flutter/models/llm_model.dart';

void main() {
  test('catálogo mantém ids únicos, links válidos e padrão existente', () {
    final ids = kOrbitModelCatalog.map((model) => model.id).toList();
    expect(ids.toSet(), hasLength(ids.length));

    for (final model in kOrbitModelCatalog) {
      expect(model.repository, isNotEmpty);
      expect(model.file, endsWith('.gguf'));
      expect(model.file, contains('Q4_K_M'));
      expect(model.repositoryUrl, startsWith('https://huggingface.co/'));
      expect(model.downloadUrl, contains('/resolve/main/'));
      expect(model.description, isNotEmpty);
    }

    expect(ModelTier.values, hasLength(3));
    for (final tier in ModelTier.values) {
      expect(
        kOrbitModelCatalog.where((model) => model.tier == tier),
        isNotEmpty,
      );
    }

    expect(llmModelById(kDefaultLlmModelId), isNotNull);
    expect(llmModelById('modelo-inexistente'), isNull);
    expect(llmModelById(null), isNull);
  });
}
