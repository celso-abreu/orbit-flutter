# Arquitetura

Responsabilidade deste arquivo: **como** o app funciona e por quê. Para localizar arquivos, veja `PROJECT_MAP.md`.

## Visão geral

App Flutter de camada única, sem pacote de gerenciamento de estado. A interface vive em `lib/main.dart`; modelos e persistência estão separados em `lib/models/` e `lib/services/`.

```
OrbitApp (tema escuro Material 3 + OrbitAppleTokens)
  └── OrbitShell / _OrbitShellState   (estado, navegação, ações)
        ├── OrbitSidebar               (conversas, páginas)
        ├── _Page.home        → _WelcomePanel | _ConversationView + _Composer
        ├── _Page.connectors  → _ConnectorsPage
        └── _Page.archives    → _ArchivePage

ConversationStore (interface) ← SharedPreferencesConversationStore
```

## Estado

- Todo o estado de tela fica em `_OrbitShellState` com `setState`: lista de conversas, página atual, conversa selecionada, anexos pendentes, estado de geração, conta Google e conectores autorizados.
- `OrbitApp` recebe um `ConversationStore` por injeção. Isso permite trocar a persistência em testes.

## Navegação

- Sem `Navigator` de rotas: a página é o enum `_Page` (`home`, `connectors`, `archives`).
- Histórico próprio em `_navigationHistory` (`_NavigationSnapshot`). `PopScope` com `canPop: false` encaminha o botão voltar para `_handleSystemBack`, que fecha o drawer, tira o foco do campo, volta no histórico ou fecha o app.
- Layout responsivo: largura ≥ 900 usa barra lateral fixa (304 px) e `_WorkspaceHeader`; abaixo disso usa `Drawer` e `AppBar`.

## Conversas e persistência

- Modelos: `Conversation` e `ChatTurn` (imutáveis, `copyWith`, `toJson`/`fromJson` com validação).
- Persistência: `SharedPreferencesConversationStore` grava a lista inteira como JSON na chave `orbit.conversation-history.v1`. Ao carregar, lê no máximo 100 conversas.
- Chat anônimo: conversas com id iniciado em `anon-` ficam só em memória e são filtradas antes de salvar e nas listas.
- Mudar o formato do JSON exige nova chave de versão ou migração, para não quebrar históricos existentes.

## Geração de resposta (demonstrativa)

`_sendMessage` cria o turno, salva o histórico e simula uma resposta palavra por palavra. `_generationToken` cancela a geração em andamento (parar ou nova geração). Não há chamada de rede nem integração de IA.

## Conectores Google

- Lista fixa em `_googleServices`, cada item com `scopes` somente leitura.
- Fluxo: `GoogleSignIn.instance.initialize` → `authenticate` → `authorizeScopes`. Cada serviço é autorizado separadamente; a conta é reutilizada.
- Disponível em Android, iOS e macOS. No Android exige `GOOGLE_SERVER_CLIENT_ID` (via `--dart-define`), extraído pelo CI do `google-services.json` (client OAuth Web, `client_type: 3`).
- A autorização ainda não alimenta o chat.

## Acessibilidade e movimento

Padrões repetidos nos widgets: `Semantics` com rótulos, `ExcludeSemantics` em ícones decorativos, layouts alternativos para texto grande (`usesLargeText`), `motionDuration` respeita "reduzir movimento" e `separatorFor` respeita alto contraste.

## CI e entrega

`.github/workflows/flutter.yml`:

- `verify`: `pub get`, `dart format lib test`, `flutter analyze --no-fatal-infos`, `flutter test`.
- `android` (depende de `verify`): gera runner com `flutter create`, ajusta `compileSdk` para 36 (app e `file_picker`), aplica Google Services e assinatura se houver secrets, compila o APK e publica em artifact, Release `apk-latest` e branch `release-apk`.

## Pontos de atenção

- `main.dart` concentra a UI inteira (~100 KB). Alterações devem ser localizadas.
- Há cores soltas (`Color(0xFF...)`) em partes do composer e dos conectores, fora dos tokens. Não generalize sem pedido explícito.

## Registro de decisões

Adicione aqui, em uma linha, mudanças arquiteturais relevantes (data, decisão, motivo).

- 2026-11: documentação para agentes criada em `docs/ai/`; `AGENTS.md` é a fonte única de instruções.
