# Arquitetura

Responsabilidade deste arquivo: **como** o app funciona e por quê. Para localizar arquivos, veja `PROJECT_MAP.md`.

## Visão geral

App Flutter de camada única, sem pacote de gerenciamento de estado. A interface vive em `lib/main.dart`; modelos e persistência estão separados em `lib/models/` e `lib/services/`.

```
OrbitApp (tema escuro Material 3 + OrbitAppleTokens)
  └── _OrbitAuthGate                  (sessão Firebase ou modo convidado)
        ├── _GoogleSignInScreen        (login/registro ou continuar sem conta)
        └── OrbitShell / _OrbitShellState   (estado, navegação, ações)
        ├── OrbitSidebar               (conversas, páginas)
        ├── _Page.home        → _WelcomePanel | _ConversationView + _Composer
        ├── _Page.models      → _LocalModelsPage + LocalModelsController
        ├── _Page.connectors  → _ConnectorsPage
        └── _Page.archives    → _ArchivePage

ConversationStore (interface) ← SharedPreferencesConversationStore
```

## Estado

- O estado do shell fica em `_OrbitShellState` com `setState`: lista de conversas, página atual, conversa selecionada, anexos pendentes, estado de geração, identidade Firebase e conectores autorizados.
- `_OrbitAuthGate` observa `authStateChanges`. Se não houver sessão, oferece login Google ou **Continuar sem conta** em todos os modos de build.
- `OrbitApp` recebe `ConversationStore`, `OrbitAuthService` e `LocalModelsController` por injeção. Isso permite testar a interface sem Firebase e trocar a persistência.

## Navegação

- Sem `Navigator` de rotas: a página é o enum `_Page` (`home`, `models`, `connectors`, `archives`).
- Histórico próprio em `_navigationHistory` (`_NavigationSnapshot`). `PopScope` com `canPop: false` encaminha o botão voltar para `_handleSystemBack`, que fecha o drawer, tira o foco do campo, volta no histórico ou fecha o app.
- Layout responsivo: largura ≥ 900 usa barra lateral fixa (304 px) e `_WorkspaceHeader`; abaixo disso usa `Drawer` e `AppBar`.

## Conversas e persistência

- Modelos: `Conversation` e `ChatTurn` (imutáveis, `copyWith`, `toJson`/`fromJson` com validação).
- Persistência: `SharedPreferencesConversationStore` grava a lista inteira como JSON local, lendo no máximo 100 conversas. Convidados mantêm a chave legada `orbit.conversation-history.v1`; contas autenticadas usam uma chave com o UID, isolando o histórico por conta. Não há sincronização em nuvem nem migração automática do histórico legado.
- Chat anônimo: conversas com id iniciado em `anon-` ficam só em memória e são filtradas antes de salvar e nas listas.
- O campo opcional `localModelId` identifica turnos de IA local sem exigir migração de conversas antigas. Turnos com resposta vazia (geração interrompida) também são válidos. Não faça mudanças incompatíveis sem versão ou migração.

## Modelos locais e geração

- `FalconModel` fixa o catálogo Falcon3 3B/7B/10B Instruct 1.58bit com revisão, tamanho e SHA-256 de cada GGUF oficial I2_S. `LocalModelsController` administra a instalação e a seleção do dispositivo e serializa o uso do plugin. A seleção persiste em `SharedPreferences`, independentemente do UID.
- O plugin `orbit_local_models` (Android ARM64) baixa em fluxo e guarda `.download` e um checkpoint atômico `.download.state` (URL com revisão fixa, tamanho, SHA-256 e bytes sincronizados) no armazenamento privado sem backup. A listagem é local; um toque inicia a transferência ou retoma com `Range` e `Content-Range` estrito, sem reutilizar URLs temporárias do CDN.
- `ResumableModelInstall` revalida o I2_S completo, inclusive offline, e converte em `.prepare` pelo JNI. A saída incompleta é descartável; só após concluir se renomeia para o GGUF TQ1_0 final e se libera o original. O `llama.cpp` padrão não recebe diretamente o I2_S. Pesos não fazem parte do APK ou do repositório.
- `_sendMessage` salva o turno e envia texto e até quatro turnos locais recentes da mesma conversa ao motor via canal Flutter → Java → JNI. A thread de trabalho nativa usa CPU, contexto 1024, saída até 128 tokens e o template Falcon3 sem ferramentas. Prompt, histórico, tokens OAuth e anexos não são enviados a nenhum servidor.
- Cada envio gera só um turno do assistente. `falcon_chat.cpp` para ao amostrar um token de fim ou de troca de papel; `FalconReply` também reconhece marcadores em texto, inclusive quando divididos em vários tokens. Depois de uma resposta, `user` sozinho em uma linha é tratado como outro turno; palavras como `user_id` e texto em blocos de código não são cortados por essa regra. O trecho de outro turno não chega à UI nem ao histórico. Ao montar o contexto, descartamos continuidades de respostas antigas sem alterar as conversas salvas.
- A resposta é transmitida em bytes e decodificada como UTF-8 em fluxo. `_stopGeneration` invalida atualizações com `_generationToken` e aciona o cancelamento nativo. Erro com modelo selecionado não gera uma resposta demonstrativa no lugar. Quando não há modelo ativo, o fluxo demonstrativo permanece.
- Ver [modelos locais](../local-models.md) para requisitos do APK, limites e procedimento de validação.

## Login Google

- `createOrbitAuthService` inicializa Firebase; `FirebaseOrbitAuthService` troca o ID token Google por uma credencial Firebase (`signInWithCredential`). O Firebase persiste a sessão e cria o usuário no primeiro login; não existe uma tela de registro separada.
- `GoogleSignInClient.authenticate()` obtém a identidade sem pedir escopos de Gmail/Drive. Esses escopos continuam exclusivos dos conectores.
- **Continuar sem conta** abre o `OrbitShell` com o histórico de convidado, sem autenticar no Firebase. A opção continua disponível sem configuração do Google. É possível entrar depois pelo menu da conta.
- O login Google é suportado no Android, iOS e macOS. Sem configuração nativa Firebase, a tela informa o problema; na Web, no Windows e no Linux o login ainda não é suportado.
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

- `verify`: `pub get`, formatação, análise e testes Flutter; testa a retomada em Java no host e roda CTest do motor com um modelo sintético pequeno.
- `android` (depende de `verify`): instala SDK/NDK/CMake, gera runner com `flutter create`, aplica os ajustes de SDK, Google Services e assinatura e compila o APK. `tools/verify_android_apk.py` confere o aplicativo, a biblioteca ARM64, a ausência de pesos GGUF e a assinatura, e gera checksum e metadados públicos. O upload do artefato é obrigatório; só a `main` atualiza a Release `apk-latest` e a branch `release-apk`. Veja o [roteiro de manutenção](../../CONTRIBUTING.md).

## Pontos de atenção

- `main.dart` concentra a UI inteira (~100 KB). Alterações devem ser localizadas.
- Há cores soltas (`Color(0xFF...)`) em partes do composer e dos conectores, fora dos tokens. Não generalize sem pedido explícito.

## Registro de decisões

Adicione aqui, em uma linha, mudanças arquiteturais relevantes (data, decisão, motivo).

- 2026-11: documentação para agentes criada em `docs/ai/`; `AGENTS.md` é a fonte única de instruções.
- 2026-11: login/registro com Firebase Authentication e Google; sessões autenticadas com histórico local separado por UID.
- 2026-11-16: seleção de Luminous/Google Symbols fornecidos e autorizados pelo responsável, convertida para TTFs mínimos e constantes `OrbitIcons`; mantém os ícones offline e evita incorporar os catálogos completos.
- 2026-11-18: Falcon3 Instruct 1.58bit local via plugin Android, com conversão dos pesos oficiais e seleção no dispositivo. Mantém o chat demonstrativo quando nenhum modelo está ativo.
- 2026-11-18: acesso sem conta em qualquer build para permitir o uso do chat local sem Firebase; login Google e histórico por UID preservados.
- 2026-11-18: checkpoint persistente do download e promoção atômica da preparação para retomar a transferência ou refazer a conversão offline, sem migrar pesos já instalados.
