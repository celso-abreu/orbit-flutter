# Arquitetura

Responsabilidade deste arquivo: **como** o app funciona e por quê. Para localizar arquivos, veja `PROJECT_MAP.md`.

## Visão geral

App Flutter de camada única, sem pacote de gerenciamento de estado. O estado e a navegação vivem em `lib/main.dart`; a interface está migrando, uma tela por vez, para `lib/ui/` (tema, componentes e telas). Modelos e persistência estão separados em `lib/models/` e `lib/services/`.

```
OrbitApp (buildOrbitTheme: Material 3 + OrbitColors/OrbitType; OrbitAppleTokens é ponte legada)
  └── _OrbitAuthGate                  (sessão Firebase e modo convidado em desenvolvimento)
        ├── OrbitSignInScreen          (login/registro; lib/ui/screens/auth)
        ├── OrbitAuthLoadingScreen     (verificando sessão)
        └── OrbitShell / _OrbitShellState   (estado, navegação, ações)
        ├── OrbitSidebar / OrbitRail   (destinos, Recentes por período, conta)
        ├── OrbitPage.home        → OrbitWelcome | OrbitConversationView + OrbitComposer
        ├── OrbitPage.connectors  → OrbitConnectorsPage
        └── OrbitPage.archives    → OrbitArchivePage

ConversationStore (interface) ← SharedPreferencesConversationStore
```

## Estado

- O estado do shell fica em `_OrbitShellState` com `setState`: lista de conversas, página atual, conversa selecionada, anexos pendentes, estado de geração, identidade Firebase e conectores autorizados.
- `_OrbitAuthGate` observa `authStateChanges`; em debug/profile permite continuar como convidado. Em release não há bypass.
- `OrbitApp` recebe `ConversationStore` e `OrbitAuthService` por injeção. Isso permite testar a interface sem Firebase e trocar a persistência.

## Navegação

- Sem `Navigator` de rotas: a página é o enum `OrbitPage` (`lib/ui/navigation/orbit_page.dart`: `home`, `connectors`, `archives`).
- Histórico próprio em `_navigationHistory` (`_NavigationSnapshot`). `PopScope` com `canPop: false` encaminha o botão voltar para `_handleSystemBack`, que fecha o drawer, tira o foco do campo, volta no histórico ou fecha o app.
- Layout responsivo (window size classes do M3, `OrbitBreakpoints`): < 600 (compact) usa `AppBar` + `Drawer` com `OrbitSidebar`; 600–839 (medium) usa `OrbitRail` (80 dp) + `_WorkspaceHeader`, e o menu do rail abre a mesma barra como gaveta; ≥ 840 (expanded) usa a barra fixa (304 dp), que recolhe para o rail.
- A conta fica só no rodapé da barra lateral ou na base do rail (`OrbitAccountMenu`, Key `account-menu`).

## Sistema de design (`lib/ui/`)

- `lib/ui/theme/`: `OrbitColors` (`ThemeExtension`, papéis por função; só `dark` por enquanto), `OrbitType` (Instrument Sans + JetBrains Mono empacotadas em `assets/fonts`), `OrbitSpace`, `OrbitRadius`, `OrbitSize`, `OrbitBreakpoints`, `OrbitMotion` (respeita "reduzir movimento") e `buildOrbitTheme()`.
- `lib/ui/components/`: `OrbitMark`/`OrbitActivity` (marca e indicador único de atividade), `OrbitComposer` + `OrbitSendButton`, `OrbitUserMessage`/`OrbitAssistantMessage`, `OrbitStarterList`, `OrbitReadout`, `OrbitAnonymousBanner`, `OrbitAnonymousToggle`.
- `lib/ui/components/` (6b): `OrbitListRow`/`OrbitListGroup`/`OrbitSectionLabel`/`OrbitEmptyState` (padrão único de lista), `OrbitAccountMenu`, `groupByRecency` e `orbitShortDate`.
- `lib/ui/screens/home/`: `OrbitWelcome` e `OrbitConversationView` (rolagem automática que respeita a leitura). Recebem dados e callbacks; o estado continua no shell.
- `lib/ui/screens/shell/`: `OrbitSidebar` e `OrbitRail`. `lib/ui/screens/connectors/`: `OrbitConnectorsPage`. `lib/ui/screens/archive/`: `OrbitArchivePage` (prévia somente leitura em bottom sheet).
- Capturas para revisão: `test/screenshots/` (só roda com `--dart-define=ORBIT_SCREENSHOTS=true`).

## Conversas e persistência

- Modelos: `Conversation` e `ChatTurn` (imutáveis, `copyWith`, `toJson`/`fromJson` com validação).
- Persistência: `SharedPreferencesConversationStore` grava a lista inteira como JSON local, lendo no máximo 100 conversas. Convidados mantêm a chave legada `orbit.conversation-history.v1`; contas autenticadas usam uma chave com o UID, isolando o histórico por conta. Não há sincronização em nuvem nem migração automática do histórico legado.
- Chat anônimo: conversas com id iniciado em `anon-` ficam só em memória e são filtradas antes de salvar e nas listas.
- Mudar o formato do JSON exige nova chave de versão ou migração, para não quebrar históricos existentes.

## Geração de resposta (demonstrativa)

`_sendMessage` cria o turno, salva o histórico e simula uma resposta palavra por palavra. `_generationToken` cancela a geração em andamento (parar ou nova geração). Não há chamada de rede nem integração de IA.

## Login Google

- `createOrbitAuthService` inicializa Firebase; `FirebaseOrbitAuthService` troca o ID token Google por uma credencial Firebase (`signInWithCredential`). O Firebase persiste a sessão e cria o usuário no primeiro login; não existe uma tela de registro separada.
- `GoogleSignInClient.authenticate()` obtém a identidade sem pedir escopos de Gmail/Drive. Esses escopos continuam exclusivos dos conectores.
- `_OrbitAuthGate` exige sessão em release; debug/profile oferecem o caminho de convidado. A falha de configuração não abre acesso em release.
- O login Google é suportado no Android, iOS e macOS. Sem configuração nativa Firebase, a tela mostra uma frase simples (`orbitSignInUnavailableMessage`); o motivo técnico aparece só fora do modo release, como detalhe de desenvolvimento. Windows/Linux não podem autenticar nesta implementação.
- Erros de login nunca mostram texto do SDK: `firebaseAuthErrorMessage(code)`, `googleSignInErrorMessage` e `orbitSignInErrorMessage` devolvem frases em PT-BR e mandam o detalhe para `debugPrint`. Cancelar não é erro.
- Sair encerra a sessão Firebase e a sessão do plugin Google. O histórico continua local e é separado pelo UID, sem sincronização.

## Conectores Google

- Lista fixa em `googleConnectors` (`lib/models/google_connector.dart`), cada item com `scopes` somente leitura.
- Erros chegam à pessoa em linguagem simples (snackbar); o detalhe técnico vai só para `debugPrint`.
- Fluxo: `GoogleSignInClient` inicializa o plugin uma vez, reutiliza a conta autenticada e chama `authorizeScopes` por serviço. Cada autorização é separada e somente leitura.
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
- Os conectores autorizados (`_connectedGoogleServices`) ficam só em memória: somem ao reiniciar o app.

## Registro de decisões

Adicione aqui, em uma linha, mudanças arquiteturais relevantes (data, decisão, motivo).

- 2026-11: documentação para agentes criada em `docs/ai/`; `AGENTS.md` é a fonte única de instruções.
- 2026-11: login/registro com Firebase Authentication e Google; login obrigatório em release e modo convidado só em desenvolvimento, mantendo o histórico local separado por UID.
- 2026-11: CI voltou a compilar no Flutter 3.50 (`Semantics` deixou de ser `const`; `GoogleSignInException` usa `description`). Erros do Google Sign-In passam por `googleSignInErrorMessage`; cancelar o fluxo não gera aviso.
- 2026-11: redesign com identidade própria (direção "Órbita Privada", em `docs/design/`). A UI migra de forma incremental para lib/ui (theme, components, screens); `OrbitAppleTokens` vira legado.
- 2026-11: Etapa 6 do redesign: tema, componentes e Início/Conversa em lib/ui; composer editável durante a geração, indicador de carregamento único, rolagem automática, aviso anônimo persistente (substitui o snackbar); microfone, câmera e galeria ocultos até existirem; breakpoint desktop passa de 900 para 840.
- 2026-11: Etapa 7: login em lib/ui (`OrbitSignInScreen`, `OrbitAuthLoadingScreen`) com a marca orbital e o botão do Google na variante neutra das diretrizes de marca; mensagens de erro do Firebase/Google viram frases simples e o detalhe técnico vai para o log.
- 2026-11: Etapa 6b: barra lateral, rail (600–839 e desktop recolhido), Conectores e Arquivadas em lib/ui com `OrbitListRow`; `OrbitPage` e `googleConnectors` saem de main.dart; conta só na barra/rail; Arquivar com Desfazer e Restaurar sem sair de Arquivadas; borda do composer em repouso passa a `lineStrong` (3,80:1).
