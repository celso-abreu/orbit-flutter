# Mapa do projeto

Responsabilidade deste arquivo: **onde** cada coisa está. Para **como** funciona, veja `ARCHITECTURE.md`.

## Estrutura

```
.
├── AGENTS.md, CLAUDE.md, GEMINI.md   instruções para agentes
├── .geminiignore                     exclusões de contexto do Gemini CLI
├── .claude/settings.json             exclusões de leitura do Claude Code
├── README.md                         uso, Actions, configuração Google/Firebase
├── tools/
│   ├── gen_project_map.py            índice de símbolos Dart com linhas (--stdout, --check)
│   ├── check_docs.py                 valida links, caminhos e símbolos da documentação
│   ├── build_icon_fonts.py           gera/verifica TTFs e OrbitIcons
│   └── orbit_icons.json              seleção de glifos e hashes das fontes
├── .github/
│   ├── copilot-instructions.md       ponteiro para o Copilot
│   └── workflows/flutter.yml         CI: verify (format, analyze, test) + APK Android + releases
├── docs/
│   ├── ai/                           documentação para agentes e análise de iconografia
│   └── apple-design-flutter/         guia de design Apple-like (SKILL.md + references/)
└── apps/orbit_flutter/
    ├── pubspec.yaml                  dependências e assets
    ├── analysis_options.yaml         flutter_lints + avoid_print + prefer_const_*
    ├── THIRD_PARTY_NOTICES.md        créditos dos assets e autorização das fontes de ícones
    ├── assets/google_2026/           SVGs/PNG dos conectores Google
    ├── assets/fonts/                 subconjuntos TTF de Luminous e Google Symbols
    ├── lib/
    │   ├── main.dart                 app: tema, shell, telas e widgets
    │   ├── orbit_apple_tokens.dart   tokens visuais (cores, tipografia, medidas)
    │   ├── orbit_icons.dart          constantes geradas dos ícones locais
    │   ├── models/conversation.dart  Conversation, ChatTurn e JSON
    │   ├── models/llm_model.dart     catálogo de modelos GGUF Q4_K_M e níveis
    │   └── services/
    │       ├── conversation_store.dart  persistência local das conversas
    │       ├── local_inference.dart  inferência GGUF local (llama.cpp) com streaming
    │       ├── model_downloads.dart  download de modelos com progresso e retomada
    │       ├── model_settings_store.dart  modelo selecionado no dispositivo
    │       └── orbit_auth_service.dart  Firebase Auth + Google Sign-In
    └── test/
        ├── workspace_entry_test.dart         abertura direta do workspace sem login
        ├── conversation_store_test.dart      isolamento local por UID
        ├── llm_model_catalog_test.dart       integridade do catálogo de modelos
        ├── local_inference_test.dart         histórico enviado ao modelo e troca de motor
        ├── model_downloads_test.dart         download, retomada e cancelamento
        ├── model_settings_store_test.dart    persistência do modelo selecionado
        ├── models_page_test.dart             tela Modelos de IA e seleção
        ├── widget_test.dart                  testes de widget da interface
        ├── orbit_icons_test.dart             fontes locais e integração dos ícones
        └── google_connector_icons_test.dart  carregamento e integração das imagens dos conectores
```

Não versionados (gerados no CI ou localmente): `apps/orbit_flutter/android/`, `.ci_scaffold/`, `build/`, `.dart_tool/`.

## Componentes de `lib/main.dart`

Para os números de linha de cada símbolo: `python3 tools/gen_project_map.py --stdout`.

| Área | Símbolos |
|---|---|
| Entrada e tema | `main`, `OrbitApp` |
| Identidade Google dos conectores | `OrbitAuthService`, `FirebaseOrbitAuthService`, `UnavailableOrbitAuthService`, `GoogleSignInClient`, `OrbitAuthUser` em `services/orbit_auth_service.dart` |
| Dados dos conectores | `_googleServices`, `_GoogleConnector` |
| Estado e navegação | `OrbitShell`, `_OrbitShellState`, `_Page`, `_NavigationSnapshot` |
| Barra lateral | `OrbitSidebar`, `_SidebarNavButton`, `_ConversationSidebarRow`, `_SidebarDragArea` |
| Cabeçalho desktop | `_WorkspaceHeader` |
| Conversa | `_WelcomePanel`, `_ConversationView`, `_Composer`, `_ComposerAddMenuItem` |
| Modelos de IA | `_ModelsPage`, `_ModelTierSection`, `_ModelCard`, `_ModelBadge`, `_ModelStorageCard`, `_Pill`, `_DemoModelBanner`, `LlmModel`, `ModelTier`, `kOrbitModelCatalog`, `llmModelById` em `models/llm_model.dart` |
| Modelo selecionado | `ModelSettingsStore`, `SharedPreferencesModelSettingsStore` em `services/model_settings_store.dart`; `_OrbitShellState._selectModel` |
| Download de modelos | `ModelDownloadManager`, `ModelDownloadState`, `ModelDownloadStatus`, `DownloadOverview`, `formatDownloadSize` em `services/model_downloads.dart`; `_ModelDownloadControls` em `main.dart` |
| Resposta local da IA | `LocalInferenceService`, `LocalInferenceEngine`, `LlamaCppEngine`, `InferenceMessage`, `buildInferenceHistory` em `services/local_inference.dart`; `_runLocalInference` em `main.dart` |
| Conectores | `_ConnectorsPage`, `_ConnectorSection`, `_ConnectorServiceRow`, `_ConnectorAction`, `_ConnectedAccountCard`, `_ServiceIcon`, `_ConnectorFilter` |
| Arquivadas | `_ArchivePage`, `_ArchiveConversationRow`, `_ArchiveConversationDetails`, `_ArchiveEmptyState` |
| Comum | `_PageIntro` |

## Onde mexer

| Tarefa | Arquivo / símbolo |
|---|---|
| Cor, fonte, raio, tamanho | `orbit_apple_tokens.dart` |
| Ícones da interface | `orbit_icons.dart`, `tools/orbit_icons.json`; análise em [ICONOGRAPHY.md](ICONOGRAPHY.md) |
| Tema global | `OrbitApp.build` em `main.dart` |
| Enviar mensagem, resposta local ou demonstrativa, parar geração | `_OrbitShellState._sendMessage`, `_runLocalInference`, `_stopGeneration` |
| Renomear, arquivar, restaurar, excluir | `_OrbitShellState._renameConversation` e vizinhos |
| Navegação e botão voltar | `_rememberCurrentScreen`, `_goBackOrHome`, `_handleSystemBack` |
| Adicionar/remover modelo do catálogo local | `models/llm_model.dart` (`kOrbitModelCatalog`) |
| Trocar o padrão do seletor de modelos | `models/llm_model.dart` (`kDefaultLlmModelId`) |
| Persistir/recuperar modelo selecionado | `services/model_settings_store.dart` |
| Baixar/retomar/cancelar modelo GGUF | `services/model_downloads.dart`, `_ModelDownloadControls` |
| Parâmetros de inferência (contexto, threads, GPU) | `LlamaCppEngine` em `services/local_inference.dart` |
| Prompt de sistema e tamanho do histórico | `kOrbitSystemPrompt`, `buildInferenceHistory` em `services/local_inference.dart` |
| Adicionar/remover conector Google | `_googleServices`, `_connectGoogleService`, `_disconnectGoogle` |
| Campo de mensagem e anexos | `_Composer`, `_attachFiles` |
| Formato salvo no histórico | `models/conversation.dart` (+ chave de versão em `conversation_store.dart`) |
| Build/APK, assinatura, secrets | `.github/workflows/flutter.yml` |
| Ferramentas de documentação | `tools/` |
