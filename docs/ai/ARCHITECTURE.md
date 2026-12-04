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

- O estado do shell fica em `_OrbitShellState` com `setState`: lista de conversas, página atual, conversa selecionada, anexos pendentes, estado de geração e conectores autorizados.
- `OrbitApp` recebe `ConversationStore` e, opcionalmente, `OrbitAuthService` por injeção. O serviço só alimenta a identidade Google dos conectores; não há mais tela de login nem gate de sessão.

## Navegação

- Sem `Navigator` de rotas: a página é o enum `_Page` (`home`, `models`, `connectors`, `archives`, `favorites`, `automations`).
- Histórico próprio em `_navigationHistory` (`_NavigationSnapshot`). `PopScope` com `canPop: false` encaminha o botão voltar para `_handleSystemBack`, que fecha o drawer, tira o foco do campo, volta no histórico ou fecha o app.
- Layout responsivo: largura ≥ 900 usa barra lateral fixa (304 px) e `_WorkspaceHeader`; abaixo disso usa `Drawer` e `AppBar`.
- Sidebar a pedido do usuário: o cabeçalho traz a marca Orbit à esquerda e, **na mesma linha**, os atalhos horizontais com ícones Lucide (`lucide_icons_flutter`) — Pesquisa, Arquivados, Favoritos e Automações (`_SidebarQuickAction`); a navegação vertical fica com Início `messageSquare`, Modelos `cpu` e Conectores `workflow`, e 'Recentes' + lista de conversas abaixo. Busca e conectores não duplicam posições; o botão de novo chat do cabeçalho saiu e 'Início' é a única entrada de novo chat (mesma ação).

## Conversas e persistência

- Modelos: `Conversation` e `ChatTurn` (imutáveis, `copyWith`, `toJson`/`fromJson` com validação).
- Persistência: `SharedPreferencesConversationStore` grava a lista inteira como JSON local na chave legada `orbit.conversation-history.v1`, lendo no máximo 100 conversas. Não há sincronização em nuvem. O parâmetro `userId` da store continua existindo para chaves por conta, mas o app não o usa mais desde a remoção do login.
- Chat anônimo: conversas com id iniciado em `anon-` ficam só em memória e são filtradas antes de salvar e nas listas.
- Favoritos: `Conversation.isFavorite` persiste no JSON (histórico antigo carrega como `false`); a estrela fica no menu de ações da conversa (linha da sidebar e header), a marca aparece em 'Recentes' e a tela Favoritos (`_FavoritesPage`) lista as favoritas — remover a estrela esvazia a tela. 'Automações' é página nova com estado vazio 'em breve'.
- Mudar o formato do JSON exige nova chave de versão ou migração, para não quebrar históricos existentes.

## Geração de resposta (local)

- Com o modelo escolhido **baixado**, `_sendMessage` carrega o GGUF no aparelho e gera a resposta em streaming: `LocalInferenceService` (`services/local_inference.dart`) mantém um único modelo carregado por vez (llama.cpp via `llm_llamacpp`, inferência em isolate, contexto de 2048 tokens, CPU) e troca descarregando o anterior quando o usuário seleciona outro modelo.
- O histórico enviado ao modelo vem de `buildInferenceHistory`: prompt de sistema em português + até 8 trocas anteriores + a pergunta atual.
- Não há modo demonstração: o composer (texto e upload) funciona sempre; sem o GGUF no aparelho, enviar mostra 'O chat precisa de um modelo no aparelho.' com ação para a tela Modelos. Com anexos (câmera, galeria ou arquivos via `image_picker`/`file_picker`), a inferência roda apenas com o texto — o modelo local não lê imagens.
- Falha de carregamento é classificada em `services/local_inference.dart` (`describeLoadError`): arquitetura não suportada pede outro modelo; falta de memória sugere fechar apps ou modelo menor; `key not found in model`/`missing tensor` viram 'incompatível com o motor de inferência' (o arquivo permanece); backend ausente no aparelho tem mensagem própria; só `InferenceException.corruptFile` faz o app apagar o GGUF e orientar novo download — e isso só acontece com prova concreta: a inspeção própria da mágia `GGUF` antes de carregar (em `services/gguf_file.dart`) ou indícios explícitos (`magic`/`corrupt`/`truncat`/`failed to read tensor`/`tensor data`). O caminho do arquivo (que termina em `.gguf`) é removido do texto antes das comparações: antes, qualquer erro do llama.cpp que citasse o caminho virava 'arquivo corrompido' e apagava um GGUF válido (bug do LFM2.5 1.2B e do Qwen3.5 0.8B). O fallback genérico inclui a seção `llama.cpp errors:` capturada pelo plugin **inteira** (avisos descartados, teto de 500 caracteres com cabeça+cauda) — antes um corte de 110 caracteres escondia o motivo real, que vem depois da linha genérica `failed to load model`.
- Backends de execução: no Android o `llm_llamacpp` carrega os backends como `.so` separados (`GGML_BACKEND_DL=ON`) e a inicialização dele pode terminar silenciosamente com zero backends (o fallback SELinux devolve `true` sem validar e uma flag estática impede novas tentativas) — todo carregamento falha com 'no backends are loaded'. Antes de cada `loadModel`, `services/llama_backend.dart` (`ensureExecutionBackends`) inspeciona `ggml_backend_reg_count` via FFI e, quando está em zero, tenta registrar os backends à mão (`ggml_backend_load` em cada `libggml-*.so` dos candidatos a diretório nativo, descobertos por `/proc/self/maps` e pelo caminho do APK); se continuar em zero, o erro traz o relatório curto do que foi tentado.
- Compatibilidade do catálogo auditada contra o llama.cpp que o `llm_llamacpp` 0.7.0 embute (submodule do repositório ggml-org/llama.cpp, commit 25ae3a9b33): `general.architecture` de cada GGUF do catálogo está na tabela de arquiteturas — `qwen35` (Qwen3.5 0.8B/4B), `lfm2` (LFM2.5 1.2B), `llama` (Llama 3.2 1B/3B), `qwen3`, `qwen2`, `smollm3`, `phi3` (Phi-4-mini declara `phi3`, confirmado nos metadados do GGUF no Hugging Face), `gemma3` e `gemma4`. No POCO X7 (Dimensity 7300-Ultra, Mali) o APK roda CPU-only (`LLM_LLAMACPP_ANDROID_VULKAN=0`), arm64-v8a, contexto de 2048 tokens; os maiores GGUF do catálogo (≤ 2,7 GB) cabem na folga de RAM de um aparelho de 8 GB com o modelo descarregado ao trocar.
- `_generationToken` cancela a geração em andamento (parar ou nova geração); tokens que chegam após o cancelamento são ignorados.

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
- `android` (depende de `verify`): gera runner com `flutter create`, ajusta `compileSdk` para 36 (app e `file_picker`), garante a permissão `INTERNET` no manifest de release, aplica Google Services e assinatura se houver secrets, compila o APK e publica em artifact, Release `apk-latest` e branch `release-apk`.

## Pontos de atenção

- `main.dart` concentra a UI inteira (~100 KB). Alterações devem ser localizadas.
- Há cores soltas (`Color(0xFF...)`) em partes do composer e dos conectores, fora dos tokens. Não generalize sem pedido explícito.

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
