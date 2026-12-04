# Arquitetura

Responsabilidade deste arquivo: **como** o app funciona e por quê. Para localizar arquivos, veja `PROJECT_MAP.md`.

## Visão geral

App Flutter em camadas, sem pacote de gerenciamento de estado: `setState` no shell e widgets stateless reutilizáveis. `lib/main.dart` guarda apenas o bootstrap; o app é montado em `lib/app.dart`.

```
main()                                  lib/main.dart        bootstrap, injeta store e serviço de auth
  └── OrbitApp                          lib/app.dart         MaterialApp + tema + escolha da rota inicial
        ├── OrbitAuthGate               lib/screens/        sessão Firebase × modo convidado (debug)
        │     ├── GoogleSignInScreen    lib/screens/        login/registro Google
        │     └── OrbitShell            lib/screens/        estado, navegação e ações
        │           ├── OrbitSidebar    lib/widgets/        conversas, busca e páginas
        │           ├── WorkspaceHeader lib/widgets/        cabeçalho do desktop
        │           ├── WelcomePanel | ConversationView     lib/screens/
        │           ├── OrbitComposer   lib/screens/widgets/
        │           ├── ConnectorsPage  lib/screens/
        │           └── ArchivePage     lib/screens/

theme/orbit_theme.dart          ThemeData a partir de OrbitAppleTokens
models/                         Conversation, ChatTurn, GoogleConnector, catálogo googleServices
navigation/                     OrbitDestination, NavigationSnapshot, ConversationAction
services/                       ConversationStore (SharedPreferences) e OrbitAuthService (Firebase)
widgets/                        componentes reutilizáveis (cartão, ícone de serviço, estados, loading)
```

## Estado

- O estado do shell fica em `_OrbitShellState` com `setState`: conversas, destino atual, conversa selecionada, anexos, geração em andamento, identidade e conectores autorizados.
- `OrbitAuthGate` observa `authStateChanges`; em debug/profile permite convidado, em release não há bypass.
- `OrbitApp` recebe `ConversationStore` e `OrbitAuthService` por injeção — testes rodam sem Firebase e com store em memória.
- Histórico próprio de navegação em `_navigationHistory` (`NavigationSnapshot`). `PopScope(canPop: false)` envia o voltar do sistema para `_handleSystemBack`, que fecha o drawer, limpa o foco (`FocusManager.instance.primaryFocus`), volta no histórico ou fecha o app.
- Layout responsivo: largura ≥ 900 usa barra lateral fixa (304 px) e `WorkspaceHeader`; abaixo disso, `Drawer` e `AppBar`.

## Conversas e persistência

- Modelos imutáveis (`Conversation`, `ChatTurn`) com `copyWith`, `toJson` e `fromJson` validando campos obrigatórios.
- `SharedPreferencesConversationStore` grava a lista como JSON, lê no máximo 100 conversas e **ignora itens corrompidos** sem descartar o restante.
- Convidados usam a chave legada `orbit.conversation-history.v1`; contas autenticadas usam `orbit.conversation-history.v1.user.<uid>`. Sem nuvem e sem migração automática do histórico antigo.
- Conversas com id `anon-` existem só em memória (`isAnonymousConversation`), filtradas antes de salvar e nas listas.
- `_saveHistory` compara os itens por referência e evita regravar JSON idêntico.
- Mudar o formato do JSON exige nova chave de versão ou migração.

## Geração de resposta (demonstrativa)

`_sendMessage` cria o turno, salva o histórico (exceto anônimo) e simula a resposta palavra por palavra. `_generationToken` cancela a geração em andamento (parar, nova geração ou sair da tela). Não há chamada de rede nem integração de IA.

## Login Google

- `createOrbitAuthService` inicializa o Firebase; `FirebaseOrbitAuthService` troca o ID token Google por credencial Firebase. O Firebase persiste a sessão e cria o usuário no primeiro login.
- `GoogleSignInClient.authenticate()` obtém a identidade sem pedir escopos de Gmail/Drive; esses escopos continuam exclusivos dos conectores.
- O login Google é suportado em Android, iOS e macOS. Sem configuração nativa, a tela informa o problema; Windows/Linux não autenticam nesta implementação.

## Conectores Google

- Catálogo em `models/google_service.dart` (`googleServices`), cada item com escopos somente leitura.
- `GoogleSignInClient` inicializa o plugin uma vez, reutiliza a conta e chama `authorizeScopes` por serviço.
- No Android exige `GOOGLE_SERVER_CLIENT_ID` via `--dart-define`, extraído no CI do `google-services.json` (client OAuth Web, `client_type: 3`).
- As autorizações ainda não alimentam o chat.

## Iconografia

- `OrbitIcons` em `orbit_icons.dart` centraliza `IconData` geradas de `tools/orbit_icons.json`. Luminous é a base; Google Symbols complementa arquivar, restaurar e o fallback de planilhas.
- Os subconjuntos TTF em `assets/fonts/` são registrados no pubspec e não dependem de rede.
- Proveniência, autorização e regeneração em [ICONOGRAPHY.md](ICONOGRAPHY.md).
- `OrbitServiceIcon` usa `SvgPicture.asset` para SVG e `Image.asset` para PNG local.

## Acessibilidade e movimento

`Semantics` com rótulos, `ExcludeSemantics` em ícones decorativos, layouts alternativos para texto grande (`usesLargeText`), `motionDuration` respeitando "reduzir movimento" e `separatorFor` respeitando alto contraste. Os widgets compartilhados (`OrbitLoadingIndicator`, `OrbitSurfaceCard`, `OrbitEmptyState`) já aplicam essas regras.

## CI e entrega

- `.github/workflows/ci.yml` — `verify`: `pub get`, `dart format --output=none --set-exit-if-changed`, `flutter analyze --no-fatal-infos`, `flutter test`. `android`: gera o runner com `flutter create`, ajusta `compileSdk` 36 (app e `file_picker`), aplica Google Services/assinatura quando há secrets e publica o APK como artifact. Roda em PR e push para `main`.
- `.github/workflows/release-apk.yml` — só em push para `main` ou manual: mesmo build e publica no Release `apk-latest` e no branch `release-apk`.
- `.github/workflows/ai-docs.yml` — `tools/check_docs.py` e `tools/gen_project_map.py --check`.
- Flutter fixado em `FLUTTER_VERSION` (env) para builds reproduzíveis.

## Pontos de atenção

- Flutter 3.50 marca `package:flutter/material.dart` como obsoleto em favor de `material_ui`; o app permanece em `package:flutter/material.dart` (compatível com a faixa de SDK suportada). Migrar exige adicionar `material_ui` ao pubspec e revalidar tema, tema de Cupertino e todos os testes.
- Dependências novas: `uses-material-design` continua necessário; `file_picker` 9+ e `firebase_*` 7+/5+ exigem migração e revalidação do passo de `compileSdk` no CI.

## Registro de decisões

Adicione aqui, em uma linha, mudanças arquiteturais relevantes (data, decisão, motivo).

- 2026-11: documentação para agentes criada em `docs/ai/`; `AGENTS.md` é a fonte única de instruções.
- 2026-11: login/registro com Firebase Authentication e Google; login obrigatório em release e modo convidado só em desenvolvimento, mantendo o histórico local separado por UID.
- 2026-11-16: seleção de Luminous/Google Symbols fornecidos e autorizados pelo responsável, convertida para TTFs mínimos e constantes `OrbitIcons`; mantém os ícones offline e evita incorporar os catálogos completos.
- 2026-12-04: `main.dart` dividido em `app.dart`, `theme/`, `navigation/`, `screens/` e `widgets/`; corrige os erros de compilação do Flutter 3.50 e reduz acoplamento da UI.
- 2026-12-04: CI separado em `ci` (validação e APK) e `release-apk` (publicação); `ci.yml` deixou de publicar releases a cada PR.
- 2026-12-04: cores do composer e da busca de conectores promovidas a tokens (`composer*`, `privacyHighlight`) com **os mesmos valores hexadecimais** do `main.dart` original; nenhuma cor de superfície foi remapeada para não perder contraste.
- 2026-12-04: GitHub Actions fixadas por SHA (checkout v7.0.1, upload-artifact v7.0.2, setup-python v7.1.0, flutter-action v2.23.0), todas em runtime Node.js 24; remove os avisos de Node 20 e evita quebras por troca de tag.
- 2026-12-04: `diagnostics.yml` mantido como ferramenta manual, agora com concorrência, publicação em branch único `ci-diagnostics` e relatório também como artifact.
