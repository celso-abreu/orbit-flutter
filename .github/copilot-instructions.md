# Instruções para o GitHub Copilot

Siga `AGENTS.md` na raiz do repositório (comandos, convenções, protocolo e limites).

Pontos que mais afetam sugestões:

- Código do app em `apps/orbit_flutter/`; strings de UI em português do Brasil.
- Use `OrbitAppleTokens` para cores, tipografia e tamanhos.
- Não sugira novas dependências nem escopos Google de escrita.
- Prefira alterações pequenas e localizadas; não reescreva `main.dart` inteiro.

Regras permanentes:

- Separação estrita: Tudo que for exclusivo do Codespace (scripts locais, logs, APKs gerados) deve ficar APENAS dentro de `.workspace_local/`. Nunca deixe arquivos auxiliares soltos nas pastas reais do repositório.
- Builds de APK: Ao pedir 'gerar apk debug' ou 'gerar apk release', execute `./.workspace_local/build_apk.sh [modo]` e informe o caminho do arquivo em `.workspace_local/`.
- Fluxo automático de PR: Sempre que concluir alterações no código (ou quando o usuário pedir para finalizar/enviar), verifique com `git status` se `.workspace_local/` e `*.apk` estão ignorados, crie uma branch limpa a partir da `main` (ex: `chore/workspace-setup` ou `feat/descricao`), adicione apenas os arquivos reais do repositório, faça commit, envie com `git push -u origin <branch>` e abra o Pull Request direto para a `main` executando `gh pr create --base main --fill`.
