# AGENTS.md

Instruções para agentes de IA (Codex, Claude Code, Gemini CLI, Copilot e outros).
Fonte única de verdade: os demais arquivos de instrução apenas apontam para este.

## Projeto

Orbit: app Flutter/Dart (mobile e desktop) de chat com histórico local e conectores Google somente leitura.
As respostas do chat são **demonstrativas** (não há backend de IA).

- App: `apps/orbit_flutter/` (todos os comandos Flutter rodam aqui).
- Documentação para agentes: `docs/ai/`.
- Idioma da interface e das mensagens ao usuário: português do Brasil.

## Onde ler primeiro

| Preciso de... | Leia / rode |
|---|---|
| Localizar arquivos e módulos | `docs/ai/PROJECT_MAP.md` |
| Achar um símbolo com número de linha | `python3 tools/gen_project_map.py --stdout \| grep <nome>` |
| Entender fluxo, estado e decisões | `docs/ai/ARCHITECTURE.md` |
| Saber para que serve cada dependência | `docs/ai/DEPENDENCIES.md` |
| Direção visual, tokens e regras de UI | `docs/design/02-pesquisa-e-direcao.md` (só ao mexer em UI) |
| Auditoria de design e pendências | `docs/design/01-auditoria.md` |

`apps/orbit_flutter/lib/main.dart` tem ~100 KB. **Não leia o arquivo inteiro.** Ache o símbolo com o comando acima e leia só o intervalo de linhas necessário.

## Comandos

Do app, a partir de `apps/orbit_flutter/`:

```sh
flutter pub get
flutter analyze --no-fatal-infos   # mesmo comando do CI
flutter test
dart format lib test
```

Da raiz do repositório (Python 3, sem dependências):

```sh
python3 tools/gen_project_map.py --stdout   # índice de símbolos com linhas
python3 tools/check_docs.py                 # valida links, caminhos e símbolos da documentação
```

- O diretório `android/` **não é versionado**: o CI gera o runner com `flutter create`. Para rodar localmente, veja a seção "Desenvolvimento local" do `README.md`.
- Se Flutter/Dart não estiverem disponíveis no seu ambiente, não declare testes como aprovados. Faça push em branch/PR e use o resultado do workflow `builds` (`.github/workflows/flutter.yml`) como validação.
- O passo `dart format` do CI apenas formata e não falha. Rode-o localmente antes de commitar.

## Protocolo de trabalho

1. Identifique o objetivo da tarefa.
2. Localize apenas os módulos envolvidos (`PROJECT_MAP.md` e índice de símbolos).
3. Consulte as instruções relevantes (tabela acima).
4. Analise dependências e impactos antes de editar.
5. Faça a alteração mínima necessária. Não reescreva arquivos ou módulos inteiros.
6. Valide: `flutter analyze` e os testes pertinentes.
7. Registre mudanças arquiteturais relevantes em `docs/ai/ARCHITECTURE.md` (seção "Registro de decisões").
8. Atualize a documentação afetada e rode `python3 tools/check_docs.py`.

Para focar no que mudou recentemente, use `git diff --stat` e `git log --oneline -n 10` em vez de reler o projeto.

## Convenções do código

- Strings de UI em português, aspas simples no Dart.
- **Interface em migração para lib/ui** (aprovado em 2026-11): lib/ui/theme (tokens e `ThemeData`), lib/ui/components (widgets reutilizáveis) e lib/ui/screens (telas). Migre **uma tela por vez**, sem mudar regras de negócio. Código novo de UI não entra em `main.dart`.
- Nenhuma cor, tamanho de fonte, raio, espaçamento ou duração solta em widget: use os tokens do tema. `OrbitAppleTokens` (`lib/orbit_apple_tokens.dart`) é **legado** e só vale para as telas ainda não migradas.
- A Apple HIG e o Material 3 são régua de qualidade (alvos de toque ≥ 48 dp, contraste, texto escalável), não a identidade visual. Plataforma principal: Android; apenas tema escuro por enquanto, com tokens preparados para tema claro.
- Modelos em `lib/models/`, persistência em `lib/services/`.
- Acessibilidade é parte do contrato: mantenha `Semantics`, `OrbitAppleTokens.usesLargeText` e a redução de movimento (`OrbitMotion.of`/`OrbitMotion.reduced` no código novo, `OrbitAppleTokens.motionDuration` no legado) ao alterar widgets.
- Não renomeie as `Key(...)` usadas pelos testes (ex.: `composer-input`, `send-button`, `anonymous-chat-button`, `composer-add-menu`, `connectors-search-field`).
- Sem `print` (regra `avoid_print`); prefira `const` onde possível.

## Segurança e segredos

- Nunca versionar `google-services.json`, `GoogleService-Info.plist`, `key.properties`, keystores, senhas ou tokens. Eles vêm de GitHub Secrets (`GOOGLE_SERVICES_JSON_BASE64`, `ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_PASSWORD`, `ANDROID_KEY_ALIAS`).
- Escopos Google são somente leitura. Não adicione escopos de escrita.
- Tokens de autorização não podem ir para o histórico local nem para as respostas.

## Limites

- Não adicione dependências sem necessidade clara e sem atualizar `docs/ai/DEPENDENCIES.md`.
- Não altere `.github/workflows/flutter.yml` sem necessidade: ele contém lógica de assinatura e de patch de `compileSdk` sensível.
- Não apague arquivos sem verificar o uso (`grep` no repositório).
- Não mude comportamento ou identidade visual em tarefas de documentação ou organização.
- Contexto excluído da análise: `build/`, `.dart_tool/`, `.ci_scaffold/`, `assets/google_2026/*.svg` (ver `.geminiignore` e `.claude/settings.json`).
