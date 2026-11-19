# Manutenção do Orbit

Use o [backlog](docs/backlog-orbit.md) como fila de trabalho. Cada item tem um ID, uma prioridade e um critério de aceite. O objetivo de cada ciclo é entregar uma mudança testável, não fechar toda a tabela de uma vez.

## Como conduzir um ciclo

1. **Triar.** Registre o APK ou commit, o aparelho, a versão do Android e os passos para reproduzir. Para Modelos locais, inclua o porte (3B, 7B ou 10B), se havia internet e a fase em que ocorreu a falha. Use mensagens de teste; não anexe conversas privadas, tokens ou arquivos de assinatura.
2. **Limitar o escopo.** Selecione os IDs do backlog que serão trabalhados e diga o que fica de fora. Identifique se a mudança toca instalação, histórico, login ou modelos já gravados.
3. **Validar o PR.** Registre o que foi realmente testado. Os checks devem cobrir documentação, análise, testes Flutter, testes do motor com pesos sintéticos e o APK Android. Uma build verde não substitui teste com o modelo oficial no aparelho.
4. **Entregar e acompanhar.** Aponte para o APK do run do PR, não para a release pública. Compare a assinatura antes de orientar uma atualização por cima. Depois do teste no aparelho, registre o resultado e atualize a prioridade dos itens restantes.

## Verificações no repositório

Da raiz:

```sh
python3 tools/check_docs.py
python3 tools/gen_project_map.py --check
python3 -m unittest discover -s tools -p 'test_*.py'
git diff --check
```

Para mudanças no aplicativo, use os comandos de [AGENTS.md](AGENTS.md) e o [roteiro de teste do Falcon3](docs/local-models.md). Não coloque pesos ou APKs na branch de código. Chaves de assinatura e configurações locais não devem entrar no Git. O procedimento de assinatura está no [README](README.md#login-e-conectores-google) e é independente de entrar no app com Google.

## Antes de atualizar por cima

No ZIP do artefato dos novos builds, procure o APK, o relatório **apk-info.json** e o checksum `app-release.apk.sha256`. O relatório indica o ID do aplicativo, a versão, os commits, o tipo de assinatura e o SHA‑256 do certificado público. O **checksum do APK** muda quando o arquivo muda; o **SHA‑256 do certificado** identifica a chave que o assinou. Não compare um com o outro.

- Compare o `application_id`, a lista `signer_certificate_sha256` e o `version_code` do APK antigo com o novo. Para este projeto, uma atualização normal mantém o mesmo pacote e certificado, sem diminuir o código de versão. Para um APK antigo sem relatório, o Android SDK Build Tools tem `apksigner verify --print-certs` e `aapt2 dump badging` para inspecioná-lo.
- Se o novo APK estiver marcado `temporary`, não presuma que ele pode atualizar o anterior. Se a assinatura não corresponder, **não desinstale nem limpe os dados para contornar o erro**: isso apaga o histórico e os modelos. A publicação de um APK novo não recupera uma chave temporária antiga.
- Com APKs compatíveis, instale por cima e confira o modelo já preparado, a seleção e o histórico. Esse teste é o item **APK-02** do backlog; até ser feito no aparelho, fica pendente.

## Ordem do ciclo atual

**Repositório:** artefato obrigatório e verificável, identificação da assinatura, backlog e checklist de revisão. A permissão de escrita fica só no job Android, e as etapas de publicação pública continuam restritas à `main`.

**Aplicativo, próxima etapa:** `DL-01` a `DL-03` primeiro: guardar o parcial, baixar só o restante e reutilizar o arquivo verificado se a preparação for interrompida. Depois entram as ações de pausa/descarte e a indicação de espaço e progresso. O teste final começa pelo 3B no POCO X7 e não altera o acesso sem conta.
