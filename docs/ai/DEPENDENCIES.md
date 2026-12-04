# Dependências

Responsabilidade deste arquivo: inventário e finalidade. Fonte da verdade das versões: `apps/orbit_flutter/pubspec.yaml`.

SDK Dart: `>=3.6.0 <4.0.0`.

## Runtime

| Pacote | Versão | Uso | Onde |
|---|---|---|---|
| `ffi` | ^2.1.0 | `toNativeUtf8`/`calloc` para chamar `ggml_backend_load` com caminho nativo | `services/llama_backend.dart` |
| `file_picker` | ^8.1.7 | Seleção de anexos (guarda só os nomes) | `_attachFiles` em `main.dart` |
| `firebase_auth` | ^6.1.2 | Credencial Firebase opcional do serviço de autenticação (sem tela de login no app) | `services/orbit_auth_service.dart` |
| `firebase_core` | ^4.2.1 | Inicialização do Firebase | `createOrbitAuthService` em `services/orbit_auth_service.dart` |
| `flutter_svg` | ^2.0.17 | Ícones SVG dos conectores Google | `_ServiceIcon`; `test/google_connector_icons_test.dart` |
| `google_sign_in` | ^7.2.0 | Identidade Google e autorização OAuth dos conectores | `services/orbit_auth_service.dart`, `_connectGoogleService` |
| `llm_llamacpp` | ^0.7.0 | Inferência local GGUF (llama.cpp) com streaming em isolate | `services/local_inference.dart`, `_runLocalInference` em `main.dart` |
| `path_provider` | ^2.1.5 | Pasta privada `<documentos>/models` para os downloads | `services/model_downloads.dart` |
| `shared_preferences` | ^2.5.3 | Histórico local de conversas | `services/conversation_store.dart` |

## Desenvolvimento

| Pacote | Versão | Uso |
|---|---|---|
| `flutter_test` | SDK | Testes de widget |
| `flutter_lints` | ^5.0.0 | Regras base de `analysis_options.yaml` |

## Assets

- `assets/google_2026/`: logos dos conectores; SVGs e o PNG transparente de Contatos (redesign de novembro/2026). PNG usa `Image.asset` do Flutter, sem pacote adicional.
- `assets/fonts/`: dois subconjuntos TTF locais (36 ícones, 12.300 bytes), registrados no pubspec; não adicionam dependências Dart nem carregamento remoto.
- Créditos e autorização em `apps/orbit_flutter/THIRD_PARTY_NOTICES.md`. Seleção e manutenção em [ICONOGRAPHY.md](ICONOGRAPHY.md).

## Ferramenta opcional de manutenção

`fonttools[woff]==4.68.0` (Python, inclui suporte Brotli) é usado por `tools/build_icon_fonts.py` para converter e verificar as fontes fornecidas pelo responsável. Não é necessário para rodar o app, os testes Flutter ou o CI normal. Os hashes das fontes de origem e a seleção ficam em `tools/orbit_icons.json`.

## Notas

- Todos os pacotes de runtime são importados no código; nenhum não utilizado foi encontrado.
- O CI altera o `compileSdk` do `file_picker` para 36 por `sed` no cache do pub. Atualizar a versão do `file_picker` pode exigir ajustar esse passo em `flutter.yml`.
- `llm_llamacpp` não é um plugin Gradle: a biblioteca nativa do llama.cpp é um *code asset* baixado de um GitHub Release do pacote durante `flutter pub get`/`flutter build` (pré-construídos para Android arm64-v8a, armeabi-v7a e x86_64). Requer Dart ^3.12 / Flutter >=3.44. O build do APK usa `LLM_LLAMACPP_ANDROID_VULKAN=0` (CPU only) e `--split-per-abi`, publicando apenas o APK arm64-v8a.
- Ao adicionar ou remover uma dependência, atualize este arquivo.
