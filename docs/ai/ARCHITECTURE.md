# Arquitetura

Responsabilidade deste arquivo: **como** o app funciona e por quê. Para localizar arquivos, veja `PROJECT_MAP.md`.

## Visão geral

App Flutter de camada única, sem pacote de gerenciamento de estado. A interface vive em `lib/main.dart`; modelos e persistência estão separados em `lib/models/` e `lib/services/`.

```
OrbitApp (tema escuro Material 3 + OrbitAppleTokens)
  └── _OrbitAuthGate                  (sessão Firebase e modo convidado em desenvolvimento)
        ├── _GoogleSignInScreen        (login/registro)
        └── OrbitShell / _OrbitShellState   (estado, navegação, ações)
        ├── OrbitSidebar               (conversas, páginas)
        ├── _Page.home        → _WelcomePanel | _ConversationView + _Composer
        ├── _Page.connectors  → _ConnectorsPage
        └── _Page.archives    → _ArchivePage

ConversationStore (interface) ← SharedPreferencesConversationStore
```

## Estado

- O estado do shell fica em `_OrbitShellState` com `setState`: lista de conversas, página atual, conversa selecionada, anexos pendentes, estado de geração, identidade Firebase e conectores autorizados.
- `_OrbitAuthGate` observa `authStateChanges`; em debug/profile permite continuar como convidado. Em release não há bypass.
- `OrbitApp` recebe `ConversationStore` e `OrbitAuthService` por injeção. Isso permite testar a interface sem Firebase e trocar a persistência.

## Navegação

- Sem `Navigator` de rotas: a página é o enum `_Page` (`home`, `connectors`, `archives`).
- Histórico próprio em `_navigationHistory` (`_NavigationSnapshot`). `PopScope` com `canPop: false` encaminha o botão voltar para `_handleSystemBack`, que fecha o drawer, tira o foco do campo, volta no histórico ou fecha o app.
- Layout responsivo: largura ≥ 900 usa barra lateral fixa (304 px) e `_WorkspaceHeader`; abaixo disso usa `Drawer` e `AppBar`.
- O cabeçalho desktop e o rodapé do perfil na sidebar não têm separadores horizontais. A única divisão estrutural é a linha vertical entre sidebar fixa e conteúdo: tom neutro discreto e hairline de um pixel físico; alto contraste reforça cor e espessura via `OrbitAppleTokens.workspaceSeparatorFor` e `OrbitAppleTokens.workspaceSeparatorThicknessFor`. Ocultar a sidebar também remove essa linha.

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
- O login Google é suportado no Android, iOS e macOS. Sem configuração nativa Firebase, a tela informa o problema; Windows/Linux não podem autenticar nesta implementação.
- Sair encerra a sessão Firebase e a sessão do plugin Google. O histórico continua local e é separado pelo UID, sem sincronização.

## Conectores Google

- Lista fixa em `_googleServices`, cada item com `scopes` somente leitura.
- Fluxo: `GoogleSignInClient` inicializa o plugin uma vez, reutiliza a conta autenticada e chama `authorizeScopes` por serviço. Cada autorização é separada e somente leitura.
- Disponível em Android, iOS e macOS. No Android exige `GOOGLE_SERVER_CLIENT_ID` (via `--dart-define`), extraído pelo CI do `google-services.json` (client OAuth Web, `client_type: 3`).
- A autorização ainda não alimenta o chat.

## Iconografia

- `OrbitIcons` em `orbit_icons.dart` centraliza constantes `IconData` geradas de `tools/orbit_icons.json`. Luminous é a base e Google Symbols complementa arquivar, restaurar e o fallback de planilhas.
- Os dois subconjuntos TTF em `assets/fonts/` são registrados no pubspec. O app não lê as fontes do Drive nem depende de rede em runtime.
- Os nomes são estáticos e compatíveis com tree shaking em release. Símbolo do Orbit, marcas dos conectores, tipografia, tooltips e callbacks foram preservados.
- Proveniência, autorização e regeneração em [ICONOGRAPHY.md](ICONOGRAPHY.md).
- `_ServiceIcon` usa `SvgPicture.asset` para SVG e `Image.asset` para PNG local. Contatos usa a arte com degradê de novembro/2026; o fallback da fonte não substitui o logo oficial.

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
- 2026-11: login/registro com Firebase Authentication e Google; login obrigatório em release e modo convidado só em desenvolvimento, mantendo o histórico local separado por UID.
- 2026-11-16: seleção de Luminous/Google Symbols fornecidos e autorizados pelo responsável, convertida para TTFs mínimos e constantes `OrbitIcons`; mantém os ícones offline e evita incorporar os catálogos completos.
- 2026-11-16: removidos os separadores horizontais do cabeçalho desktop e do perfil; a divisão sidebar/conteúdo usa token próprio e hairline com reforço em alto contraste, reduzindo ruído visual sem alterar as divisórias de listas e menus.
