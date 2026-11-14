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
│   └── check_docs.py                 valida links, caminhos e símbolos da documentação
├── .github/
│   ├── copilot-instructions.md       ponteiro para o Copilot
│   └── workflows/flutter.yml         CI: verify (format, analyze, test) + APK Android + releases
├── docs/
│   ├── ai/                           documentação para agentes (este diretório)
│   └── apple-design-flutter/         guia de design Apple-like (SKILL.md + references/)
└── apps/orbit_flutter/
    ├── pubspec.yaml                  dependências e assets
    ├── analysis_options.yaml         flutter_lints + avoid_print + prefer_const_*
    ├── THIRD_PARTY_NOTICES.md        créditos dos ícones SVG e licenças das fontes
    ├── assets/google_2026/           SVGs dos conectores Google
    ├── assets/fonts/                 Instrument Sans e JetBrains Mono (OFL)
    ├── lib/
    │   ├── main.dart                 app: autenticação, shell (estado/navegação) e telas legadas
    │   ├── orbit_apple_tokens.dart   tokens legados (ponte para telas não migradas)
    │   ├── ui/theme/                 OrbitColors, OrbitType, tokens e buildOrbitTheme
    │   ├── ui/components/            composer, mensagens, marca, status, pontos de partida
    │   ├── ui/screens/home/          Início (OrbitWelcome) e Conversa (OrbitConversationView)
    │   ├── ui/screens/auth/          login (OrbitSignInScreen) e verificação de sessão
    │   ├── models/conversation.dart  Conversation, ChatTurn e JSON
    │   └── services/
    │       ├── conversation_store.dart  persistência local por UID
    │       └── orbit_auth_service.dart  Firebase Auth + Google Sign-In
    └── test/
        ├── auth_gate_test.dart              login, configuração e modo convidado
        ├── conversation_store_test.dart      isolamento local por UID
        ├── widget_test.dart                  testes de widget da interface
        ├── screenshots/                      capturas de design (só com ORBIT_SCREENSHOTS)
        └── google_connector_icons_test.dart  carregamento dos SVGs
```

Não versionados (gerados no CI ou localmente): `apps/orbit_flutter/android/`, `.ci_scaffold/`, `build/`, `.dart_tool/`.

## Componentes de `lib/main.dart`

Para os números de linha de cada símbolo: `python3 tools/gen_project_map.py --stdout`.

| Área | Símbolos |
|---|---|
| Entrada, tema e autenticação | `main`, `OrbitApp`, `_OrbitAuthGate`; tela de login `OrbitSignInScreen` e `OrbitAuthLoadingScreen` em `lib/ui/screens/auth/` |
| Login/registro Firebase | `OrbitAuthService`, `FirebaseOrbitAuthService`, `GoogleSignInClient`, `OrbitAuthUser` em `services/orbit_auth_service.dart` |
| Dados dos conectores | `googleConnectors`, `GoogleConnector` em `models/google_connector.dart` |
| Estado e navegação | `OrbitShell`, `_OrbitShellState`, `_NavigationSnapshot`; `OrbitPage` em `lib/ui/navigation/` |
| Barra lateral e rail | em `lib/ui/screens/shell/`: `OrbitSidebar`, `OrbitRail`; conta: `OrbitAccountMenu`; no shell: `_SidebarDragArea` |
| Cabeçalho tablet/desktop | `_WorkspaceHeader` |
| Conversa | em `lib/ui`: `OrbitWelcome`, `OrbitConversationView`, `OrbitComposer`; no shell: `_applyStarter`, `_toggleAnonymous` |
| Conectores | `OrbitConnectorsPage` em `lib/ui/screens/connectors/`; no shell: `_connectGoogleService` |
| Arquivadas | `OrbitArchivePage` em `lib/ui/screens/archive/`; no shell: `_restoreConversation`, `_restoreAndOpen` |
| Listas | `OrbitListRow`, `OrbitListGroup`, `groupByRecency` em `lib/ui/components/` |

## Onde mexer

| Tarefa | Arquivo / símbolo |
|---|---|
| Cor, fonte, raio, tamanho | `OrbitColors`, `OrbitType`, `OrbitSpace` em `lib/ui/theme/` (legado: `orbit_apple_tokens.dart`) |
| Tema global | `buildOrbitTheme` em `lib/ui/theme/orbit_theme.dart` |
| Enviar mensagem, resposta demonstrativa, parar geração | `_OrbitShellState._sendMessage`, `_stopGeneration` |
| Renomear, arquivar, restaurar, excluir | `_OrbitShellState._renameConversation` e vizinhos |
| Navegação e botão voltar | `_rememberCurrentScreen`, `_goBackOrHome`, `_handleSystemBack` |
| Login/registro, sessão e logout | `services/orbit_auth_service.dart`, `_OrbitAuthGate`, `OrbitSignInScreen` |
| Adicionar/remover conector Google | `googleConnectors`, `_connectGoogleService`, `_disconnectGoogle` |
| Campo de mensagem e anexos | `OrbitComposer`, `_attachFiles` |
| Formato salvo no histórico | `models/conversation.dart` (+ chave de versão em `conversation_store.dart`) |
| Build/APK, assinatura, secrets | `.github/workflows/flutter.yml` |
| Ferramentas de documentação | `tools/` |
