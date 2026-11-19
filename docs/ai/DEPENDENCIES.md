# Dependências

Responsabilidade deste arquivo: inventário e finalidade. Fonte da verdade das versões: `apps/orbit_flutter/pubspec.yaml`.

SDK Dart: `>=3.6.0 <4.0.0`.

## Runtime

| Pacote | Versão | Uso | Onde |
|---|---|---|---|
| `file_picker` | ^8.1.7 | Seleção de anexos (guarda só os nomes) | `_attachFiles` em `main.dart` |
| `firebase_auth` | ^6.1.2 | Sessão de usuário e login/registro via Google | `services/orbit_auth_service.dart` |
| `firebase_core` | ^4.2.1 | Inicialização do Firebase | `createOrbitAuthService` em `services/orbit_auth_service.dart` |
| `flutter_svg` | ^2.0.17 | Ícones SVG dos conectores Google | `_ServiceIcon`; `test/google_connector_icons_test.dart` |
| `google_sign_in` | ^7.2.0 | Credencial de login Google e autorização OAuth dos conectores | `services/orbit_auth_service.dart`, `_connectGoogleService` |
| `orbit_local_models` | path (plugin interno) | Download verificado, preparação e execução offline Android ARM64 | `packages/orbit_local_models/`, `services/local_models_controller.dart` |
| `shared_preferences` | ^2.5.3 | Histórico local separado por UID e seleção do modelo no dispositivo | `services/conversation_store.dart`, `services/local_models_controller.dart` |

## Android nativo

- NDK `28.2.13676358` e CMake `3.22.1` (CI e plugin). O build baixa `llama.cpp` pelo CMake com revisão `2d8a32502909ca065c41c4cf5f2fb1c427c047fc` e verificação SHA-256. O APK carrega apenas a biblioteca CPU para `arm64-v8a`; não inclui servidor ou pesos.
- `HttpURLConnection`, `MessageDigest` e `StatFs` são APIs do Android/Java; não há dependência Dart extra de download. O plugin não é usado para inferência em desktop, iOS ou web.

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
- Ao adicionar ou remover uma dependência, atualize este arquivo.
