# Etapas 3 e 4: Pesquisa, referências e direção visual

Data: 2026-11-14 · Foco: tela **Início/Conversa** · Dials: Variância 5 · Movimento 4 · Densidade 5
Decisões do produto (2026-11-14): accent liberado · **Android primeiro** (responsivo) · **só tema escuro** (tokens prontos para claro) · migração para lib/ui aprovada.

Prévia visual navegável das três direções: [`direcao/index.html`](direcao/index.html). Para abrir, sirva a pasta com
`python3 -m http.server 8080` dentro de `docs/design/direcao`.

> **Honestidade sobre as fontes.** Cada referência abaixo traz o nível de leitura: **lida** (página aberta e lida),
> **trecho** (só o resumo do buscador) ou **índice** (vi a listagem, mas não as telas em detalhe; o Mobbin exige login para ver os fluxos).
> Nada aqui foi copiado: extraí princípios. Referências web (React, Tailwind, CSS) foram traduzidas em conceitos para o Flutter.

---

## 3. Pesquisa e referências

### 3.1 Sistemas de design e diretrizes de plataforma (mobile)

| Referência | Nível | O que aprendemos | Como vira Flutter |
|---|---|---|---|
| [Material 3: alvos de toque](https://m3.material.io/foundations/designing/structure) | trecho | Alvo **≥ 48 × 48 dp** mesmo quando o ícone tem 24 dp. Cerca de 8 dp entre alvos. | O alvo de toque fica separado do desenho: `OrbitSize.touch = 48`. O composer tem um botão visual de 40 e área de toque de 48. |
| [Window size classes do M3](https://1440px.com/breakpoints/material-design/) · [resumo do guia adaptativo](https://github.com/hamen/material-3-skill/blob/master/skills/material-3/references/layout-and-responsive.md) | trecho | Compacta < 600, média 600–839, expandida ≥ 840. Na média, painel único e opcionalmente um rail. Na expandida, dois painéis. | `OrbitBreakpoints` substitui o 900 fixo. Tablet retrato passa a ter um layout próprio. |
| [M3 Expressive: pesquisa do Google](https://web.archive.org/web/20250501004611/https:/design.google/library/expressive-material-design-google-research) · [resumo técnico](https://saglitz.com/design/material-3) · [impacto em tokens](https://imasters.com/design-ux/material-3-expressive-changes-motion-and-color-tokens-what-to-review-in-figma) | trecho | A ênfase deve **corresponder à importância**: o tratamento mais expressivo vai para a ação principal. Separar tokens **espaciais** (podem ter overshoot) de tokens de **efeito** (cor/opacidade **nunca** quicam). Profundidade vem da escada de `surfaceContainer`, não de sombra. Apps de produtividade usam o esquema *standard* (pouca mola). | Em `OrbitMotion`, cor e opacidade usam curvas sem overshoot. O tom das superfícies é mapeado para `surfaceContainerLow/…/High`. Esquema "standard", coerente com Movimento 4. |
| Apple HIG: Acessibilidade e Tipografia (verificado em `docs/apple-design-flutter/references/verification-log.md`, 2026-11-11) · [HIG Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility) | lida (pelo log do repo) | Contraste 4,5:1 até 17 pt. Com "Reduzir movimento", **trocar translação por fade**. Suportar texto grande sem truncar. | `OrbitMotion.of(context)` devolve uma variante reduzida (só fade, mais curta). Os layouts de texto grande existentes são mantidos. |
| [Dark mode feito direito](https://alexshanley.com/dark-mode-done-properly/) · [guia de cores escuras](https://devpalettes.com/blog/dark-mode-color-guide/) | trecho | Nada de preto puro. **Elevação = mais luz**. Accent desaturado no escuro. Texto em off-white. | A base é `#100E0C` (grafite quente), as superfícies sobem em luminosidade, o accent é âmbar desaturado e o texto é `#F2F0ED`. |

### 3.2 Padrões de UX em apps reais (Mobbin)

| Referência | Nível | O que aprendemos |
|---|---|---|
| [Mobbin: Chat Detail (mobile)](https://mobbin.com/explore/mobile/screens/chat-detail) | índice | Apps de IA da categoria (ChatGPT, Claude, Copilot, DeepSeek, Pi, Raycast, Manus) convergem em: composer ancorado embaixo, resposta da IA **sem balão** em largura total, mensagem do usuário em balão à direita e ações discretas abaixo da resposta. A convergência indica a **expectativa do usuário**: vamos respeitar a estrutura e diferenciar na linguagem. |
| [Mobbin: Conversational UI](https://mobbin.com/explore/mobile/screens/conversational-ui-design) | índice | Sugestões de início aparecem como *chips* ou listas, e o estado vazio é o momento de orientar. |
| [Mobbin: Communication](https://mobbin.com/explore/mobile/app-categories/communication) | índice | Listas de conversa agrupadas por data e busca no topo são o padrão (confirma o achado N5 da auditoria). |

### 3.3 Direção criativa (Dribbble, Behance, Awwwards)

| Referência | Nível | O que aprendemos |
|---|---|---|
| [Dribbble: tag "chatgpt app"](https://dribbble.com/tags/chatgpt-app) | índice | **Antirreferência.** Esferas brilhantes, gradientes azul/roxo e "glow": é exatamente o *AI slop* que o brief proíbe. Serve como lista do que evitar. |
| [Behance: Luminar AI, case study](https://www.behance.net/gallery/142794171/Luminar-Ai-Case-Study) | trecho | O logo do app **é** o indicador de "pensando" (animação sutil no logo enquanto processa). **Esse é o insight central da direção A**: o anel orbital é a marca e também o indicador de geração. |
| [Behance: busca de case studies de assistentes de IA](https://www.behance.net/search/projects/ai%20chatbot%20ui%20ux%20design) | índice | A maioria repete o "dark + glow neon". Confirma que uma identidade quente e contida se diferencia. |
| [Awwwards 2026: padrões dos vencedores](https://hireadrian.com/award-winning-websites/) · [tendências 2026](https://www.inspirefusion.com/web-design-inspiration-trends-2026/) | trecho | Tipografia variável como identidade, **um** momento de movimento por tela e numerais/mono como ornamento. Tudo isso é web. Para o mobile, extraímos só a **tipografia variável** (largura reduzida no display) e o **mono como leitura de estado**. Scroll-driven e kinetic type não se aplicam (Movimento 4). |

### 3.4 Composição de componentes (web → conceito)

| Referência | Nível | Conceito extraído (sem copiar implementação React/Tailwind) |
|---|---|---|
| [shadcn/ui: tokens semânticos](https://www.shadcndesign.com/docs/variables) · [convenções](https://deepwiki.com/shadcn-ui/ui/9.2-styling-conventions) | trecho | Pares **superfície/foreground** (`primary`/`primary-foreground`), um token `ring` dedicado ao foco e `muted` para texto rebaixado. Componentes **nunca** usam hex. → `OrbitColors` tem pares `accent`/`onAccent`, um `focusRing` explícito e `contentTertiary`. |
| [21st.dev: prompt boxes](https://21st.dev/community/components/explore/prompt-box-ai) | índice | O composer de IA virou um componente com anatomia própria (anexo, campo que cresce, ação primária única e estado de parar). → `OrbitComposer` como componente com estados explícitos. |

### 3.5 Metodologias pedidas no brief

| Conceito | Fonte | Nível | Como aplicamos |
|---|---|---|---|
| **Frontend Design** (direção antes da implementação) | [skill da Anthropic, versão atual](https://github.com/anthropics/skills/commit/2235be7c60b551f5de82ade908fd3816455afcda) · [texto anterior](https://aiuxplayground.com/skills/frontend-design) | trecho | "Intencionalidade, não intensidade"; ancorar no tema do produto e assumir **um risco estético justificável**. → Nosso risco é o âmbar quente e o mono como leitura de estado num app de IA, onde o padrão é azul e roxo. |
| **Impeccable** (crítica e polimento) | [mdskills: Impeccable](https://www.mdskills.ai/plugins/impeccable) · [repo](https://github.com/pbakaus/impeccable) | trecho | Antipadrões explícitos: não usar preto/cinza puros (sempre tingir), não envolver tudo em card, evitar bounce/elastic, evitar fontes default. → Neutros tingidos, separação por tom, nenhuma mola com overshoot e uma fonte própria. Adotamos os ciclos *critique → polish* da Etapa 7. |
| **UI UX Pro Max** (padrões de UX, cor, tipografia) | [gerador de design system](https://ui-ux-pro-max-skill.com/docs/design-system-generator/) · [skills.sh](https://www.skills.sh/nextlevelbuilder/ui-ux-pro-max-skill/ui-ux-pro-max) | trecho | Um "design system" como **pacote compacto de decisões** (padrão, estilo, cor, tipo, efeitos, antipadrões, checklist), persistido em um arquivo-mestre. → Este documento cumpre esse papel, e os tokens vão para o código. |
| **Better Typography** (tipo como sistema) | [Better Typography](https://craftwork.design/skills/better-typography) | trecho | "Medido, não preferido"; poucas fontes, tamanhos e pesos; escala com nomes semânticos; entrelinha por função; tracking por tamanho; medida de linha limitada; números tabulares em valores que mudam; input com 16 px no mobile. → Escala de 8 papéis, tracking negativo só no display, leitura com no máximo ~70 caracteres por linha e campo do composer com 16. |
| **Design Language** (linguagem a partir da identidade) | [Karjalainen: semantic transformation (DRS)](https://dl.designresearchsociety.org/cgi/viewcontent.cgi?article=2713&context=drs-conference-papers) · [Strategic Design Language](https://www.semanticscholar.org/paper/STRATEGIC-DESIGN-LANGUAGE-–-TRANSFORMING-BRAND-INTO-Karjalainen/fca95913046e73c2e754b5136798bac49846de73) | trecho | Transformar **valores verbais da marca** em **elementos visuais**, com referências explícitas (casos Volvo e Nokia). → Veja a tabela 4.1. |

---

## 4. Direção visual

### 4.1 Da identidade aos elementos (transformação semântica)

| Valor do Orbit (do produto real) | Elemento visual | Onde aparece |
|---|---|---|
| **Seus dados ficam com você** (histórico local, isolado por conta) | Órbita: um núcleo (você) com um satélite que gira ao redor | Marca, estado vazio, indicador de geração |
| **Controle e consentimento** (escopos pedidos um a um, somente leitura) | Leituras de estado em mono: `LOCAL · SOMENTE LEITURA · 2 CONECTORES` | Início, cabeçalho de conectores |
| **Calma e precisão** (assistente, não espetáculo) | Base grafite quente, separação por tom, sem brilho nem gradiente | Todas as superfícies |
| **Atenção onde importa** | **Uma** cor de sinal (âmbar), usada só para ação, foco e atividade | Enviar, foco, geração, item ativo |
| **Privacidade explícita** | "Eclipse": azul gelo + contorno tracejado + texto | Modo anônimo |

### 4.2 Três abordagens comparadas

| | **A · Órbita Privada** ✅ | B · Caderno | C · Expressivo |
|---|---|---|---|
| Ideia | Instrumento de precisão que gira em torno de você | A conversa como leitura editorial | Material 3 Expressive com cor de marca |
| Cor | Grafite quente + **âmbar** de sinal + gelo para anônimo | Papel escuro, marfim e verde-tinta | Turquesa + rosa terciário em containers tonais |
| Tipo | Instrument Sans (variável) + JetBrains Mono (só leituras) | Newsreader (serifa) + Instrument Sans | Roboto Flex |
| Motivo | Anel orbital funcional | Fios editoriais | Formas variadas e morph |
| Dials resultantes | V5 · M4 · D5 ✔ | V6 · M2 · D4 | V7 · M7 · D5 ✘ |
| Liga ao diferencial? | **Sim** (privacidade e controle) | Fraco | Não (identidade vem da plataforma) |
| Custo em Flutter | Médio (tema + componentes próprios simples) | Médio | Alto (componentes Expressive ainda não existem no Flutter) |

**Por que B foi descartada:** a serifa com papel quente está muito próxima de uma linguagem já associada a um assistente de IA conhecido, então a
identidade não seria nossa. A metáfora não se liga a órbita e privacidade. O composer só com sublinhado tem área de toque ambígua no Android. *Aproveitamos* a medida e a entrelinha generosas das respostas.

**Por que C foi descartada:** o Orbit ficaria com cara de app do Google. A mola com overshoot e as formas variadas exigem Movimento e Variância ~7, acima dos dials. O M3
Expressive é "Compose-first", e imitá-lo no Flutter exigiria muito código para *parecer* outra coisa. *Aproveitamos* a escada de superfícies, os alvos de 48 dp, as window size classes e os state layers.

### 4.3 Princípios da direção A (guiam todas as telas)

1. **Uma cor, um significado.** Âmbar = "aja aqui / está acontecendo". Nunca decorativo, nunca erro.
2. **Tom antes de linha.** Superfícies se separam por luminosidade e espaço. A linha fina (`hairline`) só aparece em listas. A borda forte só aparece em foco e seleção.
3. **O motivo tem função.** O anel orbital indica marca, geração e anonimato. Nada de ícone decorativo repetido.
4. **Estado de privacidade sempre visível**, com redundância (cor + forma + texto).
5. **Ancorado no polegar.** Conteúdo de início alinhado à esquerda e na parte de baixo. Ações principais na metade inferior.
6. **Silêncio por padrão.** Uma animação contínua por tela, no máximo (o anel durante a geração).

### 4.4 Tokens propostos

Contraste **calculado** pela fórmula WCAG 2.x a partir dos hex (os valores foram gerados em OKLCH e convertidos para sRGB).

**Cores** (`OrbitColors`, um `ThemeExtension`; nomes por função; uma instância `dark` agora e espaço para `light` depois):

| Token | Hex | Papel no `ColorScheme` | Contraste verificado |
|---|---|---|---|
| `surfaceBase` | `#100E0C` | `surface` | — |
| `surfaceRaised` | `#191714` | `surfaceContainerLow` (sidebar, composer) | — |
| `surfaceOverlay` | `#22201D` | `surfaceContainer` (menus, balão do usuário) | — |
| `surfacePressed` | `#2C2A27` | `surfaceContainerHigh` (pressed, hover) | 1,25:1 sobre raised (state layer) |
| `lineHairline` | `#32302D` | `outlineVariant` | decorativo (só listas) |
| `lineStrong` | `#716E6B` | `outline` (borda de campo) | **3,80** base · **3,53** raised · **3,21** overlay ✔ 1.4.11 |
| `contentPrimary` | `#F2F0ED` | `onSurface` | **16,94** base · **15,73** raised ✔ |
| `contentSecondary` | `#BAB7B3` | `onSurfaceVariant` | **9,64** base · **8,95** raised · **8,13** overlay ✔ |
| `contentTertiary` | `#95928E` | — | **6,22** base · **5,78** raised · **5,25** overlay ✔ AA |
| `accent` | `#F3AE51` | `primary` | **10,08** base · **9,36** raised ✔ |
| `onAccent` | `#100E0C` | `onPrimary` | **10,08** sobre accent ✔ |
| `accentContainer` / `onAccentContainer` | `#3C2A13` / `#F7D19C` | `primaryContainer` | **9,50** ✔ |
| `focusRing` | = `accent` | — | 10,08 base (substitui o foco de 1,49:1 atual) ✔ |
| `eclipse` / `eclipseContainer` | `#9CC4DD` / `#172933` | `tertiary` / `tertiaryContainer` | **10,41** base · texto primário sobre container **13,17** ✔ |
| `danger` | `#F47B74` | `error` | **7,28** base · **6,14** overlay ✔ |
| `success` | `#85CF95` | — | **9,67** raised ✔ |

A hierarquia agora tem **degraus reais**: 16,9 → 9,6 → 6,2. Antes eram 19,7 → 12,3 → 12,3.

**Tipografia** (Instrument Sans variável `wght`+`wdth`; JetBrains Mono; ambas OFL, empacotadas em `assets/fonts`, sem dependência nova):

| Papel (`OrbitType`) | Tamanho/entrelinha | Peso | Outros | Uso |
|---|---|---|---|---|
| `display` | 30/36 | 600 | `wdth` 92, tracking −0,4 | Título do início |
| `title` | 20/26 | 600 | tracking −0,1 | Títulos de página |
| `headline` | 17/24 | 600 | — | Barra superior, títulos de seção |
| `body` | 16/24 | 400 | — | UI, mensagens do usuário |
| `reading` | 16/25 | 400 | medida ≤ 70 caracteres | Respostas do Orbit |
| `label` | 14/20 | 500 | — | Botões, itens de menu |
| `caption` | 12/16 | 500 | — | Metadados |
| `readout` | 11/14 | 500 mono | CAIXA ALTA, tracking +0,8 | Leituras de estado (≤ 1 por tela) |

O mínimo é 11 pt (só no mono em caixa alta). Tudo é mapeado para `ThemeData.textTheme`, então menus, chips e diálogos herdam a tipografia.

**Espaço, forma e tamanho** (`OrbitSpace`, `OrbitRadius`, `OrbitSize`):

- Espaço (grade de 4): `4 · 8 · 12 · 16 · 20 · 24 · 32 · 40`. Substitui os 21 valores atuais.
- Raio: `sm 8` (itens de menu) · `md 14` (campos, menus) · `lg 20` (balões) · `xl 26` (composer) · `pill`. Substitui 9 raios.
- Tamanho: `touch 48` · `icon 24` · `iconSm 20` · `sidebar 304` · `reading 720` (largura máxima de leitura). Substitui 5 larguras máximas.
- Breakpoints: `compact < 600 · medium 600–839 · expanded ≥ 840`.

**Elevação:** não há sombras no escuro. A camada é indicada pela superfície (`base → raised → overlay`). Os menus usam `overlay` + `hairline`.

### 4.5 Motion do Início/Conversa (Movimento 4)

| # | Objetivo | Momento | Duração | Curva | Implementação | Com "reduzir movimento" |
|---|---|---|---|---|---|---|
| 1 | Feedback de foco | Composer ganha ou perde foco | 150 ms | `easeOut` | `AnimatedContainer` (cor da borda) | Instantâneo |
| 2 | Mostrar que dá para enviar | O texto deixa de estar vazio | 150 ms | `easeOut` | `AnimatedContainer` no botão (cor) | Instantâneo |
| 3 | Confirmar o toque | Pressionar o botão de enviar | 100 ms | `easeOut` | Escala 1 → 0,96 (`AnimatedScale`) | Desligado |
| 4 | Continuidade | A mensagem do usuário entra | 220 ms | `easeOutCubic` | Fade + 8 dp de subida | Só fade, 120 ms |
| 5 | Orientação | Boas-vindas → conversa | 200 ms | `easeOutCubic` | `AnimatedSwitcher` (crossfade) | Instantâneo |
| 6 | Indicar atividade | Enquanto gera | 1,2 s, em loop | `linear` | `RotationTransition` no arco (`RepaintBoundary`) | Arco estático + "Gerando…" no Semantics |
| 7 | Mudança de modo | Liga/desliga o anônimo | 200 ms | `easeOutCubic` | `AnimatedContainer` + `AnimatedSize` (aviso) | Instantâneo |
| 8 | Orientação | Botão "↓ novas mensagens" aparece | 150 ms | `easeOut` | `AnimatedOpacity` + `AnimatedScale` 0,9 → 1 | Só fade |

Não há mola nem overshoot (princípio 6 e o "effect tokens nunca quicam" do M3). Não usamos Lottie nem Rive: nada aqui justifica a dependência.

### 4.6 Componentes da Etapa 6 (tela Início/Conversa)

| Componente | Estados | Observação |
|---|---|---|
| `OrbitMark` | estático · girando · eclipse | `CustomPainter`, sem asset; substitui o `Icons.blur_circular` |
| `OrbitComposer` | vazio · foco · com texto · com anexos · gerando (editável, botão Parar) · anônimo · desabilitado | Mantém as `Key`s `composer-input`, `send-button`, `composer-add-menu` |
| `OrbitIconButton` | default · pressed · focused · disabled · selected | Alvo de 48, desenho de 40 |
| `OrbitUserMessage` / `OrbitAssistantMessage` | normal · gerando · interrompida | Resposta sem balão, com leitura de 70 caracteres |
| `OrbitReadout` | — | Leitura de estado em mono, com dados reais (local, conectores) |
| `OrbitStarterList` | default · pressed · focused | Linhas, não cards |
| `OrbitAnonymousBanner` | — | Cor + tracejado + texto |
| Sidebar/drawer | — | Fase 6b: mesma linguagem, agrupamento por data, seleção correta |

---

## 5. Próximo passo (aguardando aprovação)

Se a direção **A** for aprovada, a Etapa 6 implementa **somente** o Início/Conversa:

1. lib/ui/theme: `OrbitColors`, `OrbitType`, `OrbitSpace`, `OrbitRadius`, `OrbitSize`, `OrbitMotion` e `buildOrbitTheme()` (o `ThemeData` completo).
2. lib/ui/components: os componentes da tabela 4.6.
3. lib/ui/screens: boas-vindas, conversa e composer, extraídos do `main.dart` sem mudar a lógica de estado.
4. Correções de UX da auditoria que pertencem a essa tela: rolagem automática, composer editável durante a geração, indicador único e anônimo visível.
5. Validação pelo CI (analyze + testes) e **screenshots golden gerados no CI**, já que não há Flutter local. Assim você vê as telas reais, não os mockups.
