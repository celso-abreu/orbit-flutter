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
    │   ├── main.dart                 app: tema, autenticação, shell, telas e widgets
    │   ├── orbit_apple_tokens.dart   tokens visuais (cores, tipografia, medidas)
    │   ├── orbit_icons.dart          constantes geradas dos ícones locais
    │   ├── models/conversation.dart  Conversation, ChatTurn e JSON
    │   ├── models/falcon_model.dart   catálogo, tamanhos, revisão e SHA-256
    │   └── services/
    │       ├── conversation_store.dart       persistência local por UID
    │       ├── local_models_controller.dart  instalação, seleção e streaming
    │       └── orbit_auth_service.dart        Firebase Auth + Google Sign-In
    ├── packages/orbit_local_models/  canal Flutter, plugin Android e motor JNI/C++
    └── test/
        ├── auth_gate_test.dart              login, configuração e modo convidado
        ├── conversation_store_test.dart      isolamento local por UID
        ├── widget_test.dart                  testes de widget da interface
        ├── local_models_test.dart            catálogo, seleção, streaming e cancelamento
        ├── orbit_icons_test.dart             fontes locais e integração dos ícones
        └── google_connector_icons_test.dart  carregamento e integração das imagens dos conectores
```

Não versionados (gerados no CI ou localmente): `apps/orbit_flutter/android/`, `.ci_scaffold/`, `build/`, `.dart_tool/`.

## Componentes de `lib/main.dart`

Para os números de linha de cada símbolo: `python3 tools/gen_project_map.py --stdout`.

| Área | Símbolos |
|---|---|
| Entrada, tema e autenticação | `main`, `OrbitApp`, `_OrbitAuthGate`, `_GoogleSignInScreen`, `_AuthLoadingScreen`, `_AuthMessage`, `_AccountMenu` |
| Login/registro Firebase | `OrbitAuthService`, `FirebaseOrbitAuthService`, `GoogleSignInClient`, `OrbitAuthUser` em `services/orbit_auth_service.dart` |
| Dados dos conectores | `_googleServices`, `_GoogleConnector` |
| Estado e navegação | `OrbitShell`, `_OrbitShellState`, `_Page`, `_NavigationSnapshot` |
| Barra lateral | `OrbitSidebar`, `_SidebarNavButton`, `_ConversationSidebarRow`, `_SidebarDragArea` |
| Cabeçalho desktop | `_WorkspaceHeader` |
| Conversa | `_WelcomePanel`, `_ConversationView`, `_Composer`, `_ComposerAddMenuItem` |
| Modelos locais | `_LocalModelsPage`, `_LocalModelCard`, `LocalModelsController` |
| Conectores | `_ConnectorsPage`, `_ConnectorSection`, `_ConnectorServiceRow`, `_ConnectorAction`, `_ConnectedAccountCard`, `_ServiceIcon`, `_ConnectorFilter` |
| Arquivadas | `_ArchivePage`, `_ArchiveConversationRow`, `_ArchiveConversationDetails`, `_ArchiveEmptyState` |
| Comum | `_PageIntro` |

## Onde mexer

| Tarefa | Arquivo / símbolo |
|---|---|
| Cor, fonte, raio, tamanho | `orbit_apple_tokens.dart` |
| Ícones da interface | `orbit_icons.dart`, `tools/orbit_icons.json`; análise em [ICONOGRAPHY.md](ICONOGRAPHY.md) |
| Tema global | `OrbitApp.build` em `main.dart` |
| Enviar mensagem, geração local/demonstrativa e cancelamento | `_OrbitShellState._sendMessage`, `_stopGeneration` |
| Renomear, arquivar, restaurar, excluir | `_OrbitShellState._renameConversation` e vizinhos |
| Navegação e botão voltar | `_rememberCurrentScreen`, `_goBackOrHome`, `_handleSystemBack` |
| Login/registro, sessão e logout | `services/orbit_auth_service.dart`, `_OrbitAuthGate`, `_GoogleSignInScreen` |
| Adicionar/remover conector Google | `_googleServices`, `_connectGoogleService`, `_disconnectGoogle` |
| Campo de mensagem e anexos | `_Composer`, `_attachFiles` |
| Formato salvo no histórico | `models/conversation.dart` (+ chave de versão em `conversation_store.dart`) |
| Catálogo e instalação offline | `models/falcon_model.dart`, `services/local_models_controller.dart`, [documentação](../local-models.md) |
| Build/APK, assinatura, secrets | `.github/workflows/flutter.yml` |
| Ferramentas de documentação | `tools/` |
