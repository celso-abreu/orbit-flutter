# Auditoria de design: Etapas 1 e 2 (Entendimento e Auditoria)

Data: 2026-11-14 · Base: `main` @ `9b0817e` · Dials: Variância 5 · Movimento 4 · Densidade 5

> **Método e limites.** Esta auditoria foi feita **lendo o código** (`lib/main.dart`, `lib/orbit_apple_tokens.dart`,
> serviços, testes, CI e docs). **O app não foi executado**: não há Flutter SDK no sandbox e o host de download do SDK
> está bloqueado. Por isso, nada aqui afirma como a tela "fica" em um aparelho real. As afirmações visuais foram
> deduzidas do código. Os contrastes foram **calculados** (fórmula WCAG 2.x de luminância relativa) a partir dos hex do código.

---

## 1. Entendimento do produto

| Item | Leitura (evidência) |
|---|---|
| O que é | Shell de assistente conversacional ("Orbit") com histórico local e conectores Google **somente leitura**. As respostas são **demonstrativas**, sem backend de IA (`_sendMessage`). |
| Plataformas | Android é o alvo real (APK gerado pelo CI). Também há layout desktop (≥ 900 px) e suporte declarado a iOS/macOS. |
| Público (inferido) | Usuários brasileiros (UI em pt-BR) que usam o Google Workspace e querem um assistente que consulte seus dados. A confirmar com você. |
| Fluxos principais | 1) Login Google → 2) nova conversa / composer → 3) leitura da resposta → 4) gestão do histórico (buscar, renomear, arquivar, excluir) → 5) conectar serviços Google. |
| Diferenciais reais | **Privacidade e controle**: histórico só no dispositivo, isolado por UID; escopos somente leitura pedidos um a um; chat anônimo; nenhum token no histórico. Hoje a interface **não comunica** esse diferencial: ele aparece só em textos de rodapé. |
| Estado atual | Funcional e com boa base de acessibilidade, mas a identidade é emprestada (Apple + ícone genérico do Material) e o sistema visual está fragmentado. |

**Leitura estratégica:** o Orbit não pode competir em "inteligência", porque a IA é demonstrativa. O que ele tem de singular é *confiança e
controle sobre os próprios dados*. A identidade visual deveria nascer daí, não de "parecer um iPhone".

---

## 2. Auditoria

### 2.0 Bloqueador técnico (fora do design, mas impacta tudo)

- **CI `builds` está vermelho no `main`** desde o PR do Firebase (commits `59f0675`, `3958780`, `9b0817e`). O passo que falha é
  `flutter analyze --no-fatal-infos`, e o job do APK é pulado. O último verde foi `dba981d`. Não consegui baixar o log
  (o host de logs do Actions está bloqueado no sandbox), então **a causa exata não foi identificada**. Como não há Flutter local, o CI é a
  única validação disponível. **Ele precisa ficar verde antes de qualquer redesign.**

### 2.1 Pontos fortes (preservar)

- Acessibilidade levada a sério: `Semantics` com rótulos, `liveRegion` em carregamentos, `ExcludeSemantics` em ícones decorativos,
  layouts alternativos para texto grande (`usesLargeText`), `motionDuration` respeitando "reduzir movimento" e `separatorFor` com alto contraste.
- Contraste de **texto** passa com folga (ver 2.4).
- Modelos imutáveis, store injetável e testes de widget com `Key`s estáveis: dá para redesenhar sem medo de quebrar a lógica.
- Estados de erro e de carregamento existem para histórico e login, e há layouts para texto grande.

### 2.2 Design system e tokens

| # | Problema | Por que prejudica | Recomendação | Flutter |
|---|---|---|---|---|
| T1 | **Dois sistemas de cinza em paralelo.** Os tokens usam neutros puros (`0B0B0B`, `1A1A1A`, `333333`, `6B6B6B`, `D9D9D9`). O composer, a busca de conectores e os chips usam **cinzas do iOS hardcoded** (`1C1C1E`, `2C2C2E`, `38383A`, `8E8E93`, `F2F2F7`, `E5E5E7`, `636366`, `252528`, `242426`): são 19 literais `Color(0x…)` em `main.dart`. | Os cinzas do iOS têm leve tom azulado e os tokens são neutros. O composer (o elemento mais usado) fica fora do sistema, e qualquer ajuste de tema exige caçar hex no código. | Uma única rampa neutra, com papéis semânticos. Nenhum hex em widget. | `ColorScheme` completo (`surface`, `surfaceContainerLow…Highest`, `outline`, `outlineVariant`) e um `ThemeExtension<OrbitColors>` para o que o M3 não cobre. |
| T2 | **Tokens nomeados por lugar, não por função**: `homeSurface`, `sidebarSurface`, `groupedSurface` e `sidebarBackground` são o **mesmo** `1A1A1A`; `elevatedSurface`, `controlSurface`, `homeSurfacePressed` e `sidebarSurfacePressed` são o mesmo `333333`. | Os aliases escondem que só existem 3 superfícies. Nomes por tela incentivam criar um token novo a cada tela. | Nomes por papel: `surface/base`, `surface/raised`, `surface/overlay`, `content/primary`… | Renomear com migração gradual (os aliases ficam `@Deprecated` por um ciclo). |
| T3 | **Hierarquia de texto achatada**: `secondaryLabel` e `tertiaryLabel` têm o mesmo valor (`D9D9D9`), e `success` também é `D9D9D9`. | O secundário a 12,3:1 sobre `1A1A1A` fica quase igual ao primário (branco). Com isso, a hierarquia depende só de tamanho e peso. | 3 níveis reais de conteúdo (ex.: ~100% / ~70% / ~50%), todos ≥ 4,5:1, e `success` com cor própria. | Tokens `content.primary/secondary/tertiary`, com contraste calculado no PR. |
| T4 | **Tipografia fora do `ThemeData`.** A escala Apple existe em `OrbitAppleTokens`, mas `textTheme` não foi configurado. `PopupMenuItem`, `Chip`, `InputChip`, `AlertDialog` e os chips de anexo usam a tipografia padrão do M3. Também não há fonte de marca (usa Roboto no Android e SF no iOS). `title` e `title3` são duplicados. | Convivem dois sistemas tipográficos, e o app não tem voz tipográfica própria. | Escala própria mapeada para `TextTheme` e uma família tipográfica de marca (decisão para a Etapa 4). | `ThemeData.textTheme` + fonte em `assets/fonts` (sem nova dependência). |
| T5 | **Sem escala de espaçamento.** Foram contados **21 valores distintos** de padding/gap (2, 3, 4, 5, 6, 8, 9, 10, 12, 14, 15, 16, 18, 20, 24, 26, 28, 32, 36…), **9 raios** (12, 14, 16, 18, 20, 24, 28 + tokens) e **5 larguras máximas** de conteúdo (440, 720, 760, 780, 820). | Esse é o principal motivo do aspecto "quase alinhado": cada tela tem um ritmo diferente. | Escala de 4 pt com cerca de 8 passos, 3 raios e 2 larguras de leitura. | `abstract final class OrbitSpace`, `OrbitRadius` e `OrbitLayout`. |
| T6 | **Sem tokens de motion e elevação.** Há só um `AnimatedSize` (180 ms) e uma sombra `withOpacity(0.32)` (API depreciada). | Não há como manter a consistência do movimento. | `OrbitMotion` (durações e curvas) e regras de elevação por camada, não por sombra. | `withValues(alpha:)` no lugar de `withOpacity`. |
| T7 | A identidade está **amarrada a outra marca**: `OrbitAppleTokens` e o guia `docs/apple-design-flutter/` tratam a Apple como referência visual em um app que é publicado principalmente como **APK Android**. O ripple foi desligado globalmente (`NoSplash`). | Fica uma imitação de iOS no Android: não é nativo de nenhuma das duas plataformas e não é autoral. Isso contradiz o objetivo de ter uma identidade própria. | Manter a HIG e o M3 como **régua de qualidade** (alvos de toque, contraste, Dynamic Type) e criar uma linguagem própria. | Renomear para `OrbitTokens`. Feedback de toque: decidir por plataforma. |

### 2.3 Hierarquia, composição e componentes

| # | Problema | Onde | Por que prejudica | Recomendação |
|---|---|---|---|---|
| C1 | **Tudo tem borda.** O separador `6B6B6B` dá 3,27:1 sobre `1A1A1A`, um contraste de *elemento gráfico*, e é aplicado em cada linha da sidebar, cada card de arquivo, cada seção de conectores, mensagens de auth, estado vazio, balão do usuário e menus. | `_ConversationSidebarRow`, `_ArchiveConversationRow`, `_ConnectorSection`, `_AuthMessage`, `_ConversationView` | Contorno em tudo vira ruído e nada se destaca. É o padrão "cards empilhados sem hierarquia". | Separar por **tom e espaço**, e reservar a borda para foco e seleção. `outlineVariant` sutil apenas onde agrupar é necessário. |
| C2 | **Três padrões diferentes para "lista de itens"**: cards com borda e gap de 4 px (sidebar), cards com borda e gap de 8 px (arquivadas) e lista agrupada com divisores (conectores). | — | O mesmo conceito aparece com três aparências, o que gera inconsistência sem justificativa. | Um único componente `OrbitListRow` com variantes, usado de forma consistente. |
| C3 | **Seleção invertida na sidebar.** O item selecionado é **mais escuro** (`0B0B0B`) que os demais (`1A1A1A`): 1,13:1, praticamente invisível. A seleção depende de borda, negrito e um **✓**. O ✓ é semântica de *picker* (escolher uma opção), não de navegação. | `_SidebarNavButton`, `_ConversationSidebarRow` | O item selecionado parece "afundado" e não ativo. A navegação lateral não costuma usar ✓. | Indicador de seleção por superfície mais clara e/ou barra/pílula. Remover o ✓. |
| C4 | **Ícones decorativos repetidos sem função**: 💬 em toda linha de conversa, ícone de "arquivo" em toda linha de arquivadas (todas são arquivadas) e o logo do Orbit antes de **cada** resposta. | sidebar, arquivadas, conversa | Ruído visual que ocupa largura útil sem acrescentar informação. | Remover. Usar ícones só quando diferenciam itens. |
| C5 | **Marca é um ícone genérico do Material** (`Icons.blur_circular`), usado em 4 lugares, inclusive como "avatar" da IA. | login, sidebar, boas-vindas, conversa | É o sinal mais forte de aparência de template: o produto não tem marca visual própria. | Marca própria (um glifo simples desenhado com `CustomPainter` ou SVG). É decisão da Etapa 4. |
| C6 | **Títulos duplicados.** No mobile, a AppBar mostra "Conectores" e a página mostra outro título grande, "Serviços Google". No desktop, o cabeçalho mostra "Conversas arquivadas" e logo abaixo aparece **"Conversas arquivadas"** de novo, em 34 pt. | `_WorkspaceHeader`, AppBar + `_PageIntro` | Dois títulos competem pelo topo, gastam altura útil e podem ser anunciados duas vezes pelo leitor de tela. | Um título por tela: o título grande colapsa para a barra no scroll (padrão large title) ou só o cabeçalho é usado. |
| C7 | **Composer com touch targets de 40 px**, abaixo do token `controlMinSize` (44) e da recomendação do brief (48). Avatar da conta com 36 px. Chips de filtro com altura fixa de 38. | `_buildRoundButton`, `_buildAddMenu`, `_AccountMenu`, `_buildFilterChip` | Mais toques errados no componente mais usado. | Área de toque ≥ 48 mantendo o visual compacto (o hit area pode ser maior que o desenho). |
| C8 | **Microfone, Câmera e Galeria são becos sem saída.** Os três mostram um snackbar "em breve". O microfone tem destaque de ação primária ao lado do enviar. | `_Composer` | Promete funções que não existem, frustra o usuário e reduz a confiança, que é justamente o diferencial do produto. | Ocultar até existir, ou deixar visível desabilitado com o rótulo "Em breve" **dentro** do menu, nunca na barra principal. |
| C9 | **Botões redondos do composer** (`2C2C2E`) têm 1,22:1 contra o fundo do composer (`1C1C1E`). O ícone desabilitado (`636366` sobre `242426`) tem 2,59:1. | `_buildRoundButton` | O limite do botão quase não aparece. O ícone desabilitado fica abaixo de 3:1 (isso é aceitável para desabilitado pela WCAG, mas reforça a falta de hierarquia). | Contraste da forma do controle ≥ 3:1, ou um botão sem fundo com um alvo claro. |

### 2.4 Contraste (calculado)

| Par | Razão | Situação |
|---|---|---|
| Branco / página `0B0B0B` | 19,68:1 | Passa |
| Secundário `D9D9D9` / `1A1A1A` | 12,33:1 | Passa, mas quase igual ao primário (T3) |
| Hint do composer `8E8E93` / `1C1C1E` | 5,22:1 | Passa AA |
| Destrutivo `FF6B6B` / `1A1A1A` | 6,27:1 | Passa |
| Destrutivo `FF6B6B` / diálogo `333333` | 4,55:1 | Passa no limite |
| Laranja anônimo `FF9F0A` / `0B0B0B` | 9,57:1 | Passa |
| Separador `6B6B6B` / `1A1A1A` | 3,27:1 | Passa 1.4.11, mas é forte demais para ser usado em tudo (C1) |
| **Borda de foco do tema `38383A` / `1A1A1A`** | **1,49:1** | **Falha.** A borda em foco é *mais fraca* que a borda normal (3,27:1). O foco piora a visibilidade (WCAG 2.4.7 / 1.4.11) |
| Borda do composer `2C2C2E` / página | 1,41:1 | Decorativa; o composer se destaca só pela sombra |

**Conclusão:** o problema de contraste do Orbit não é texto ilegível. É **falta de gradação**: o texto secundário está forte demais, as bordas estão fortes demais e o foco está fraco demais.

### 2.5 Navegação e arquitetura da informação

| # | Problema | Evidência | Recomendação |
|---|---|---|---|
| N1 | **"Novo chat" aparece 3 vezes** na sidebar: botão "+", item "Início" (que chama `onNewChat`) e, no desktop, implicitamente pelo cabeçalho. **Conectores aparece em 4 lugares**: ícone no topo da sidebar, item de navegação, menu "+" do composer e o próprio cabeçalho. | `OrbitSidebar` | Um único ponto de entrada claro por destino. "Novo chat" deve ser a ação primária da sidebar, não um item de navegação. |
| N2 | **Conta aparece 3 vezes**: rodapé da sidebar (não clicável), avatar na AppBar e avatar no cabeçalho desktop. | sidebar, AppBar, `_WorkspaceHeader` | O rodapé é o lugar esperado, então ele deveria ser o menu de conta. Remover os outros. |
| N3 | **Restaurar uma conversa tira o usuário da tela de Arquivadas** (`_restoreConversation` define `_page = home` sem selecionar a conversa). | `_restoreConversation` | Quem restaura várias conversas é ejetado a cada uma. Ficar na página e mostrar um snackbar "Restaurada · Abrir". |
| N4 | **Arquivadas não podem ser abertas**: o toque na linha não faz nada. | `_ArchiveConversationRow` | Permitir a leitura (somente leitura) ou deixar explícito que é preciso restaurar. |
| N5 | **Recentes sem agrupamento por data**, enquanto Arquivadas (que é menos usada) tem "Hoje / Últimos 7 dias". | sidebar × arquivadas | Agrupar Recentes por período, reaproveitando a mesma função. |
| N6 | **Nomenclatura inconsistente**: "Arquivados" (sidebar), "Arquivadas" (AppBar) e "Conversas arquivadas" (desktop). Filtro "Comunicação" × seção "Comunicação e agenda". | — | Glossário único. |
| N7 | Um único breakpoint (900). Tablets de 600–900 recebem o layout de telefone com drawer. | `OrbitShell.build` | 3 classes (compacta / média / expandida), alinhadas às *window size classes* do M3. **Não foi testado visualmente.** |

### 2.6 Experiência de conversa (núcleo do produto)

| # | Problema | Impacto | Recomendação |
|---|---|---|---|
| X1 | **Sem rolagem automática.** `_ConversationView` usa `ListView.builder` sem `ScrollController`. Quando a conversa passa da altura da tela, **a mensagem nova e a resposta em streaming aparecem fora da vista**. | Alto: o usuário envia e "nada acontece". | Lista ancorada no fim (`reverse: true` ou controller com "seguir o fim" enquanto o usuário não rolar para cima) e um botão "↓ novas mensagens". |
| X2 | **Composer desabilitado durante a geração** (`enabled: !isGenerating`). | No mobile, o teclado fecha e não dá para rascunhar a próxima pergunta. | Manter editável e bloquear só o envio (o botão vira "Parar"). |
| X3 | **Dois spinners simultâneos** (no composer e no lugar da resposta) e nenhum cursor de digitação no streaming. | Feedback redundante. | Um indicador só, no lugar da resposta. Cursor/pulso sutil durante o streaming. |
| X4 | Resposta interrompida no meio não é sinalizada: só aparece "Resposta interrompida." quando o texto está vazio. | Ambiguidade. | Rótulo discreto "Interrompida" ao final do texto parcial. |
| X5 | Mensagens sem ações (copiar, tentar de novo). | Padrão esperado em apps de chat. | Linha de ações discreta abaixo da resposta. Avaliar se entra no escopo (ver "Não inventar funcionalidades"). |
| X6 | **Modo anônimo pouco visível.** O estado é indicado só pela cor/preenchimento do ícone (`visibility_off`, que é o ícone de "ocultar senha"). Não aparece nada na área da conversa. O botão desktop não dá feedback (o mobile mostra um snackbar). | Risco de privacidade: o usuário não sabe se a conversa está sendo salva. Contraria o diferencial do produto. | Estado persistente na própria superfície (ex.: composer e cabeçalho com tratamento distinto e o rótulo "Anônimo · não será salvo"). Mesmo comportamento no mobile e no desktop. |
| X7 | Boas-vindas genérica: ícone grande esmaecido + "O que devemos criar?" + uma instrução óbvia. | Momento de maior potencial de identidade desperdiçado. | Boas-vindas que comunique o diferencial (dados locais, conectores) e ofereça pontos de partida reais. |

### 2.7 Feedback, erros e estados

- **Exceções cruas na UI**: `'…: $error'` em pelo menos 8 snackbars (ex.: "Não foi possível conectar Gmail: GoogleSignInException(…)").
  **Cancelar o consentimento do Google mostra erro**, quando deveria ser silencioso. → Mensagens humanas, com tratamento por código.
- **Arquivar não tem desfazer.** Excluir tem confirmação (correto). → Snackbar "Arquivada · Desfazer".
- **Contagem errada**: "N mensagens" conta *turnos* (cada turno tem 2 mensagens) e não trata o singular ("1 mensagens").
- **Estado dos conectores não persiste**: `_connectedGoogleServices` fica só em memória, então depois de reiniciar o app tudo aparece "Não conectado"
  mesmo autorizado. Isso é **lógica**, não design. Fica registrado e não será alterado sem o seu aval.
- Estado de sucesso "Conectado" usa `success = D9D9D9` (cinza): não há sinal positivo.
- A tela de conectores tem busca + 4 filtros + 2 seções para **8 itens**. A densidade de controles é desproporcional ao conteúdo (Densidade 5 pede o contrário).

### 2.8 Acessibilidade (além do contraste)

- **Anúncios duplicados**: `Semantics(button: true, label: …)` envolve `IconButton` que já tem `tooltip`, e as linhas da sidebar têm `label` mais o texto filho.
  É provável que o TalkBack/VoiceOver leia duas vezes. **Não verificado em leitor de tela**: precisa de teste.
- **Alturas fixas que cortam com texto grande**: `_ComposerAddMenuItem` (44), lista de filtros (38) e `offset: Offset(0, -210)` do menu "+".
- O estado anônimo e o "Conectado" dependem em parte de cor/ícone (X6, 2.7).

### 2.9 Motion

- Existe só uma animação (`AnimatedSize` no composer). A troca de página, a abertura e fechamento da sidebar no desktop, o campo de busca e os estados de conexão mudam
  **sem transição**. Com Movimento = 4 há espaço para 4–6 transições funcionais (continuidade), sem decoração.
- A troca compacto→expandido do composer **move o campo de lugar** no primeiro caractere. É um padrão aceitável, mas precisa de uma transição que preserve a posição do texto.
- O helper de "reduzir movimento" já existe e será a base.

### 2.10 Performance e arquitetura

- **Streaming reconstrói o shell inteiro a cada ~24 ms**: `setState` em `_OrbitShellState`, que reordena as listas de conversas no `build`,
  reconstrói a sidebar, o cabeçalho e o composer. → Isolar a resposta em um `ValueNotifier`/`ListenableBuilder` por turno.
- **`main.dart` com 3.372 linhas** e todos os widgets privados. Isso impede um design system reutilizável e testável. A convenção atual do
  `AGENTS.md` ("widgets privados em `main.dart`") **conflita** com o objetivo de ter componentes. Proposta: migrar de forma incremental para
  `lib/ui/theme/`, `lib/ui/components/` e `lib/ui/screens/`, **tela por tela**, sem reescrever a lógica. Isso exige alterar o `AGENTS.md`, por isso depende da sua aprovação.
- `withOpacity` está depreciado no Flutter estável atual.

---

## 3. Priorização preliminar

| Prioridade | Itens | Impacto | Complexidade |
|---|---|---|---|
| **P0: fundação** | CI verde (2.0) · tokens semânticos + `ThemeData` completo (T1–T6) | Habilita todo o resto | Média |
| **P1: núcleo do chat** | X1 rolagem · X2 composer editável · X6 anônimo visível · C7/C8 composer · mensagens de erro | Alto (fluxo principal) | Média |
| **P1: identidade** | C5 marca · tipografia de marca · C1/C3/C4 limpeza visual | Alto (percepção) | Média |
| **P2: IA/navegação** | N1–N6 · C6 títulos únicos · desfazer | Médio-alto | Baixa-média |
| **P3: refinamento** | Motion (2.9) · conectores enxutos · performance do streaming · breakpoints | Médio | Média |

**Tela representativa sugerida para a Etapa 6:** *Início/Conversa* (sidebar + boas-vindas + conversa + composer). Ela concentra
os tokens, o componente mais usado, a marca e o diferencial (privacidade). Depois de aprovada, conectores e arquivadas
herdam o padrão com pouco esforço.

## 4. O que ainda não foi validado

- Renderização real em qualquer aparelho ou tamanho de tela (não houve execução).
- Leitura com TalkBack/VoiceOver.
- Comportamento com fonte em 200%.
- Causa da falha do `flutter analyze` no CI.
