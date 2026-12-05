# Orbit Flutter

Recriação do Orbit Native em Flutter, com interface adaptável para Android e desktop. O histórico fica salvo localmente; as respostas do chat ainda são demonstrativas.

## Builds pelo GitHub Actions

O Actions instala o Flutter (versão fixada no env `FLUTTER_VERSION`) e compila o APK Android.

- **Releases do GitHub**: Acesse **Releases** no repositório (`https://github.com/celso-abreu/orbit-flutter/releases`) e baixe `orbit-flutter.apk`.
- **Branch release-apk**: O APK atualizado também fica disponível diretamente no branch `release-apk`.
- **Artifacts**: Abra **Actions → ci → último run bem-sucedido → Artifacts** e baixe `orbit-android-apk` (quando houver cota de armazenamento de artefatos disponível).

Pipelines:

| Workflow | Quando roda | O que faz |
|---|---|---|
| `.github/workflows/ci.yml` | push em `main`, pull request e manual | `dart format` (verificação), `flutter analyze`, `flutter test` e build do APK Android |
| `.github/workflows/release-apk.yml` | push em `main` ou manual | compila o APK e publica no Release `apk-latest` e no branch `release-apk` |
| `.github/workflows/ai-docs.yml` | push/PR em `main` | valida a documentação e o índice de símbolos (`tools/`) |
| `.github/workflows/diagnostics.yml` | somente manual | publica versões do SDK, `pub outdated`, análise e testes no branch `ci-diagnostics` e como artifact `diag-report` |

Pull requests validam o código sem publicar releases. A publicação usa `GITHUB_TOKEN` e os secrets de assinatura descritos abaixo.

As actions são fixadas por SHA de commit (com a versão em comentário), o que evita quebras por atualização de tag e elimina os avisos de runtime Node.js descontinuado. Para atualizar, troque o SHA e atualize o comentário.

## Conectores Google (sem login)

O app **não tem mais tela de login**: ele abre direto no workspace e todo o histórico fica somente no dispositivo, sem sessão nem sincronização na nuvem. A conta Google só é solicitada quando um conector é conectado.

A tela **Conectores** mantém autorizações Google separadas, somente de leitura, para Gmail, Drive, Agenda, Contatos, Docs, Sheets, Tasks e YouTube. Cada conector pede seus escopos apenas quando é conectado. Essas autorizações ainda não alimentam as respostas demonstrativas do chat. O Google Sign-In está disponível no Android, iOS e macOS; Windows e Linux informam a indisponibilidade ao tentar conectar.

Para habilitar os conectores Google no APK:

1. Registre a impressão digital SHA-1 do certificado que assina o APK em um projeto Firebase e baixe o `google-services.json` correspondente. No repositório, configure o secret `GOOGLE_SERVICES_JSON_BASE64` com o conteúdo do arquivo codificado em Base64. Ele precisa conter um OAuth client Web (`client_type: 3`); o workflow extrai esse ID e o passa ao plugin.
2. Ative no Google Cloud as APIs dos serviços que pretende conectar e configure a tela de consentimento OAuth. Enquanto o app estiver em testes, adicione sua conta como usuária de teste. O Google pode exigir verificação antes de liberar escopos sensíveis.
3. Para manter a mesma assinatura entre builds, configure também `ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_PASSWORD` e `ANDROID_KEY_ALIAS`. Sem esses secrets, o runner usa uma chave de depuração temporária e as autorizações Google não funcionarão de forma estável no APK.

Para desenvolvimento local, os runners Android/iOS/macOS também precisam da configuração nativa correspondente (`google-services.json` ou `GoogleService-Info.plist`); esses arquivos não devem ser versionados. No Android, sem client ID Web o app informa como configurar o OAuth em vez de exibir `serverClientId must be provided on Android`.

Os tokens Google não são gravados no histórico local nem enviados às respostas demonstrativas. Desconectar um serviço Google remove as autorizações gerenciadas pelo SDK; o histórico local permanece intacto.

Os ícones Google Workspace 2026 de Gmail, Drive, Agenda, Docs, Sheets e Tasks são SVGs da [coleção theSVG](https://thesvg.org/category/google-2026). Contatos e YouTube usam os ícones de fallback porque não fazem parte da coleção 2026 indicada.

## Modelos de IA (seletor local)

A tela **Modelos** (ícone de chip na barra lateral) lista um catálogo de modelos GGUF `Q4_K_M` escolhido para rodar com velocidade e inteligência em aparelhos intermediários como o **POCO X7 (Dimensity 7300-Ultra)**, evitando as quantizações de 1 bit com problemas de compatibilidade. Os modelos ficam em três níveis:

- **Rápidos (~0,5–1,3 GB):** Qwen3.5 0.8B, LFM2.5 1.2B Instruct, Llama 3.2 1B Instruct e Qwen3 1.7B.
- **Equilibrados (~1,9–2,0 GB):** Qwen2.5 3B Instruct, Llama 3.2 3B Instruct (padrão, marcado como *Recomendado*) e SmolLM3 3B.
- **Inteligentes (~2,5–3,5 GB):** Qwen3.5 4B, Phi-4-mini Instruct, Gemma 3 4B e Gemma 4 E2B.

Cada cartão mostra tamanho aproximado, pontos fortes e o repositório no Hugging Face, com um botão **Baixar** que salva o arquivo `.gguf` direto no aparelho — com progresso, velocidade, cancelamento e retomada automática se a conexão cair — além do botão para copiar o link direto (para usar no navegador ou com `huggingface-cli`). Os downloads ficam na pasta privada do app (Documentos/models) e podem ser removidos pelo próprio cartão. A escolha fica salva no dispositivo (`SharedPreferences`) e aparece na tela inicial. **A inferência local já está integrada**: com o modelo escolhido baixado, o chat gera as respostas no próprio aparelho com llama.cpp (`llm_llamacpp`), 100% offline e com texto chegando em streaming; sem download, o chat avisa que está em modo demonstração e oferece o atalho para baixar o modelo.

## O que já funciona

- Interface adaptável: menu móvel e barra lateral no desktop.
- Novo chat, busca, renomear, arquivar e restaurar conversas.
- Inferência local com llama.cpp: modelos GGUF baixados respondem no chat 100% no aparelho, em streaming; sem download, modo demonstração com atalho para baixar.
- Anexos por seletor de arquivos (o modo demonstração guarda apenas os nomes).
- Histórico salvo localmente, sem login nem separação por conta.
- Identidade Google solicitada apenas ao conectar um conector.
- Autorizações OAuth de leitura para os serviços Google listados acima, quando o OAuth está configurado.
- Seletor de modelos de IA GGUF Q4_K_M com três níveis de desempenho e preferência salva no dispositivo.

## Desenvolvimento local (opcional)

Requer Flutter 3.50 ou superior (Dart 3.9+). Gere os runners nativos uma vez e inicie o app:

```sh
cd apps/orbit_flutter
flutter create --no-pub --project-name orbit_flutter --org com.orbitapp --platforms android,ios,windows,macos,linux .
flutter pub get
dart format lib test          # formatação
dart format --output=none --set-exit-if-changed lib test   # verificação (como no CI)
flutter analyze --no-fatal-infos
flutter test
flutter run
```

Sem configuração nativa do Firebase o app abre com o login indisponível; em debug ainda é
possível entrar como convidado.

## Estrutura

- `apps/orbit_flutter/lib/main.dart` — apenas o bootstrap.
- `apps/orbit_flutter/lib/app.dart` — raiz do app e escolha entre login e workspace.
- `apps/orbit_flutter/lib/theme/`, `navigation/`, `models/`, `services/`, `screens/`, `widgets/` — camadas separadas (tema, navegação, dados, serviços, telas e componentes).
- `apps/orbit_flutter/test/` — testes de modelos, persistência, autenticação e widgets.
- `.github/workflows/` — `ci.yml` (validação + APK), `release-apk.yml` (publicação), `ai-docs.yml` (documentação).
- `AGENTS.md` e `docs/ai/` — instruções e mapa do projeto para agentes de IA (`PROJECT_MAP.md`, `ARCHITECTURE.md`, `DEPENDENCIES.md`).

A arquitetura, o estado e as decisões técnicas estão em [`docs/ai/ARCHITECTURE.md`](docs/ai/ARCHITECTURE.md).
