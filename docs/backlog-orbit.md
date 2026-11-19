# Orbit — tabela de atualizações

Versão inicial · 18/11/2026 · Planejamento para o [PR #14](https://github.com/celso-abreu/orbit-flutter/pull/14) e as próximas versões.

O primeiro objetivo é **não perder gigabytes nem o histórico quando o usuário interrompe um download ou atualiza o APK**. O relato do POCO X7 confirma que o download voltou a zero; o código explica a perda do parcial, mas não indica por que o aparelho desligou.

- **P0:** pacote recomendado para a próxima atualização de Modelos locais.
- **P1:** próxima rodada, depois de validar a retomada no aparelho.
- **P2:** proposta para avaliar; não faz parte da correção atual.

“Hoje” descreve a situação atual; “validar” diz como decidir se uma alteração está pronta. O [roteiro de manutenção](../CONTRIBUTING.md) define como registrar o andamento. O chat local deve continuar disponível **sem conta**, e nenhum peso deve ser baixado sem ação do usuário. Login, conversas locais e autorizações Google continuam separados; os pesos ficam fora do APK.

| ID | Prioridade | Atualização | O que temos hoje | Como validar |
| --- | --- | --- | --- | --- |
| DL-01 | P0 | **Guardar o download parcial** | O app guarda os bytes sincronizados e restaura o estado sem rede. Falta teste no aparelho. | Interromper o 3B, reiniciar e ver **Retomar download** com os bytes já gravados, sem iniciar tráfego sozinho. |
| DL-02 | P0 | **Pedir só os bytes restantes** | O plugin valida o intervalo e conserva o arquivo se a resposta for incompatível. Falta conferir a CDN real. | Retomar com `Range` e conferir o intervalo, o tamanho e o SHA‑256 final. Se o servidor ignorar o intervalo ou a revisão mudar, não anexar bytes nem apagar silenciosamente o download. |
| DL-03 | P0 | **Retomar a preparação sem baixar de novo** | O original completo fica disponível para revalidação e preparo offline. A saída incompleta é refeita. | Desligar durante **Preparando**. Reabrir offline, retomar a conversão a partir do original salvo e instalar só após concluir. |
| DL-04 | P0 | **Pausar sem apagar; descartar com confirmação** | **Cancelar** conserva o parcial e **Descartar download** confirma antes de removê-lo. Uma leitura bloqueada ainda pode atrasar o cancelamento. | Pausar com a rede travada, recuperar o controle da tela e conseguir retomar depois. **Descartar** libera apenas o parcial escolhido. |
| DL-05 | P0 | **Mostrar espaço livre e necessário antes de baixar** | O plugin desconta os bytes salvos; o cartão ainda não mostra o espaço livre nem quanto falta liberar. | Mostrar tamanho do download, espaço estimado da preparação e quanto falta liberar. Na retomada, considerar os bytes válidos que já ocupam disco. |
| DL-06 | P0 | **Mostrar bytes, fase e próxima ação** | O cartão indica bytes salvos e a próxima ação. Durante a instalação ainda mostra apenas fase e percentual. | Exibir **1,3 GB de 2,22 GB**, **Pausado**, **Verificando**, **Preparando** ou **Pronto**, conforme o estado real. Após falha, indicar se é possível retomar. |
| MD-01 | P0 | **Não ativar instalações incompletas** | A saída preparada só fica disponível após renomear, mas a listagem considera instalado um arquivo final não vazio. | Interromper a gravação e simular um arquivo final truncado. Nenhum arquivo parcial é selecionável; um modelo antigo válido continua no catálogo. |
| APK-01 | P0 | **Verificar a assinatura antes de distribuir o APK** | Os novos builds verificam a assinatura, registram o certificado e avisam quando usam chave temporária. | Comparar o pacote e o certificado do APK anterior e do novo. Se forem incompatíveis, avisar antes da instalação. Manter a mesma chave nas próximas versões distribuídas. |
| APK-02 | P0 | **Testar atualização por cima sem perda de dados** | Modelos e conversas ficam em armazenamento privado. Ainda falta verificar essa troca de APKs no aparelho. | Instalar uma versão compatível por cima com o 3B já pronto. Abrir sem baixar de novo, manter a seleção e verificar o histórico de convidado e o da conta separadamente. |
| QA-01 | P0 | **Testar o downloader Android, não só o progresso simulado** | O CI roda cenários Java de interrupção, respostas HTTP simuladas e reuso offline, além dos testes Flutter e da conversão nativa. | Automatizar corte de conexão, intervalo inválido, resposta completa para uma retomada, pouco espaço e hash incorreto com arquivos de teste; cobrir contadores acima de 2 GB. |
| QA-02 | P0 | **Validar o 3B oficial no POCO X7** | O CI compilou o motor ARM64; ainda não é um teste com os pesos oficiais no aparelho. | Completar retomada após reinício e recuperação durante a preparação. Entrar **sem conta**, colocar em modo avião, conversar, parar uma resposta e reabrir sem perder o modelo. |
| DL-07 | P1 | **Esperar por Wi‑Fi sem gastar dados móveis por surpresa** | A página recomenda Wi‑Fi, mas não há escolha de rede na tela. | Sair do Wi‑Fi durante o download, ver **Aguardando Wi‑Fi** com o progresso salvo e só usar dados móveis após autorização explícita. |
| DL-08 | P1 | **Dar respostas diferentes para falhas diferentes** | A mensagem de conexão é genérica para várias falhas. | Mostrar instruções específicas para rede indisponível, arquivo inválido, pouco espaço e falha no preparo. Exibir **Retomar** ou **Tentar de novo** conforme a ação possível. |
| DL-09 | P1 | **Acompanhar o download ao sair da tela** | O progresso fica na página de modelos e o download depende do processo do app. | Primeiro, mostrar um atalho de progresso no app. Depois, validar transferência em segundo plano com notificação no Android; se o processo parar, conservar o parcial. |
| MD-02 | P1 | **Listar o que ocupa armazenamento** | Os cartões mostram o tamanho do download, não os bytes instalados ou parciais no dispositivo. | Identificar espaço de cada modelo pronto e cada parcial. Remover um sem apagar conversas nem arquivos de outros modelos. |
| MD-03 | P1 | **Conversar enquanto outro modelo baixa** | A fila do plugin e o estado de ocupado bloqueiam o chat com um modelo ativo durante a instalação. | Usar o 3B instalado enquanto o 7B apenas baixa. Continuar protegendo o processamento pesado de preparação e inferência contra disputa de recursos. |
| MD-04 | P1 | **Distinguir download de requisito de RAM** | Tamanho de arquivo e recomendações já aparecem, mas não há medição no POCO X7. | Publicar resultados por modelo, incluindo os que não rodaram bem. Manter o 10B como experimental e não chamar expansão de RAM de memória física. |
| CH-01 | P1 | **Medir a experiência real do chat 3B** | O CI testa o motor com um modelo sintético, sem medir desempenho no celular. | Registrar tempo até o primeiro texto, velocidade, pico de memória e estabilidade em vários turnos com prompts curtos em português, offline e no mesmo aparelho. |
| CH-02 | P1 | **Distinguir carregamento do modelo de geração** | A resposta é transmitida em fluxo, mas carregar o modelo pode demorar antes do primeiro texto. | Mostrar **Carregando modelo** antes da geração e **Escrevendo** depois. **Parar resposta** funciona nas duas fases e libera o próximo envio. |
| CH-03 | P1 | **Explicar os limites do contexto local** | O motor usa contexto de 1.024 tokens e saída de até 128; turnos antigos podem ficar de fora. | Uma entrada longa recebe orientação sem perder o rascunho. Uma resposta que atingir o limite é identificável sem dar a impressão de travamento. |
| CH-04 | P1 | **Avisar sobre anexos antes de enviar** | O chat local aceita texto; o fluxo avisa sobre anexos ao tentar enviar. | Com modelo local ativo, informar a limitação no seletor ou no compositor antes de escolher arquivos. Não enviar conteúdo de anexos nem conectores ao modelo. |
| CH-05 | P1 | **Não perder toda a resposta se o app fechar** | O turno inicial é salvo; o texto recebido é gravado ao terminar ou parar a geração. | Fechar o app no meio de um turno comum e restaurar o último trecho salvo como incompleto. Confirmar que o **chat anônimo** continua fora do histórico. |
| UI-01 | P1 | **Facilitar o primeiro acesso ao Falcon3** | O atalho permite escolher um modelo, e a tela inicial pode estar no chat de demonstração. | Quem entra **sem conta** identifica que está em demonstração, acha o 3B recomendado e vê quando o modelo está pronto para uso offline. |
| UI-02 | P1 | **Testar os controles com texto grande e leitor de tela** | O app já usa semântica e tokens de acessibilidade; os novos estados precisam dos mesmos cuidados. | Em tela estreita com fonte ampliada e TalkBack, alcançar **Pausar**, **Retomar** e **Descartar** e entender o estado sem depender de cor. |
| HI-01 | P1 | **Exportar e importar histórico local manualmente** | O histórico fica no app; não há sincronização nem exportação. | Exportar só o perfil atual e importar com prévia e tratamento de duplicatas. Não incluir conversas anônimas, credenciais ou pesos. A importação nunca sobrescreve sem consentimento. |
| HI-02 | P1 | **Lembrar a escolha de continuar sem conta** | A escolha de convidado vale para a sessão atual. | Oferecer lembrar a escolha; reabrir offline no mesmo perfil se houver consentimento e ainda permitir entrar com Google depois pelo menu. Não misturar históricos. |
| QA-03 | P1 | **Mostrar diagnóstico útil sem expor conteúdo privado** | As falhas são exibidas como mensagens; falta uma forma simples de comunicar fase, versão e erro. | Permitir copiar um resumo local com fase, modelo, versão e erro sem incluir conversas, e-mail, tokens ou URLs assinadas. |
| APK-03 | P1 | **Identificar a versão do APK e conferir o artefato publicado** | O upload passou a ser obrigatório e o artefato inclui a versão, o commit e o checksum. A identificação dentro do app ainda é pendente. | Mostrar versão e número do build em **Sobre**. Um build anunciado para download precisa ter APK, informações da versão e checksum; CI não deve sinalizar entrega se faltar o arquivo. |
| MD-05 | P2 | **Importar um GGUF oficial que já está no aparelho** | A instalação usa o botão de download do catálogo. | Escolher um arquivo pelo seletor do sistema e conferir tamanho, revisão aplicável e SHA‑256 antes de preparar. Rejeitar arquivos incompatíveis. |
| MD-06 | P2 | **Atualizar um modelo sem invalidar o que já funciona** | Catálogo e saída preparada têm revisões fixadas na versão do app. | Se sair uma revisão, mostrar a opção de atualizar. O modelo antigo fica disponível até o novo ser verificado e instalado; não baixar sozinho. |
| MD-07 | P2 | **Reduzir a necessidade de espaço temporário** | A preparação guarda origem e saída simultaneamente. | Testar uma estratégia de menor espaço com o 3B oficial, incluindo desligamento durante a preparação. Só reduzir o requisito se a integridade e a recuperação continuarem funcionando. |
| CH-06 | P2 | **Reduzir espera entre mensagens sem pressionar a RAM** | O motor abre o modelo e cria o contexto a cada geração. | Medir ganho e pico de memória antes de manter o modelo aberto. Liberar os recursos ao trocar de modelo e ao receber pressão de memória. |
| CT-01 | P2 | **Deixar a tela de conectores mais clara sobre consentimento** | Login Google e autorizações de leitura são separados; conectar não faz o chat ler esses dados. | Antes de conectar, explicar o que será autorizado. Após desconectar, mostrar o estado correto e preservar o acesso de convidado. |
| PC-01 | P2 | **Usar a mesma conta no navegador do PC** | O login Google Web não é implementado nesta versão. | Validar login Web no mesmo projeto Firebase e deixar explícito que isso não sincroniza históricos nem habilita o Falcon3 local no navegador. |
| PC-02 | P2 | **Avaliar um motor local para PC** | O motor embutido deste PR é Android ARM64. | Escolher um alvo desktop e demonstrar geração offline com pesos compatíveis, sem interferir no APK nem prometer suporte às demais plataformas. |

## Andamento — ciclo 01

| Fase | Itens | Estado |
| --- | --- | --- |
| Repositório | APK-01, APK-03 | Verificação automatizada e dados de entrega no CI. Ainda faltam comparar o APK já instalado e mostrar a versão no app. |
| Atualização em aparelho | APK-02, QA-02 | Pendente: instalar por cima com assinatura compatível, verificar histórico e validar o 3B offline no POCO X7. |
| Retomada no app | DL-01, DL-02, DL-03, QA-01 | Implementada, com testes sintéticos e de interface. Falta confirmar o download e o preparo offline com o 3B oficial no POCO X7. |
| Após a retomada | DL-04, DL-05, DL-06, MD-01 | Melhorar a pausa com rede travada, os avisos de espaço e progresso e a verificação da instalação. |

## Primeiro pacote recomendado

1. **Recuperação:** `DL-01` a `DL-04` e `MD-01`. Priorizar retomar bytes já salvos e reutilizar o download completo se a conversão for interrompida.
2. **Tela:** `DL-05` e `DL-06`. Mostrar espaço, progresso persistido e o efeito de cada ação.
3. **Entrega:** `APK-01`, `APK-02`, `QA-01` e `QA-02`. Verificar a atualização por cima, automatizar os casos de interrupção e registrar o resultado no POCO X7. Se o aparelho ainda não tiver sido testado, marcar como pendente, mesmo com o CI verde.

**Fora deste pacote:** download em segundo plano, exportação, login Web e suporte local no PC. Os modelos já instalados não precisam mudar de formato para corrigir a retomada.

Referências do projeto: [Modelos locais e teste em modo avião](local-models.md), [Arquitetura](ai/ARCHITECTURE.md) e [build e assinatura no README](../README.md#builds-pelo-github-actions).
