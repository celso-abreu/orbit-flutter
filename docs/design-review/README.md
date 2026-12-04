# Capturas do Orbit (app em execução)

As imagens desta pasta saem do **próprio app**, renderizadas pelo Flutter com
`flutter test --update-goldens` — mesmos widgets, tokens, fontes e ícones de
produção. Não são mockups.

- `capturas/` — 41 PNGs gerados pelo workflow
  [`.github/workflows/design-captures.yml`](../../.github/workflows/design-captures.yml)
  a partir de [`apps/orbit_flutter/test_preview/capture_ui_test.dart`](../../apps/orbit_flutter/test_preview/capture_ui_test.dart).
- `00-capturas-indice.png` — índice com legenda de todas as telas.
- `relatorio/orbit-dossie.pdf` (e o `.html` equivalente) — dossiê de interface:
  inventário, tokens, contraste medido, pranchas e problemas priorizados,
  feito para análise por outra IA.

## Como regerar

```bash
cd apps/orbit_flutter
flutter pub get
flutter test test_preview --update-goldens
```

No GitHub, o workflow roda a cada push que toque `test_preview/` ou o próprio
workflow, publica o artifact `orbit-design-captures` e devolve os PNGs em
`docs/design-review/capturas/`.

## O que é falso no arnês

Só os serviços externos: `OrbitAuthService` em memória (no lugar do Firebase) e
um `ConversationStore` em memória (no lugar do `SharedPreferences`). O tema, o
shell, a navegação, os textos e os estados são os de produção.

## Defeitos visíveis nas capturas

1. **Filtro de Conectores corta o último chip no celular**
   (`14-conectores-mobile.png`): a faixa de `ChoiceChip` rola, mas sem
   indicador de continuidade — "Arquivos e conteúdo" aparece cortado no meio da
   palavra.
2. **SnackBar cobre o composer** (`19-anonimo-desktop.png` e
   `19-anonimo-mobile.png`): o aviso do modo anônimo fica sobreposto à barra de
   entrada, que é o alvo mais próximo do aviso.
3. **Linhas da lista de conectores desalinham no celular**
   (`14-conectores-mobile.png`): descrição em três linhas empurra o botão
   "Conectar" para o centro vertical de cada linha, então os botões não formam
   coluna.
4. **Título longo cortado com reticências** (`06-conversa-mobile.png`): em
   390 px o nome da conversa perde o final; não há como ver o título completo.

## Fora do escopo das capturas

O arnês não cobre: captura/upload de arquivos reais (o `file_picker` depende de
plataforma), login Google de verdade, e os diálogos nativos de
renomear/excluir. Esses fluxos continuam cobertos pelos testes de widget em
`apps/orbit_flutter/test/`.
