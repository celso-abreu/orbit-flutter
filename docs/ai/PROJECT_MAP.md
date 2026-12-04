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
│   ├── workflows/ci.yml              CI: verify (format, analyze, test) + APK Android
│   ├── workflows/release-apk.yml     publica o APK em Release e no branch release-apk
│   ├── workflows/ai-docs.yml         valida a documentação e o índice de símbolos
│   ├── workflows/diagnostics.yml     relatório de diagnóstico sob demanda
│   └── workflows/codemod.yml         temporário da auditoria (remover ao final)
├── docs/
│   ├── ai/                           documentação para agentes e análise de iconografia
│   └── apple-design-flutter/         guia de design Apple-like (SKILL.md + references/)
└── apps/orbit_flutter/
    ├── pubspec.yaml                  dependências, assets e fontes
    ├── analysis_options.yaml         flutter_lints + avoid_print + prefer_const_*
    ├── THIRD_PARTY_NOTICES.md        créditos dos assets e autorização das fontes de ícones
    ├── assets/google_2026/           SVGs/PNG dos conectores Google
    ├── assets/fonts/                 subconjuntos TTF de Luminous e Google Symbols
    ├── lib/
    │   ├── main.dart                 bootstrap: cria o serviço de auth e roda o app
    │   ├── app.dart                  OrbitApp (MaterialApp, tema, gate de login)
    │   ├── orbit_apple_tokens.dart   tokens visuais (cores, tipografia, medidas)
    │   ├── orbit_icons.dart          constantes geradas dos ícones locais
    │   ├── theme/orbit_theme.dart    ThemeData montado a partir dos tokens
    │   ├── navigation/
    │   │   ├── orbit_destination.dart     destinos, títulos e NavigationSnapshot
    │   │   └── conversation_action.dart   ações de conversa (rename/archive/…)
    │   ├── models/
    │   │   ├── conversation.dart          Conversation, ChatTurn e JSON
    │   │   ├── google_connector.dart      modelo de um conector
    │   │   └── google_service.dart        catálogo googleServices
    │   ├── services/
    │   │   ├── conversation_store.dart    persistência local por UID
    │   │   └── orbit_auth_service.dart    Firebase Auth + Google Sign-In
    │   ├── screens/
    │   │   ├── orbit_auth_gate.dart       escolha entre login e workspace
    │   │   ├── google_sign_in_screen.dart login/registro Google
    │   │   ├── orbit_shell.dart           estado, navegação e ações do workspace
    │   │   ├── welcome_panel.dart         tela inicial do chat
    │   │   ├── conversation_view.dart     turnos da conversa
    │   │   ├── connectors_page.dart       catálogo e filtros de conectores
    │   │   ├── archive_page.dart          conversas arquivadas
    │   │   └── widgets/composer.dart      campo de mensagem e anexos
    │   └── widgets/                       componentes reutilizáveis (sidebar, header,
    │                                      cartão, ícone de serviço, loading, estados)
    └── test/
        ├── auth_gate_test.dart              login, configuração e modo convidado
        ├── conversation_test.dart           (de)serialização e títulos
        ├── conversation_store_test.dart     isolamento por UID, corrupção e limite
        ├── widget_test.dart                 testes de widget da interface
        ├── orbit_icons_test.dart            fontes locais e integração dos ícones
        └── google_connector_icons_test.dart carregamento das imagens dos conectores
```

Não versionados (gerados no CI ou localmente): `apps/orbit_flutter/android/`, `.ci_scaffold/`, `build/`, `.dart_tool/`.

## Componentes do app

Para os números de linha de cada símbolo: `python3 tools/gen_project_map.py --stdout`.

| Área | Símbolos |
|---|---|
| Entrada e raiz | `main`, `OrbitApp` |
| Autenticação | `OrbitAuthGate`, `GoogleSignInScreen`, `OrbitAuthLoadingScreen`, `OrbitAuthMessage`, `OrbitAccountMenu` |
| Login/registro Firebase | `OrbitAuthService`, `FirebaseOrbitAuthService`, `GoogleSignInClient`, `OrbitAuthUser` em `services/orbit_auth_service.dart` |
| Dados dos conectores | `googleServices`, `GoogleConnector` em `models/google_service.dart` |
| Estado e navegação | `OrbitShell`, `_OrbitShellState`, `OrbitDestination`, `NavigationSnapshot`, `ConversationAction` |
| Barra lateral | `OrbitSidebar`, `OrbitSidebarNavButton`, `OrbitConversationRow`, `OrbitSidebarDragHandle` |
| Cabeçalho desktop | `WorkspaceHeader` |
| Conversa | `WelcomePanel`, `ConversationView`, `OrbitComposer`, `ComposerAddMenuItem` |
| Conectores | `ConnectorsPage`, `ConnectorSection`, `ConnectorServiceRow`, `ConnectorActionButton`, `ConnectedAccountCard`, `ConnectorFilter` |
| Arquivadas | `ArchivePage`, `ArchiveConversationRow`, `ArchiveConversationDetails`, `ArchiveEmptyState` |
| Comum | `OrbitPageIntro`, `OrbitScreenScaffold`, `OrbitSurfaceCard`, `OrbitEmptyState`, `OrbitServiceIcon`, `OrbitLoadingIndicator`, `buildOrbitTheme` |

## Onde mexer

| Tarefa | Arquivo / símbolo |
|---|---|
| Cor, fonte, raio, tamanho | `orbit_apple_tokens.dart` |
| Ícones da interface | `orbit_icons.dart`, `tools/orbit_icons.json`; análise em [ICONOGRAPHY.md](ICONOGRAPHY.md) |
| Tema global | `theme/orbit_theme.dart` |
| Enviar mensagem, resposta demonstrativa, parar geração | `_OrbitShellState._sendMessage`, `_stopGeneration` |
| Renomear, arquivar, restaurar, excluir | `_OrbitShellState._renameConversation` e vizinhos |
| Navegação e botão voltar | `navigation/orbit_destination.dart`, `_rememberCurrentScreen`, `_goBackOrHome`, `_handleSystemBack` |
| Login/registro, sessão e logout | `services/orbit_auth_service.dart`, `OrbitAuthGate`, `GoogleSignInScreen` |
| Adicionar/remover conector Google | `models/google_service.dart`, `_connectGoogleService`, `_disconnectGoogle` |
| Campo de mensagem e anexos | `OrbitComposer`, `_attachFiles` |
| Formato salvo no histórico | `models/conversation.dart` (+ chave de versão em `conversation_store.dart`) |
| Build/APK e validação | `.github/workflows/ci.yml`; assinatura/secrets no mesmo arquivo |
| Ferramentas de documentação | `tools/` |
