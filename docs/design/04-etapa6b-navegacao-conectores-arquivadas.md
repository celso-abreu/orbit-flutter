# Etapa 6b: navegação, Conectores e Arquivadas

Continuação da Etapa 6 (aprovada). Decisões da rodada 3:

- barra lateral + rail no tablet;
- Conectores sem mensagens técnicas;
- Arquivadas;
- teste automatizado de "Reduzir movimento";
- borda do composer em repouso com 3,80:1;
- título "Pergunte o que quiser.";
- Início centrado na vertical a partir de 600 dp.

## O que mudou e por quê

Os itens referem-se à auditoria (`01-auditoria.md`).

| Item | Antes | Agora |
|---|---|---|
| C1 bordas | Card com contorno em cada linha, grupo e estado vazio | Separação por tom: barra e listas em `surfaceRaised` sobre a base. Linha fina só **entre** itens do mesmo grupo |
| C2 listas | Três padrões (linha da barra, card de conector, card de arquivada) | Um só: `OrbitListRow` dentro de `OrbitListGroup`, mais `OrbitSectionLabel` e `OrbitEmptyState` |
| C3 seleção | Fundo invertido + ✓ | Superfície mais clara (pílula), sem ✓, sem âmbar. O estado vai para o `Semantics(selected)` |
| C4 ícones decorativos | 💬 em cada conversa e ícone de arquivo em cada arquivada | Removidos. Ficam só ícones que identificam algo (destinos e logos dos serviços) |
| C6 títulos duplicados | "Conectores" + "Serviços Google"; "Conversas arquivadas" duas vezes | Um título por tela, na barra do app |
| C7 alvos de toque | Avatar da conta 36 px, chips 38 px | Conta com 48–56 px; chips removidos; botões e menus com ≥ 48 px |
| N1 entradas repetidas | "Novo chat" ×3, Conectores ×4 | Uma entrada por destino na barra. O rail é a mesma barra recolhida. O atalho do composer para Conectores continua (é contextual) |
| N2 conta ×3 | Avatar na AppBar, no cabeçalho do desktop e um rodapé não clicável | Só no rodapé da barra (ou na base do rail), e agora é o menu da conta |
| N3 restaurar | Restaurar levava ao Início | A pessoa continua em Arquivadas, com snackbar "Conversa restaurada · Abrir" |
| N4 arquivada não abria | Linha sem ação | Tocar abre uma **prévia somente leitura** (as 3 últimas perguntas) com "Restaurar e abrir" e "Excluir". Ler é uma escolha explícita |
| N5 Recentes | Lista corrida | Agrupadas por período (Hoje, Ontem, Últimos 7 dias, Últimos 30 dias, Mais antigas). Arquivadas usa os mesmos grupos (`groupByRecency`) |
| N6 nomes | "Arquivados", "Conversas arquivadas" | Glossário: **Arquivadas** e **Nova conversa** |
| X desfazer | Arquivar sem volta | Snackbar "Conversa arquivada · Desfazer". A gaveta fecha antes, para o snackbar não ficar atrás do scrim |
| X densidade de Conectores | Busca + 4 chips + 2 seções para 8 itens | Busca como único controle. Os conectados sobem para uma seção própria. O "(somente leitura)" repetido 8 vezes virou uma frase na introdução |
| X mensagens técnicas | `$error`, `PlatformException.message`, "OAuth Google não configurado… GOOGLE_SERVICES_JSON_BASE64" no snackbar | Frases em português simples. O detalhe técnico vai só para `debugPrint` |
| X Semantics duplicado | `Semantics(button)` + `tooltip` lendo duas vezes | Cada linha tem um rótulo só (`semanticLabel`, com o texto visual em `ExcludeSemantics`). Os botões de linha dizem o alvo ("Conectar Gmail", "Restaurar Plano de viagem", "Ações da conversa X") |

### Layout por largura (classes de janela M3)

| Largura | Navegação | Barra superior |
|---|---|---|
| < 600 (celular) | Gaveta com `OrbitSidebar`, aberta pelo menu ou pelo arrasto da borda | `AppBar` |
| 600–839 (tablet) | `OrbitRail` (80 dp); o menu abre a mesma barra como gaveta | `_WorkspaceHeader` |
| ≥ 840 (desktop) | Barra fixa (304 dp), que recolhe para o rail | `_WorkspaceHeader` |

A barra e o rail pintam por baixo da barra de status. Só o conteúdo recua.

### Pedidos da rodada 3

- **Borda do composer em repouso:** `lineStrong`, 3,80:1 sobre a base (antes 1,46:1). Atende WCAG 1.4.11.
- **Título:** "Pergunte o que quiser.". Os testes foram atualizados (2 em `auth_gate_test.dart`, 6 em `widget_test.dart`).
- **Início centrado a partir de 600 dp:** no celular continua ancorado embaixo, perto do polegar.
- **Reduzir movimento:** ganhou `test/reduce_motion_test.dart`, com 4 testes:
  - `OrbitMotion.of` zera durações;
  - o indicador gira normalmente;
  - com movimento reduzido, o indicador fica parado e a árvore assenta;
  - no app inteiro, a resposta aparece completa aos 200 ms (sem revelação palavra por palavra), sem indicador, e nada continua animando depois de 1 s.

### Bug real encontrado pelo teste de "Reduzir movimento"

Com movimento reduzido, `OrbitMotion.of` zera as durações. Com `Duration.zero`, o `AnimatedSize` do Flutter dispara a asserção "RenderAnimatedSize was mutated in its own performLayout" no composer, ao enviar uma mensagem. Quem usa "Remover animações" no Android caía nesse caminho.

Correção: `OrbitAnimatedSize` (`lib/ui/components/`). Com duração zero, ele mostra o filho direto, no tamanho final. Agora é usado no composer e no aviso anônimo. O teste do app inteiro cobre o caso.

### Ajustes feitos depois de ver as capturas

1. **"Conectar" em âmbar ×8 → botão tonal neutro.**
   - Oito ações âmbar na mesma tela diluíam o acento, que fica reservado para o composer, o foco, a atividade e a ação principal de um diálogo.
   - Texto 12,58:1 sobre `surfacePressed`. Desabilitado, continua pílula (4,62:1).
2. **"Conectado" cinza parecia um "Conectar" desabilitado** (captura 14, durante uma conexão).
   - Agora o status tem a cor `success` (9,67:1 sobre `surfaceRaised`) e um ponto. O texto continua, então o estado não depende só da cor.
3. **Tablet: faixa escura acima do rail.** O rail não cobria a barra de status. Corrigido.

## Arquitetura

- **Saíram de `main.dart`** (2.802 → ~1.460 linhas):
  - `OrbitPage` (`lib/ui/navigation/`);
  - `GoogleConnector`/`googleConnectors` (`lib/models/`);
  - barra/rail (`lib/ui/screens/shell/`);
  - Conectores e Arquivadas (`lib/ui/screens/connectors|archive/`);
  - menu da conta e listas (`lib/ui/components/`).
- **O estado continua no shell.** As telas recebem dados e callbacks.
- **Novos no shell:** `_setArchived`, `_restoreAndOpen` e `_showUndoableSnackBar`.
- **Testes de fluxo de celular** agora rodam em 412 × 892.
  - Antes rodavam no padrão do `flutter_test` (800 × 600), que com a 6b virou layout de tablet.
  - Um teste novo cobre o tablet (rail, destinos, "Voltar", barra aberta pelo menu).
  - Os testes de `auth_gate_test.dart` continuam em 800 × 600 e encontram o menu da conta no rail.

## Capturas

Em `docs/design/screenshots/etapa6b/` (01–09 refeitas com as mudanças; 10–23 novas):

| Arquivo | O que mostra |
|---|---|
| `07_inicio_tablet.png` | Rail + Início centrado na vertical |
| `08_conversa_desktop.png` | Barra lateral nova, fixa |
| `10_navegacao_celular.png` | Gaveta: destinos, Recentes por período, seleção em pílula, conta no rodapé |
| `11_tablet_conectores.png` | Rail com "Conectores" selecionado |
| `12_tablet_barra_aberta.png` | Menu do rail abre a barra completa |
| `13_conectores_celular.png` | Conectores: introdução, busca, dois grupos tonais |
| `14_conectores_estados.png` | Conta conectada, "Conectado", "Conectando" e "Conectar" desabilitado |
| `15_conectores_aviso.png` | Google indisponível: aviso em linguagem simples |
| `16_conectores_texto_grande.png` | 200%: o botão desce para baixo do texto |
| `17_arquivadas_celular.png` | Arquivadas por período, "Restaurar" na linha |
| `18_arquivadas_previa.png` | Prévia somente leitura |
| `19_arquivadas_restaurada.png` | Restaurada: continua na tela, snackbar "Abrir" |
| `20_arquivadas_vazia.png` | Vazia: explica como arquivar |
| `21_arquivar_desfazer.png` | Snackbar "Desfazer" |
| `22_desktop_arquivadas.png` | Desktop: barra fixa + Arquivadas |
| `23_desktop_rail.png` | Desktop com a barra recolhida para o rail |

`etapa6/` fica como registro do que foi aprovado na Etapa 6.

## Validação

**Validado (com evidência):**

- CI (Flutter 3.50): `flutter analyze` com 0 erros e 0 warnings (31 infos). Os resultados dos testes estão no PR.
- Contrastes calculados (WCAG 2.x):

| Par | Contraste |
|---|---|
| borda do composer em repouso | 3,80 |
| "Conectar" (`contentPrimary`/`surfacePressed`) | 12,58 |
| "Conectar" desabilitado | 4,62 |
| "Conectado" (`success`/`surfaceRaised`) | 9,67 |
| subtítulos de linha (`contentSecondary`/`surfaceRaised`) | 8,95 |
| rótulos de grupo discretos (`contentTertiary`/`surfaceRaised`) | 5,78 |

- Texto a 200% em Conectores e no Início sem overflow nas capturas.

**Pendente (não validado):**

- TalkBack em aparelho real: ordem de foco, anúncio do snackbar com ação e da prévia.
- OLED real, para conferir o tom da barra vs. a base (diferença sutil por decisão: separação por tom).
- Tablet em paisagem e celulares em paisagem (~850 × 390, que caem em "expanded").
- Os conectores autorizados continuam só em memória (somem ao reiniciar). É uma limitação registrada; não foi inventado backend.
- A tela de login ainda usa o legado e mostra o motivo técnico de indisponibilidade do Google. Fica para a próxima etapa.

## Próximo passo sugerido

Login (última tela no legado), depois remover `OrbitAppleTokens`, `analyze-diagnostics.yml` e `design-screenshots.yml` antes do merge.
