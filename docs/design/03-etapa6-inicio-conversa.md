# Etapa 6: Design system e redesign de Início/Conversa

Direção aprovada: **A · Órbita Privada** (ver `02-pesquisa-e-direcao.md`). Esta etapa implementa **uma** tela representativa (Início/Conversa) e a base do sistema. As outras telas (barra lateral, conectores, arquivadas, login) ficam para depois da aprovação.

## O que foi feito

| Área | Entrega |
|---|---|
| Tokens | `OrbitColors` (`ThemeExtension`, só `dark`, pronto para `light`), `OrbitType`, `OrbitSpace`, `OrbitRadius`, `OrbitSize`, `OrbitBreakpoints`, `OrbitMotion`; `buildOrbitTheme()` cobre botões, campos, menus, diálogos, chips, snackbar, tooltip, drawer e scrollbar |
| Fontes | Instrument Sans (400/500/600 + display largura 92) e JetBrains Mono 500, instâncias estáticas das variáveis do google/fonts, OFL, cerca de 470 KB no total |
| Componentes | `OrbitMark` e `OrbitActivity`, `OrbitComposer` e `OrbitSendButton`, `OrbitUserMessage` e `OrbitAssistantMessage`, `OrbitStarterList`, `OrbitReadout`, `OrbitAnonymousBanner`, `OrbitAnonymousToggle` |
| Telas | `OrbitWelcome` e `OrbitConversationView` em lib/ui/screens/home. O estado continua no shell |
| UX corrigida | O composer continua editável durante a geração e o botão vira "Parar". Há um único indicador de carregamento (o arco no fim do texto). A rolagem automática acompanha o fim só se a pessoa estiver lá; se não, aparece "Novas mensagens". O modo anônimo tem aviso persistente (antes era um snackbar de 2 s) e forma própria: tracejado, órbita vazia e texto. Erros mostram mensagens em linguagem simples, sem `$error` cru. As ações da conversa (renomear, arquivar, excluir) agora também aparecem no celular |
| Oculto | Microfone, câmera e galeria, até existirem de verdade |
| Bug encontrado pelas capturas | Ao abrir o app com histórico salvo, "Recentes" ficava vazio até alguma interação (listas calculadas fora do `FutureBuilder`). Foi corrigido e ganhou teste de regressão |
| Ponte legada | `OrbitAppleTokens` agora aponta para a paleta nova, para as telas não migradas não destoarem |

## Capturas (geradas no CI, Flutter 3.50, fontes reais)

Em `docs/design/screenshots/etapa6/`:

| Arquivo | O que mostra |
|---|---|
| `01_inicio_celular.png` | Início em um Android de 412 × 892 dp |
| `02_inicio_ponto_de_partida.png` | Ponto de partida tocado: preenche o composer, que mostra o foco âmbar |
| `03_inicio_anonimo.png` | Modo anônimo: pílula, órbita tracejada, leitura "Não salva", aviso e composer tracejado |
| `04_conversa_gerando.png` | Geração em andamento: arco no fim do texto, composer editável com rascunho e botão Parar |
| `05_conversa_concluida.png` | Conversa concluída |
| `06_inicio_texto_grande.png` | Texto a 200%, sem overflow; o display é limitado a 1,5× |
| `07_inicio_tablet.png` | 800 × 1280 (medium): coluna de 720 dp |
| `08_conversa_desktop.png` | 1280 × 800 (expanded): barra lateral fixa (ainda a legada, com a paleta nova) |
| `09_composer_estados.png` | Composer: vazio, foco, com texto, com anexos, gerando e anônimo |

Para regerar: `flutter test test/screenshots --update-goldens --dart-define=ORBIT_SCREENSHOTS=true`.

## Validação

**Validado (com evidência):**

- `flutter analyze`: 0 erros e 0 warnings (37 infos, a maioria legada). `flutter test`: todos os testes passam, incluindo 4 novos (pontos de partida, composer editável, aviso anônimo persistente e histórico na barra lateral).
- Contraste WCAG 2.x calculado para as combinações novas:

| Combinação | Contraste |
|---|---|
| Placeholder anônimo | 4,84 |
| Texto digitado no anônimo | 13,17 |
| Pílula "Anônimo" | 8,10 |
| Tracejado | 10,41 |
| Ícone de enviar | 10,08 |
| Ícone de parar | 16,94 |
| Balão do usuário | 14,29 |
| Etiqueta de anexo | 7,16 |
| Leitura de estado | 6,22 |
| Pontos de partida | 9,64 |
| Foco do composer | 10,08 |

  Todos ficam ≥ 4,5:1 para texto e ≥ 3:1 para elementos de interface.
- Alvos de toque de 48 dp em todos os botões do composer, da barra superior e dos pontos de partida (com 52 dp).
- Texto a 200% renderiza sem overflow (captura 06).
- Layouts compact, medium e expanded renderizados (capturas 01, 07 e 08).

**Pendente ou decisão consciente:**

- A borda do composer em repouso (`hairline` sobre `base`) tem 1,46:1. O campo é identificável pelo placeholder e pelos ícones (≥ 4,8:1), e a borda forte aparece no foco (10,08:1), como no mockup aprovado. Se preferir uma conformidade estrita ao critério 1.4.11 também em repouso, basta trocar por `lineStrong` (3,80:1).
- Ainda não foi testado com TalkBack em aparelho real, nem em tela OLED real (tom quente da base).
- "Reduzir movimento" foi implementado (o arco para, as transições viram corte ou só fade), mas não ganhou captura nem teste dedicado.
- No tablet (07), ancorar o conteúdo embaixo deixa um vazio grande no alto. Isso é coerente com o "ancorado no polegar", mas vale revisar quando a barra lateral virar rail no medium (Etapa 6b).
- Mensagens de erro dos conectores ainda mostram o erro cru e serão tratadas com a tela de Conectores.
- O título do início foi mantido como "O que devemos criar?" (é texto de teste e do produto). O mockup sugeria "Pergunte o que quiser.", que pode ser trocado se você preferir.

## Checklist §11 (Início/Conversa)

| Item | Status |
|---|---|
| Tokens centralizados, sem hex em widget novo | ✔ |
| Estados vazio, foco, com texto, anexos, gerando, anônimo, erro e carregando | ✔ (capturas 01–05 e 09; erro e carregando com tokens) |
| Movimento 4: no máximo uma animação contínua por tela, sem overshoot | ✔ (só o arco durante a geração) |
| Reduzir movimento respeitado | ✔ código · ⏳ sem teste dedicado |
| Contraste AA calculado | ✔ (exceto a borda em repouso, acima) |
| Alvos ≥ 48 dp | ✔ |
| Texto escalável | ✔ 200% |
| Responsivo | ✔ 412, 800 e 1280 renderizados |
| Funcionalidade preservada (Keys, envio, parar, voltar, anônimo, anexos, conectores) | ✔ testes |
| Sem dependência nova | ✔ |
