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

## Login e conectores Google

O Orbit usa **Firebase Authentication com Google** para login e registro. O botão **Continuar com Google** serve para ambos: o primeiro acesso cria a conta Firebase automaticamente e os próximos reutilizam a sessão persistente. Em builds de desenvolvimento há também **Continuar como convidado**; em release, o login é obrigatório. O acesso Google está disponível no Android, iOS e macOS; Windows e Linux ainda não têm suporte ao login.

O histórico continua somente no dispositivo, sem sincronização na nuvem. Conversas de convidados e de cada UID autenticado ficam em espaços locais separados; o histórico antigo não é migrado automaticamente para uma conta.

A tela **Conectores** mantém autorizações Google separadas, somente de leitura, para Gmail, Drive, Agenda, Contatos, Docs, Sheets, Tasks e YouTube. O login do Orbit não solicita permissões desses serviços; cada conector pede seus escopos apenas quando é conectado. Essas autorizações ainda não alimentam as respostas demonstrativas do chat.

Para habilitar o login Google no APK:

1. Crie um projeto no Firebase, adicione um app Android com o ID `com.orbitapp.orbit_flutter` e habilite **Google** em **Authentication → Sign-in method**.
2. Registre no Firebase a impressão digital SHA-1 do certificado que assina o APK e baixe o `google-services.json` correspondente. No repositório, configure o secret `GOOGLE_SERVICES_JSON_BASE64` com o conteúdo do arquivo codificado em Base64. Ele precisa conter um OAuth client Web (`client_type: 3`); o workflow extrai esse ID e o passa ao plugin.
3. Ative no Google Cloud as APIs dos serviços que pretende conectar e configure a tela de consentimento OAuth. Enquanto o app estiver em testes, adicione sua conta como usuária de teste. O Google pode exigir verificação antes de liberar escopos sensíveis.
4. Para manter a mesma assinatura entre builds, configure também `ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_PASSWORD` e `ANDROID_KEY_ALIAS`. Sem esses secrets, o runner usa uma chave de depuração temporária e o login Google não funcionará de forma estável no APK.

Para desenvolvimento local, os runners Android/iOS/macOS também precisam da configuração nativa Firebase correspondente (`google-services.json` ou `GoogleService-Info.plist`); esses arquivos não devem ser versionados. Sem configuração, o login fica indisponível: builds de desenvolvimento ainda permitem convidado, mas release bloqueia o acesso. No Android, sem client ID Web o app informa como configurar o OAuth em vez de exibir `serverClientId must be provided on Android`.

Os tokens Google não são gravados no histórico local nem enviados às respostas demonstrativas. Sair do Orbit encerra a sessão Firebase; desconectar um serviço Google remove as autorizações gerenciadas pelo SDK sem substituir o login do app.

Os ícones Google Workspace 2026 de Gmail, Drive, Agenda, Docs, Sheets e Tasks são SVGs da [coleção theSVG](https://thesvg.org/category/google-2026). Contatos e YouTube usam os ícones de fallback porque não fazem parte da coleção 2026 indicada.

## O que já funciona

- Interface adaptável: menu móvel e barra lateral no desktop.
- Novo chat, resposta demonstrativa progressiva, busca, renomear, arquivar e restaurar conversas.
- Anexos por seletor de arquivos (o modo demonstração guarda apenas os nomes).
- Histórico salvo localmente e separado por UID autenticado.
- Login e registro Google via Firebase Authentication; o primeiro acesso cria a conta.
- Autorizações OAuth de leitura para os serviços Google listados acima, quando o OAuth está configurado.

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
