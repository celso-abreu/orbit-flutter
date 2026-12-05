# Dependências

Responsabilidade deste arquivo: inventário e finalidade. Fonte da verdade das versões: `apps/orbit_flutter/pubspec.yaml`.

SDK Dart: `>=3.9.0 <4.0.0`. CI fixa Flutter 3.50.1 (Dart 3.14) no env `FLUTTER_VERSION` de `ci.yml` e `release-apk.yml`.

GitHub Actions externas (nomes de repositório de terceiros, não caminhos deste projeto): actions/checkout v7.0.1, actions/upload-artifact v7.0.2, actions/setup-python v7.1.0 e subosito/flutter-action v2.23.0, todas fixadas por SHA de commit. As versões usam runtime Node.js 24, o que remove os avisos de descontinuação do Node 20.

## Runtime

| Pacote | Versão | Uso | Onde |
|---|---|---|---|
| `ffi` | ^2.1.0 | `toNativeUtf8`/`calloc` para chamar `ggml_backend_load` com caminho nativo | `services/llama_backend.dart` |
| `file_picker` | ^8.1.7 | Seleção de anexos (guarda só os nomes, higienizados) | `_attachFiles` em `screens/orbit_shell.dart` |
| `firebase_auth` | ^6.1.2 | Credencial Firebase opcional do serviço de autenticação (sem tela de login no app) | `services/orbit_auth_service.dart` |
| `firebase_core` | ^4.2.1 | Inicialização do Firebase | `createOrbitAuthService` em `services/orbit_auth_service.dart` |
| `flutter_svg` | ^2.0.17 | Ícones SVG dos conectores Google | `OrbitServiceIcon`; `test/google_connector_icons_test.dart` |
| `google_sign_in` | ^7.2.0 | Identidade Google e autorização OAuth dos conectores | `services/orbit_auth_service.dart`, `_connectGoogleService` |
| `llm_llamacpp` | ^0.7.0 | Inferência local GGUF (llama.cpp) com streaming em isolate | `services/local_inference.dart`, `_runLocalInference` em `screens/orbit_shell.dart` |
| `lucide_icons_flutter` | ^4.0.5 | Ícones do dock e do seletor de modelos | `widgets/orbit_sidebar.dart`, `screens/models_page.dart` |
| `path_provider` | ^2.1.5 | Pasta privada `<documentos>/models` para os downloads | `services/model_downloads.dart` |
| `shared_preferences` | ^2.5.3 | Histórico local de conversas e modelo escolhido | `services/conversation_store.dart`, `services/model_settings_store.dart` |

## Desenvolvimento

| Pacote | Versão | Uso |
|---|---|---|
| `flutter_test` | SDK | Testes de widget |
| `flutter_lints` | ^5.0.0 | Regras base de `analysis_options.yaml` (6.0.0 disponível, exige revisão das novas regras) |

## Assets

- `assets/google_2026/`: logos dos conectores; SVGs e o PNG transparente de Contatos (redesign de novembro/2026). PNG usa `Image.asset` do Flutter, sem pacote adicional.
- `assets/fonts/`: dois subconjuntos TTF locais (36 ícones, 12.300 bytes), registrados no pubspec; não adicionam dependências Dart nem carregamento remoto.
- Créditos e autorização em `apps/orbit_flutter/THIRD_PARTY_NOTICES.md`. Seleção e manutenção em [ICONOGRAPHY.md](ICONOGRAPHY.md).

## Ferramenta opcional de manutenção

`fonttools[woff]==4.68.0` (Python, inclui suporte Brotli) é usado por `tools/build_icon_fonts.py` para converter e verificar as fontes fornecidas pelo responsável. Não é necessário para rodar o app, os testes Flutter ou o CI normal. Os hashes das fontes de origem e a seleção ficam em `tools/orbit_icons.json`.

## Versões e atualizações

`flutter pub outdated` na auditoria de 2026-12-04:

| Pacote | Resolvido | Última | Situação |
|---|---|---|---|
| `file_picker` | 8.3.7 | 13.4.1 | Major atrás; migração exige revalidar o patch de `compileSdk` no CI |
| `firebase_auth` | 6.7.1 | 7.1.0 | Major atrás; migração exige reteste de login/sessão |
| `firebase_core` | 4.15.2 | 5.2.0 | Acompanha `firebase_auth` |
| `flutter_lints` | 5.0.0 | 6.0.0 | Novas regras podem exigir ajustes de código |
| `google_sign_in`, `flutter_svg`, `shared_preferences` | 7.2.0 / 2.5.1 / 2.5.3 | — | Já na última versão compatível |

Nenhuma atualização de major foi aplicada nesta manutenção: cada uma exige migração de API, revalidação de build nativo e testes de login, o que sai do escopo de uma alteração pequena e verificável.

## Notas

- Todos os pacotes de runtime são importados no código; nenhum não utilizado foi encontrado.
- O CI altera o `compileSdk` do `file_picker` para 36 por `sed` no cache do pub. Atualizar a versão do `file_picker` pode exigir ajustar esse passo em `ci.yml`/`release-apk.yml`.
- `llm_llamacpp` não é um plugin Gradle: a biblioteca nativa do llama.cpp é um *code asset* baixado de um GitHub Release do pacote durante `flutter pub get`/`flutter build` (pré-construídos para Android arm64-v8a, armeabi-v7a e x86_64). Requer Dart ^3.12 / Flutter >=3.44. O build do APK usa `LLM_LLAMACPP_ANDROID_VULKAN=0` (CPU only) e `--split-per-abi`, publicando apenas o APK arm64-v8a.
- Flutter ≥ 3.47 marca `package:flutter/material.dart` como obsoleto em favor de `material_ui`; o projeto mantém `package:flutter/material.dart` e o aviso aparece como info em `flutter analyze`.
- `apps/orbit_flutter/pubspec.lock` é versionado para builds reproduzíveis.
- Ao adicionar ou remover uma dependência, atualize este arquivo.
