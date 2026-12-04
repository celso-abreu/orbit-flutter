# Auditoria, refatoração e manutenção — Orbit Flutter

Manutenção técnica completa do app Flutter (`apps/orbit_flutter`) e dos pipelines do repositório.
Todas as funcionalidades existentes foram preservadas; os números abaixo vêm das execuções reais
do GitHub Actions nesta branch (Flutter 3.50.1 / Dart 3.14.0, Ubuntu) e de medições no código.

## A. Diagnóstico

### Bloqueadores encontrados (estado de `main`, `db721d9`)

| # | Problema | Impacto |
|---|---|---|
| 1 | `lib/main.dart` não compilava: `const Scaffold(child: Semantics(...))` — `Semantics` não tem construtor `const` | `flutter analyze` com **erro**; 4 dos 5 arquivos de teste nem carregavam |
| 2 | `GoogleSignInException.message` não existe no `google_sign_in` atual (o campo é `description`) | erro de compilação em `main.dart:327` |
| 3 | `find.byImage` foi removido do `flutter_test` | erro de compilação em `test/google_connector_icons_test.dart:52` |
| 4 | Pipeline Android quebrado: o patch de `compileSdk` do `file_picker` casava `file_picker-8.3.7/example/android/build.gradle` (que não tem `compileSdk`) e o passo falhava | `flutter build apk` nunca chegava a rodar |
| 5 | O job publicava Release e sobrescrevia o branch `release-apk` a cada **pull request** | releases com código não revisado |
| 6 | `dart format` rodava sem `--set-exit-if-changed` | formatação divergente entrava no repositório |

Linha de base medida: `flutter analyze` → **3 erros + 29 infos**; `flutter test` → "Some tests failed"
(4 arquivos não compilavam, só `conversation_store_test.dart` executava 1 teste).

### Débitos técnicos

- **Arquitetura**: `main.dart` com **3.377 linhas / 112 KB** e **33 classes privadas** concentrava tema, gate de auth, login, shell, navegação, sidebar, header, composer, conectores, arquivadas e todos os widgets — acoplamento alto, baixa coesão, `library_private_types_in_public_api` em 3 pontos.
- **Duplicação de UI**: 6 `CircularProgressIndicator` repetindo o mesmo `Semantics`; decoração de cartão repetida em 5 telas; estado vazio repetido em 2 telas.
- **Cores soltas**: **19** ocorrências de `Color(0xFF…)` dentro de `main.dart`, fora de `OrbitAppleTokens`.
- **Strings mágicas**: ações de conversa (`'rename'`, `'archive'`, …) trafegando como `String` em 3 widgets.
- **Snackbars**: **16** chamadas diretas a `.showSnackBar(` espalhadas, com durações e mensagens inconsistentes.
- **Lints**: `library_private_types_in_public_api`, `use_key_in_widget_constructors`, `use_build_context_synchronously`, `prefer_const_*` (11 ocorrências), `withOpacity` obsoleto, import desnecessário.
- **Persistência frágil**: um único item corrompido no JSON derrubava o histórico inteiro (`FormatException` no `map`).
- **Robustez**: nomes de anexo exibidos como vieram do seletor (caminhos longos); corte de resumo por `substring` (risco de quebrar emojis).
- **Docs**: `README` e `docs/ai/` descreviam `main.dart` monolítico e o workflow `flutter.yml` (que não existe mais).

## B. Manutenção realizada

### Corrigido
- Erros de compilação 1–3 (`const Semantics`, `GoogleSignInException.description` com fallback para `code`, finder por `AssetImage` no lugar de `byImage`).
- Pipeline Android (item 4), com diagnóstico real: o plugin declara `compileSdk 34` e `flutter_plugin_android_lifecycle` exige 36. O patch agora age **somente** nos módulos `file_picker-*/android/build.gradle(.kts)` e falha explicitamente se o ajuste não for aplicado.
- Publicação separada da validação (item 5): `ci.yml` (verify + APK em PR/push) e `release-apk.yml` (Release só em `main`/tag).
- CI agora **falha** em formatação divergente (item 6) e o código está formatado.

### Arquivos criados (`lib/`)
- `app.dart` — `OrbitApp` (MaterialApp + tema + gate).
- `theme/orbit_theme.dart` — `buildOrbitTheme()` com os temas que estavam no `build`.
- `navigation/orbit_destination.dart`, `navigation/conversation_action.dart` (enums no lugar de strings).
- `models/google_connector.dart`, `models/google_service.dart` (catálogo `googleServices`).
- `screens/`: `orbit_auth_gate.dart`, `google_sign_in_screen.dart`, `orbit_shell.dart`, `welcome_panel.dart`, `conversation_view.dart`, `connectors_page.dart`, `archive_page.dart`, `widgets/composer.dart`.
- `widgets/`: `orbit_sidebar.dart`, `orbit_sidebar_nav_button.dart`, `orbit_conversation_row.dart`, `orbit_sidebar_drag_handle.dart`, `workspace_header.dart`, `orbit_account_menu.dart`, `orbit_auth_message.dart`, `orbit_page_intro.dart`, `orbit_screen_scaffold.dart`, `orbit_surface_card.dart`, `orbit_empty_state.dart`, `orbit_service_icon.dart`, `orbit_loading_indicator.dart`, `connector_action_button.dart`.

### Arquivos modificados
- `lib/main.dart`: **3.377 → 18 linhas** (só `runApp` + bootstrap).
- `lib/orbit_apple_tokens.dart`: 45 tokens (43 + `privacyHighlight` e `focusedOutline`).
- `lib/services/conversation_store.dart`: tolera itens corrompidos (pula o item, mantém o resto), valida JSON inválido e aplica o limite de 100 também na gravação.
- `lib/models/conversation.dart`: `if` com chaves (lint) — formato JSON inalterado.
- `analysis_options.yaml`: `flutter_lints` + `avoid_print`/`prefer_const_*`, `build/**` fora da análise.
- `pubspec.yaml`: piso do SDK em `>=3.9.0 <4.0.0` (exigência real das dependências atuais). **Nenhuma dependência adicionada ou removida.**
- Testes: `auth_gate_test`, `widget_test`, `orbit_icons_test`, `google_connector_icons_test`, `conversation_store_test` (reescrito) e novo `conversation_test`.
- CI: `flutter.yml` → `ci.yml` (validação + APK) e `release-apk.yml` (publicação); `ai-docs.yml` mantido; `diagnostics.yml` mantido como ferramenta manual.
- Docs: `README.md`, `AGENTS.md`, `docs/ai/ARCHITECTURE.md`, `docs/ai/PROJECT_MAP.md`, `docs/ai/DEPENDENCIES.md`, `docs/ai/SYMBOL_INDEX.md` (regerado).
- `.gitignore`: `.ci_scaffold/` e nota sobre o `pubspec.lock` versionado.

### Removido
- 33 classes privadas do `main.dart` deixaram de existir nesse arquivo: `_NavigationSnapshot`, `_AuthMessage`, `_AuthLoadingScreen`, `_WelcomePanel`, `_ServiceIcon`, `_PageIntro`, `_ConnectorAction`, `_ConnectorSection`, `_ConnectedAccountCard`, `_ArchiveEmptyState`, `_ArchiveConversationRow`, `_AccountMenu`, `_WorkspaceHeader`, `_SidebarNavButton`, `_ConversationSidebarRow`, `_SidebarDragArea`, `_ComposerAddMenuItem`, `_GoogleConnector` e widgets equivalentes — todos viraram widgets públicos com `Key` na árvore `screens/`/`widgets/` (nenhuma funcionalidade perdida; nada foi apagado sem substituição).
- Helpers intermediários criados durante a própria refatoração (`_Page`, snapshots de navegação) foram eliminados antes da entrega.
- Workflow temporário `codemod.yml` (usado apenas para diagnosticar o build Android) — não fica no repositório.
- Imports obsoletos, `dead_code` e `const` desnecessários apontados pelo analyzer/`dart fix`.

### Dependências
Nenhuma adicionada ou removida. `flutter pub outdated` (2026-12-04) mostra majors disponíveis — `file_picker` 8.3.7→13.4.1, `firebase_auth` 6.7.1→7.1.0, `firebase_core` 4.15.2→5.2.0, `flutter_lints` 5.0.0→6.0.0 — **não atualizadas**: cada uma exige migração de API, reteste do login Google e revalidação do build nativo, o que contraria "alteração pequena e verificável". Registrado em `docs/ai/DEPENDENCIES.md`.

## C. Melhorias arquiteturais

- **Camadas explícitas**: bootstrap (`main.dart`) → raiz (`app.dart`) → telas (`screens/`) → componentes (`widgets/`) → domínio/dados (`models/`, `services/`, `navigation/`) → tema (`theme/`). Nenhuma tela acessa `SharedPreferences`, Firebase ou `FilePicker` diretamente: tudo passa pelo shell ou por serviços injetados.
- **Injeção preservada** (`ConversationStore`, `OrbitAuthService`, `storeForUser`), então os testes rodam sem Firebase.
- **Tipos no lugar de strings**: `ConversationAction` (rename/archive/restore/delete) e `OrbitDestination` (com título) eliminaram comparações com literais em três widgets.
- **Componentização com coesão**: cartão de superfície (5 usos), estado vazio (3), ícone de serviço (6) e indicador de carregamento com rótulo de acessibilidade passaram a ser componentes únicos, garantindo `separatorFor`/`usesLargeText` em todos os lugares.
- **Tokens fechados**: `grep 'Color(0x'` fora de `orbit_apple_tokens.dart` → **0** (antes eram 19 dentro de `main.dart`).
- **Estado mais previsível**: `_saveHistory` não regrava JSON idêntico (`_sameConversations`); `_sortedVisible` substitui dois pipelines de filtro/ordenação duplicados; `_toggleAnonymousChat` centraliza a alternância e o feedback (antes o cabeçalho desktop alternava **sem** confirmar).
- **Erros padronizados**: 16 `.showSnackBar(` → 2 pontos de chamada encapsulados em `_showMessage`/`_showUnavailable`.
- **Sem abstrações desnecessárias**: mantido `setState` (nenhum BLoC/Riverpod introduzido), nenhuma camada de "usecase" artificial, nenhuma dependência nova.

## D. Validação (execuções reais no GitHub Actions)

Ambiente: `ubuntu-latest`, Flutter 3.50.1 (stable, fixado em `FLUTTER_VERSION`), Dart 3.14.0.

| Passo | Comando | Resultado |
|---|---|---|
| Dependências | `flutter pub get` | ✅ |
| Formatação | `dart format --output=none --set-exit-if-changed lib test` | ✅ 41 arquivos, nenhum divergente |
| Análise estática | `flutter analyze --no-fatal-infos` | ✅ **0 erros, 0 warnings, 0 anotações**; 30 *infos* `deprecated_member_use` do import `package:flutter/material.dart` |
| Testes | `flutter test --reporter expanded` | ✅ **35 casos, todos passando** (`All tests passed!`) |
| Build Android | `flutter build apk --release` | ✅ APK gerado e publicado como artifact `orbit-android-apk` |
| Docs | `python3 tools/check_docs.py` + `python3 tools/gen_project_map.py --check` | ✅ (workflow `ai-docs`) |

Os 6 testes novos (`test/refactor_components_test.dart`) cobrem justamente o que a refatoração moveu: `WorkspaceHeader` (alternância do modo anônimo e menu de ações tipado), `ArchivePage` (restauração, exclusão e estado vazio), `ConnectorsPage` (filtro por categoria, conexão de serviço, conta conectada e selo "Conectado") e o contrato de cores do composer.

Anotações das execuções: **nenhuma** — os avisos de depreciação do Node 20 desapareceram com a atualização das actions.

### Problemas que permanecem
- **`material_ui`**: no Flutter 3.50, `package:flutter/material.dart` está marcado como obsoleto em favor de `material_ui` (30 infos). A migração automática (`dart fix`) adicionava a dependência e quebrava o escopo do `pubspec.yaml`, então foi revertida de propósito. Migrar de verdade exige adicionar `material_ui`, revisar tema/Cupertino e revalidar testes e APK.
- **iOS/macOS/Windows**: não há runners Apple/Windows disponíveis; esses builds não foram executados. O código Dart é compartilhado e os runners Android são gerados no CI com `flutter create`.
- **Cobertura**: não existe teste do fluxo OAuth real (exige credenciais Firebase); o gate de autenticação e os estados de erro são cobertos por fakes.

## E. Recomendações

1. Migrar para `material_ui` quando a versão mínima do SDK permitir, em PR dedicado.
2. Planejar os majors pendentes (`file_picker` 13, `firebase_core` 5 / `firebase_auth` 7) revalidando o patch de `compileSdk` e o login Google.
3. Acrescentar `flutter test --coverage` ao job `verify` e publicar o relatório como artifact.
4. Criar teste de integração do login com Firebase Emulator Suite (sem secrets).
5. Testar layout em telas < 380 px e com `textScaler` alto (o código usa `usesLargeText`, mas não há teste no extremo).
6. Rodar o workflow **diagnostics** (manual) quando quiser um retrato atualizado de `pub outdated`, analyzer e testes.

## F. Revisão final (segunda passada) e riscos

Revisão feita sobre o diff completo (`53 arquivos`, `+5581/-3732`) comparando o `main.dart`
original com a árvore nova, método a método.

### Regressão encontrada e corrigida

- **Cores do composer e da busca de conectores.** A primeira versão da refatoração trocou os
  `Color(0xFF…)` desses dois arquivos por tokens de superfície equivalentes "por papel"
  (`groupedSurface` = `#1A1A1A`, `elevatedSurface` = `#333333`), mas os valores originais eram
  `#1C1C1E`/`#2C2C2E`/`#F2F2F7`/`#8E8E93`/`#E5E5E7`. Isso escurecia o fundo do composer
  (`#1C1C1E` → `#1A1A1A`) e, principalmente, deixava o botão "+" e os botões redondos com o mesmo
  tom da página (`#333333` → fundo `#1A1A1A`), reduzindo a affordance.
  **Correção**: tokens novos com os valores originais (`composerSurface`, `composerOutline`,
  `composerInput`, `composerHint`, `composerButton*`, `composerMenu*`, `privacyHighlight`),
  com um teste de contrato em `test/refactor_components_test.dart` que trava os hexadecimais.
  Auditoria posterior: `grep` de `Color(0x…)` fora dos tokens → **0**.

### Outras correções desta passada

- `_handleSystemBack` voltou a usar `_composerFocusNode.hasFocus` (o `primaryFocus == node` só valia quando o campo já estava com foco no mesmo nó, podendo consumir o "voltar" errado).
- Título do `AppBar` compacto e do cabeçalho desktop unificados em `_page.title`/`selected.title`, eliminando condicionais duplicadas.
- `OrbitEmptyState` ganhou `iconSize`/`messageStyle`/`messageSpacing` para o estado vazio dos
  conectores manter exatamente o tamanho 40, o estilo `secondaryBody` e o espaçamento 4 originais.
- GitHub Actions atualizadas e fixadas por SHA (checkout v7.0.1, upload-artifact v7.0.2,
  setup-python v7.1.0, flutter-action v2.23.0) — resolve a depreciação do Node 20 sem mudar
  nenhum passo de build/assinatura.
- `diagnostics.yml` revisado: só `workflow_dispatch`, `concurrency` para não disputar o branch,
  branch único `ci-diagnostics` recriado a cada execução, relatório também como artifact
  (publicação não é mais o único caminho para o resultado) e versões de action atualizadas.

### Verificações de equivalência (nenhuma diferença encontrada)

- **Chaves de widget**: 12 no original, 12 na árvore nova, conjunto idêntico.
- **Métodos do shell**: todos os 46 métodos/helpers do `main.dart` antigo têm equivalente; 13 idênticos
  byte a byte após normalização; as 27 diferenças foram lidas uma a uma (formatação, `_showMessage`,
  `GoogleSignInException.description`, `characters.take(160)`, `_sanitizeAttachmentName`,
  `_sameConversations`, `_sortedVisible`, `_toggleAnonymousChat`).
- **Constantes de comportamento**: sidebar `304`, breakpoint `900`, limite de anexos `10`,
  limite de histórico `100`, resumo de `160` caracteres, offsets/durações do composer
  (`Offset(0, -210)`, `180 ms`, `24 ms`), larguras `760/780/820` — todas preservadas.
- **Regras de negócio**: histórico por UID (`orbit.conversation-history.v1[.user.<uid>]`),
  conversas `anon-` só em memória, título único com sufixo `(n)`, escopos Google somente leitura,
  login obrigatório em release e convidado só fora de release — inalteradas.
- **Catálogo de conectores**: os 8 serviços, escopos, ícones e assets idênticos; só a classe
  privada virou pública.

### Riscos residuais

| Risco | Severidade | Observação |
|---|---|---|
| `material.dart` depreciado (30 infos) | baixa | funciona na faixa de SDK atual; migração é tarefa própria |
| Regressão visual fora dos casos cobertos | baixa/média | o app não tem golden tests; os 35 testes cobrem estrutura, chaves, textos e fluxo, não pixels |
| `flutter test` não cobre OAuth/Firebase reais | média | exige credenciais; coberto por fakes |
| Builds iOS/macOS/Windows não executados | média | sem runners na infraestrutura; código Dart compartilhado |
| `file_picker` com `compileSdk` corrigido por patch no CI | média | solução paliativa; desaparece ao atualizar para `file_picker` 9+ |
| Tokens novos do composer | baixa | cobertos por teste de contrato com os hexadecimais originais |

Nenhuma funcionalidade foi removida: `main.dart` foi reduzido ao bootstrap, `flutter.yml` virou
`ci.yml` + `release-apk.yml` e o `codemod.yml` era temporário desta auditoria; nenhum outro arquivo foi excluído
(`git diff --diff-filter=D` só mostra o `flutter.yml`, renomeado para `release-apk.yml`).

