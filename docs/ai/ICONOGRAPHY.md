# Iconografia do Orbit

## Análise das fontes fornecidas

Análise realizada em 16/11/2026 sobre os dois arquivos fornecidos pelo responsável pelo projeto.

| Fonte | Versão | Arquivo de origem | Glifos | Nomes de símbolos |
|---|---|---|---:|---:|
| Google Symbols | 2.878 | google-symbols.woff2 | 4.446 | 4.760 |
| Luminous Symbols | 1.068 | luminous-symbols.woff2 | 661 | 631 |

Glifos incluem caracteres auxiliares; os nomes vêm das substituições OpenType e podem conter aliases. Esses números não representam quantidades de ícones visuais únicos.

- **Luminous**: traços mais arredondados, apropriados à interface escura existente. Oferece navegação, chat, conteúdo, mídia, conta e privacidade.
- **Google Symbols**: catálogo mais amplo, usado para complementar as lacunas de Luminous, principalmente arquivar e restaurar.
- Os arquivos são fontes estáticas WOFF2. O app usa subconjuntos TrueType locais, compatíveis com Flutter nativo, em vez de tentar carregar fontes web ou depender de uma URL.
- Não foram usados logos do Gemini nem foram criadas ações para recursos que o app não possui.

### Comparação visual

![Comparação dos desenhos reais das duas fontes](icon-font-comparison.png)

Esta imagem é uma **comparação exploratória das fontes, não uma captura de tela do aplicativo**. Há candidatos na imagem que não foram aplicados, como pesquisa avançada e ajustes.

## Seleção aplicada

36 ícones nomeados em `OrbitIcons`, substituindo 54 ocorrências explícitas na interface:

| Área | Seleção |
|---|---|
| Navegação | Menu, voltar, painel lateral, busca, início, novo chat e conectores |
| Conversas | Balão de conversa, mais ações e anexos |
| Compositor | Adicionar conteúdo, câmera, galeria, arquivos, microfone, enviar e parar |
| Privacidade e conta | Incógnito, histórico desativado, pessoa, conta e cadeado |
| Feedback | Confirmar, sucesso, erro, limpar e busca sem resultados |
| Arquivadas | Arquivar, restaurar e excluir |
| Fallbacks dos conectores | E-mail, pasta, agenda, contatos, documento, planilha e vídeo; os logos oficiais continuam prioritários |

O modo anônimo mantém dois desenhos distintos: incógnito quando desativado e histórico desativado quando ativo, além da cor e do tooltip já existentes. Voltar e painel lateral respeitam a direção do texto.

### Tamanho e identidade

- Luminous: **33 ícones / 10.336 bytes**.
- Google Symbols: **3 ícones / 1.964 bytes**.
- Total das fontes incorporadas: **12.300 bytes**, antes da compressão do APK.
- Os arquivos WOFF2 completos (416.468 bytes somados) não são distribuídos junto do app.
- Tipografia, cores, tamanhos dos controles, símbolo do Orbit, marcas Google, tooltips, chaves dos testes, navegação e callbacks foram preservados.
- Não há pacote Dart novo nem requisição de rede para buscar ícones.

## Fonte de verdade e manutenção

- [Manifesto e hashes SHA-256 das fontes de origem](../../tools/orbit_icons.json).
- [Constantes IconData geradas](../../apps/orbit_flutter/lib/orbit_icons.dart).
- [Gerador e verificador das fontes](../../tools/build_icon_fonts.py).
- [Testes de assets e integração visual](../../apps/orbit_flutter/test/orbit_icons_test.dart).
- [Créditos e informação de autorização](../../apps/orbit_flutter/THIRD_PARTY_NOTICES.md).

A autorização para usar e redistribuir as duas fontes com o aplicativo e no repositório foi confirmada pelo responsável em 16/11/2026. Os avisos de copyright foram preservados. Não se presume uma licença Apache, SIL ou outra licença aberta para esses arquivos.

Para regenerar, obtenha novamente os dois originais fornecidos pelo responsável. O gerador exige os hashes exatos; não substitua silenciosamente por outra versão. A ferramenta é apenas de manutenção, não participa da instalação do app ou do build normal.

```sh
python3 -m pip install 'fonttools[woff]==4.68.0'
python3 tools/build_icon_fonts.py --sources /caminho/para/as/fontes-originais
python3 tools/build_icon_fonts.py --check
python3 tools/gen_project_map.py
python3 tools/check_docs.py
```

Para ampliar a seleção: escolha o glifo e seu Unicode na fonte original, atualize o manifesto, regenere os arquivos e use apenas as constantes estáticas de `OrbitIcons`. Não crie `IconData` dinamicamente: o build release faz tree shaking dos ícones.

## Verificação

- O verificador confere registro no pubspec, nomes de família, copyright, mapas Unicode exatos, contornos não vazios e limite de tamanho.
- Regenerar com os mesmos originais deve produzir os mesmos bytes.
- Os testes Flutter cobrem carregamento das duas fontes, compositor e menu, modo anônimo, navegação desktop, logos dos conectores e restauração de arquivadas.
- Ao validar no dispositivo, conferir os ícones em tela pequena e desktop, texto ampliado, tooltips/leitor de tela e contraste. A imagem acima não substitui esse teste.

## Correção do logo de Contatos — 16/11/2026

O SVG circular antigo foi substituído pela arte do redesign com degradê anunciado pelo Google em 02/11/2026. O arquivo é um PNG transparente recortado da imagem publicada, sem redesenho ou geração do logo. Os demais assets dos conectores e os ícones de fonte não foram alterados.

Contatos usa `Image.asset` a 24 px com proporção preservada; os demais logos continuam em `SvgPicture.asset`. A lista de testes passou a incluir todos os oito conectores, além de conferir que a tela usa o asset atualizado de Contatos. Referências e processamento estão nos [avisos de terceiros](../../apps/orbit_flutter/THIRD_PARTY_NOTICES.md).
