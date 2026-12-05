# Arquitetura

Responsabilidade deste arquivo: **como** o app funciona e por quê. Para localizar arquivos, veja `PROJECT_MAP.md`.

## Visão geral

App Flutter em camadas, sem pacote de gerenciamento de estado: `setState` no shell e widgets stateless reutilizáveis. `lib/main.dart` guarda apenas o bootstrap; o app é montado em `lib/app.dart`.

```
main()                                  lib/main.dart        bootstrap, injeta store e modelo
  └── OrbitApp                          lib/app.dart         MaterialApp + tema (abre direto no workspace)
        └── OrbitShell                  lib/screens/        estado, navegação e ações
              ├── OrbitSidebar          lib/widgets/        marca + atalhos, conversas, páginas
              ├── WorkspaceHeader       lib/widgets/        cabeçalho do desktop
              ├── WelcomePanel | ConversationView     lib/screens/
              ├── OrbitComposer         lib/screens/widgets/
              ├── ModelsPage            lib/screens/        catálogo GGUF, downloads e seleção
              ├── ModelsPage            lib/screens/        catálogo GGUF, downloads e seleção
              ├── ConnectorsPage        lib/screens/
              └── ArchivePage           lib/screens/

theme/orbit_theme.dart          ThemeData a partir de OrbitAppleTokens
models/                         Conversation, ChatTurn, GoogleConnector, catálogo googleServices
navigation/                     OrbitDestination, NavigationSnapshot, ConversationAction
services/                       ConversationStore (SharedPreferences) e OrbitAuthService (Firebase)
widgets/                        componentes reutilizáveis (cartão, ícone de serviço, estados, loading)
```

## Estado

- O estado do shell fica em `_OrbitShellState` com `setState`: conversas, destino atual, conversa selecionada, anexos, geração em andamento, modelo escolhido e conectores autorizados.
- `OrbitApp` recebe `ConversationStore`, `OrbitAuthService` (opcional) e `ModelSettingsStore` (opcional) por injeção. O serviço Google alimenta apenas os conectores: não existe tela de login nem gate de sessão — o app abre direto no workspace.
- Histórico próprio de navegação em `_navigationHistory` (`NavigationSnapshot`). `PopScope(canPop: false)` envia o voltar do sistema para `_handleSystemBack`, que fecha o drawer, limpa o foco (`FocusManager.instance.primaryFocus`), volta no histórico ou fecha o app.
- Layout responsivo: largura ≥ 900 usa barra lateral fixa (304 px) e `WorkspaceHeader`; abaixo disso, `Drawer` e `AppBar`.
- Destinos em `OrbitDestination` (`home`, `models`, `connectors`, `archives`); `models` exibe 'Modelos de IA' no cabeçalho.

## Conversas e persistência

- Modelos imutáveis (`Conversation`, `ChatTurn`) com `copyWith`, `toJson` e `fromJson` validando campos obrigatórios.
- `SharedPreferencesConversationStore` grava a lista como JSON, lê no máximo 100 conversas e **ignora itens corrompidos** sem descartar o restante.
- Sem login, o histórico usa a chave legada `orbit.conversation-history.v1`. Sem nuvem e sem migração automática do histórico antigo.
- Conversas com id `anon-` existem só em memória (`isAnonymousConversation`), filtradas antes de salvar e nas listas.
- `_saveHistory` compara os itens por referência e evita regravar JSON idêntico.
- Mudar o formato do JSON exige nova chave de versão ou migração.
- Favoritos: `Conversation.isFavorite` persiste no JSON (histórico antigo carrega como `false`). O menu de ações da conversa ganha a estrela; `ChatTurn.failed` marca respostas que podem ser geradas de novo.

## Geração de resposta (local)

- Com o modelo escolhido **baixado**, `_sendMessage` carrega o GGUF no aparelho e gera a resposta em streaming: `LocalInferenceService` (`services/local_inference.dart`) mantém um único modelo carregado por vez (llama.cpp via `llm_llamacpp`, inferência em isolate, contexto de 2048 tokens, CPU) e troca descarregando o anterior quando o usuário seleciona outro modelo.
- O histórico enviado ao modelo vem de `buildInferenceHistory`: prompt de sistema em português + até 8 trocas anteriores + a pergunta atual.
- Não há modo demonstração: o composer (texto e upload) funciona sempre; sem o GGUF no aparelho, enviar mostra 'O chat precisa de um modelo no aparelho.' com ação para a tela Modelos. Com anexos (câmera, galeria ou arquivos via `image_picker`/`file_picker`), a inferência roda apenas com o texto — o modelo local não lê imagens.
- Falha de carregamento é classificada em `services/local_inference.dart` (`describeLoadError`): arquitetura não suportada pede outro modelo; falta de memória sugere fechar apps ou modelo menor; `key not found in model`/`missing tensor` viram 'incompatível com o motor de inferência' (o arquivo permanece); backend ausente no aparelho tem mensagem própria; só `InferenceException.corruptFile` faz o app apagar o GGUF e orientar novo download — e isso só acontece com prova concreta: a inspeção própria da mágica `GGUF` antes de carregar (em `services/gguf_file.dart`) ou indícios explícitos (`magic`/`corrupt`/`truncat`/`failed to read tensor`/`tensor data`). O caminho do arquivo (que termina em `.gguf`) é removido do texto antes das comparações: antes, qualquer erro do llama.cpp que citasse o caminho virava 'arquivo corrompido' e apagava um GGUF válido.
- Backends de execução: no Android o `llm_llamacpp` carrega os backends como `.so` separados (`GGML_BACKEND_DL=ON`) e a inicialização dele pode terminar silenciosamente com zero backends (o fallback SELinux devolve `true` sem validar e uma flag estática impede novas tentativas) — todo carregamento falha com 'no backends are loaded'. Antes de cada carga, `services/llama_backend.dart` (`ensureExecutionBackends`) inspeciona `ggml_backend_reg_count` via FFI e, quando está em zero, tenta registrar os backends à mão (`ggml_backend_load` em cada `libggml-*.so` dos candidatos a diretório nativo, descobertos por `/proc/self/maps` e pelo caminho do APK); se continuar em zero, o erro traz o relatório curto do que foi tentado.
- Compatibilidade do catálogo auditada contra o llama.cpp que o `llm_llamacpp` 0.7.0 embute (submodule do repositório ggml-org/llama.cpp, commit 25ae3a9b33): `general.architecture` de cada GGUF do catálogo está na tabela de arquiteturas — `qwen35` (Qwen3.5 0.8B/4B), `lfm2` (LFM2.5 1.2B), `llama` (Llama 3.2 1B/3B), `qwen3`, `qwen2`, `smollm3`, `phi3`, `gemma3` e `gemma4`. No POCO X7 (Dimensity 7300-Ultra, Mali) o APK roda CPU-only (`LLM_LLAMACPP_ANDROID_VULKAN=0`), arm64-v8a, contexto de 2048 tokens.
- `_generationToken` cancela a geração em andamento (parar ou nova geração); tokens que chegam após o cancelamento são ignorados.

## Modelos locais

- `ModelDownloadManager` em `services/model_downloads.dart` baixa o arquivo direto do Hugging Face com `dart:io` (sem dependência HTTP extra), gravando em `<documentos do app>/models/<arquivo>.gguf` via `path_provider`.
- O download grava num `.part` e retoma com o cabeçalho `Range` quando a conexão cai, o app é fechado ou o usuário cancela; parcial obsoleto (416) recomeça do zero.
- Antes de concluir, o arquivo é validado: o tamanho recebido precisa bater com o `Content-Length` anunciado e os bytes mágicos `GGUF` são verificados (`services/gguf_file.dart`, `hasGgufMagicFile`); conteúdo inválido é descartado e vira estado de erro com nova tentativa.
- O cartão do modelo observa o estado com `ValueListenableBuilder`: botão **Baixar**, barra de progresso com velocidade, erro com nova tentativa e remoção do arquivo. `prefetch` marca como concluídos os modelos já baixados.
- `ModelsPage` (`lib/screens/models_page.dart`) lista o catálogo em três níveis (`ModelTier`), com o modelo escolhido persistido por `ModelSettingsStore`.
- O APK de release precisa da permissão `INTERNET`: o runner gerado pelo `flutter create` só a declara nos manifests de debug/profile, então o workflow a insere no manifest de release.

## Identidade Google (sem login)

- A tela de login foi removida em 2026-12: o app abre direto no workspace, sem sessão obrigatória e sem modo convidado.
- `createOrbitAuthService` continua existindo porque os conectores precisam do `GoogleSignInClient`; com Firebase configurado ele devolve `FirebaseOrbitAuthService`, sem configuração devolve `UnavailableOrbitAuthService`.
- `GoogleSignInClient.authenticate()` obtém a identidade só quando um conector é conectado, sem pedir escopos de Gmail/Drive antes da hora.
- Os métodos `signInWithGoogle`/`signOut` do serviço existem mas nenhum widget os chama; o Firebase Auth não é exigido em runtime para abrir o app.
- O Google Sign-In é suportado no Android, iOS e macOS; Windows/Linux informam a indisponibilidade ao tentar conectar um serviço.

## Downloads de modelos GGUF

- `ModelDownloadManager` em `services/model_downloads.dart` baixa o arquivo direto do Hugging Face com `dart:io` (sem dependência HTTP extra), gravando em `<documentos do app>/models/<arquivo>.gguf` via `path_provider`.
- O download grava num `.part` e retoma com o cabeçalho `Range` quando a conexão cai, o app é fechado ou o usuário cancela; parcial obsoleto (416) recomeça do zero.
- Antes de concluir, o arquivo é validado: o tamanho recebido precisa bater com o `Content-Length` anunciado (transferência cortada vira erro mantendo o `.part` para retomada via `Range`, nunca um 'concluído' truncado) e os bytes mágicos `GGUF` são verificados (`services/gguf_file.dart`, `hasGgufMagicFile`); conteúdo inválido (página de erro) é descartado e vira estado de erro com nova tentativa.
- O cartão do modelo observa o estado com `ValueListenableBuilder`: botão **Baixar**, barra de progresso com velocidade, erro com nova tentativa e remoção do arquivo. `prefetch` marca como concluídos os modelos já baixados.
- O APK de release precisa da permissão `INTERNET`: o runner gerado pelo `flutter create` só a declara nos manifests de debug/profile, então o workflow a insere no manifest de release.

## Identidade Google (sem login)

- A tela de login foi removida em 2026-12: o app abre direto no workspace, sem sessão obrigatória e sem modo convidado.
- `createOrbitAuthService` continua existindo porque os conectores precisam do `GoogleSignInClient`; com Firebase configurado ele devolve `FirebaseOrbitAuthService`, sem configuração devolve `UnavailableOrbitAuthService`, e em ambos os casos os conectores funcionam.
- `GoogleSignInClient.authenticate()` obtém a identidade só quando um conector é conectado, sem pedir escopos de Gmail/Drive antes da hora.
- Os métodos `signInWithGoogle`/`signOut` do serviço existem mas nenhum widget os chama; o Firebase Auth não é mais exigido em runtime para abrir o app.
- O Google Sign-In é suportado no Android, iOS e macOS; Windows/Linux informam a indisponibilidade ao tentar conectar um serviço.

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

`.github/workflows/ci.yml` (pull requests e main) e `.github/workflows/release-apk.yml` (publicação):

- `verify`: `pub get`, `dart format --set-exit-if-changed lib test`, `flutter analyze --no-fatal-infos`, `flutter test`.
- `android` (depende de `verify`): gera runner com `flutter create`, ajusta `compileSdk` para 36 (app e `file_picker`), garante a permissão `INTERNET` no manifest de release, aplica Google Services e assinatura se houver secrets, compila o APK arm64-v8a (`--split-per-abi`, `LLM_LLAMACPP_ANDROID_VULKAN=0`) e publica em artifact, Release `apk-latest` e branch `release-apk`.

## Pontos de atenção

- Flutter 3.50 marca `package:flutter/material.dart` como obsoleto em favor de `material_ui`; o app permanece em `package:flutter/material.dart` (compatível com a faixa de SDK suportada). Migrar exige adicionar `material_ui` ao pubspec e revalidar tema, tema de Cupertino e todos os testes.
- Dependências novas: `uses-material-design` continua necessário; `file_picker` 9+ e `firebase_*` 7+/5+ exigem migração e revalidação do passo de `compileSdk` no CI.

## Registro de decisões

Adicione aqui, em uma linha, mudanças arquiteturais relevantes (data, decisão, motivo).

- 2026-11: documentação para agentes criada em `docs/ai/`; `AGENTS.md` é a fonte única de instruções.
- 2026-11: login/registro com Firebase Authentication e Google; login obrigatório em release e modo convidado só em desenvolvimento, mantendo o histórico local separado por UID.
- 2026-11-16: seleção de Luminous/Google Symbols fornecidos e autorizados pelo responsável, convertida para TTFs mínimos e constantes `OrbitIcons`; mantém os ícones offline e evita incorporar os catálogos completos.
- 2026-12-03: tela 'Modelos de IA' com catálogo GGUF Q4_K_M (`models/llm_model.dart`) escolhido para o POCO X7 (Dimensity 7300-Ultra), em vez das quantizações de 1 bit com problemas de compatibilidade; a escolha fica em `services/model_settings_store.dart`. A inferência local continua não integrada: as respostas seguem demonstrativas e citam apenas o modelo selecionado.
- 2026-12-03: tela de login removida a pedido do usuário; o app abre direto no workspace sem sessão Firebase, sem modo convidado e sem menu de conta. O histórico passa a usar sempre a chave local legada; a identidade Google permanece apenas para os conectores.
- 2026-12-03: botão **Baixar** nos cartões de modelo salva o GGUF no aparelho com progresso, cancelamento e retomada via `Range`; o workflow garante a permissão `INTERNET` no manifest de release, sem a qual o download (e os conectores Google) falharia no APK.
- 2026-12-03: inferência local integrada via `llm_llamacpp` (llama.cpp): `services/local_inference.dart` mantém um modelo carregado por vez e o chat responde em streaming com o GGUF baixado; sem download, mantém o modo demonstração com banner. O APK passou a `--split-per-abi` (arm64-v8a publicado) com `LLM_LLAMACPP_ANDROID_VULKAN=0` (CPU only, Mali instável em Vulkan).
- 2026-12-03: modo demonstração removido a pedido do usuário: sem GGUF no aparelho o composer trava e a tela inicial conduz ao download; câmera e galeria viram anexos reais via `image_picker`; saíram da interface as sugestões iniciais, o selo 'Anônimo', o chip global de download e o banner de demonstração. O ícone de launcher próprio (círculo com margem segura) é aplicado pelo workflow a partir de `branding/`.
- 2026-12-03: refinamento visual pedido pelo usuário: barra superior mobile própria com margens simétricas de 12px (mesma geometria dos círculos do header desktop, com gap de 12px até o título); cartões de modelo enxutos sem badge/pílulas e sem o botão de copiar link; textos de página resumidos; composer e upload sempre funcionais — enviar sem modelo avisa 'O chat precisa de um modelo no aparelho.' com ação para a tela Modelos.
- 2026-12-03: a pedido do usuário: saiu a linha divisória da barra superior (mobile e desktop) e a tela inicial ficou mínima (só o ícone e 'O que devemos criar?' — sem subtítulo, chip de modelo e 'Recentes'; o histórico continua na barra lateral). Downloads de GGUF agora validam a magia 'GGUF' e falha de carregamento por arquivo corrompido apaga o arquivo automaticamente; erro de arquitetura vira mensagem de 'não suportado pela versão do app' em vez de 'corrompido'.
- 2026-12-03: sidebar reorganizada a pedido do usuário: linha horizontal Pesquisa/Arquivados/Favoritos com ícones Lucide (`lucide_icons_flutter`, tree-shaking de fontes no `main()`) e navegação vertical Início/Modelos/Conectores/Automações; telas novas 'Favoritos' (estrela em `Conversation.isFavorite`, persistida no histórico) e 'Automações' (estado vazio 'em breve'); busca e conectores saíram do cabeçalho da sidebar por não duplicarem as novas posições.
- 2026-12-04: sidebar reorganizada de novo a pedido do usuário: Automações entrou na linha horizontal de atalhos (ícone Lucide, tooltip 'Automações') e saiu da navegação vertical; o botão 'Iniciar novo chat' do cabeçalho foi removido porque 'Início' já inicia um novo chat — uma opção só por função.
- 2026-12-04: corrigido o loop 'arquivo corrompido' que apagava GGUF válidos (relatado no LFM2.5 1.2B e antes no Qwen3.5 0.8B): o classificador de erro de carregamento removía o caminho do arquivo (`.gguf`) do texto antes das comparações e agora só marca corrupção com inspeção própria da mágia (`services/gguf_file.dart`) ou indícios explícitos; downloads com transferência cortada (tamanho < `Content-Length`) viram erro mantendo o parcial para retomada, em vez de um 'concluído' truncado.
- 2026-12-04: a pedido do usuário, os atalhos horizontais (Pesquisa, Arquivados, Favoritos, Automações) passaram a ficar na mesma linha da marca Orbit no cabeçalho da sidebar; o sistema de erros de carregamento passou a mostrar a seção `llama.cpp errors:` capturada pelo plugin inteira (o corte anterior de 110 caracteres escondia o motivo real do Qwen3.5 0.8B), com ramos próprios para `missing tensor` (incompatível, não apaga) e backend ausente; o catálogo foi auditado contra o llama.cpp embutido no plugin (commit `25ae3a9b33`) e todas as arquiteturas dos GGUF estão suportadas.
- 2026-12-04: causa raiz dos carregamentos falhos identificada pelo relatório do próprio app ('no backends are loaded'): a biblioteca nativa registrava zero backends no aparelho. `services/llama_backend.dart` inspeciona `ggml_backend_reg_count` antes de cada carregamento e, se necessário, registra os backends à mão via FFI com diagnóstico completo na mensagem de erro; dependência direta `ffi` adicionada para isso.

- 2026-12-05: **merge de main (refactor PR #16) com a branch das ondas 4–12.** O app passou a usar a estrutura em camadas (`app.dart`, `screens/`, `widgets/`, `theme/`, `navigation/`) e recebeu de volta todo o trabalho de modelos locais: `services/llama_backend.dart`, `services/local_inference.dart`, `services/model_downloads.dart`, `services/gguf_file.dart`, `services/model_settings_store.dart`, `models/llm_model.dart` e `screens/models_page.dart` (ModelsPage). O login **não** voltou: a tela de sessão e a de login Google foram removidas e `app.dart` abre direto no workspace; o `OrbitAuthService` fica só para os conectores Google. A sidebar voltou a ter os atalhos na mesma linha da marca (agora um por função: buscar, Modelos, conectores, novo chat) e a entrada 'Modelos' na navegação vertical. `_sendMessage` voltou a gerar com o GGUF no aparelho em vez da resposta de demonstração.
