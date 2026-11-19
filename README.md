# Orbit Flutter

Recriação do Orbit Native em Flutter, com interface adaptável para Android e desktop. O histórico fica salvo localmente. No Android ARM64, a tela **Modelos locais** permite instalar um Falcon3 para gerar respostas no dispositivo. Sem modelo ativo, o chat mantém o modo demonstração.

## Builds pelo GitHub Actions

O Actions instala o Flutter nos runners e compila o APK Android.

- **Releases do GitHub** (builds da `main`): Acesse **Releases** no repositório (`https://github.com/celso-abreu/orbit-flutter/releases`) e baixe `orbit-flutter.apk`.
- **Branch release-apk**: O APK atualizado também fica disponível diretamente no branch `release-apk`.
- **Artifacts**: Para testar um PR, baixe `orbit-android-apk` no run vinculado ao PR. O ZIP dos novos builds inclui o APK, seu checksum SHA‑256 e os dados do pacote e do certificado. Se o upload falhar, o job Android não fica verde. Builds de PR não atualizam a release pública.

Antes de instalar por cima, veja [como conferir a assinatura e preservar os dados](CONTRIBUTING.md#antes-de-atualizar-por-cima).

## Login e conectores Google

O Orbit usa **Firebase Authentication com Google** para login e registro. O botão **Continuar com Google** serve para ambos: o primeiro acesso cria a conta Firebase automaticamente e os próximos reutilizam a sessão persistente. O botão **Continuar sem conta** dá acesso ao chat em qualquer build, inclusive no APK de release, sem login ou configuração do Firebase. O acesso Google está disponível no Android, iOS e macOS; Windows e Linux ainda não têm suporte ao login.

O histórico continua somente no dispositivo, sem sincronização na nuvem. Conversas de convidados e de cada UID autenticado ficam em espaços locais separados; o histórico antigo não é migrado automaticamente para uma conta.

A tela **Conectores** mantém autorizações Google separadas, somente de leitura, para Gmail, Drive, Agenda, Contatos, Docs, Sheets, Tasks e YouTube. O login do Orbit não solicita permissões desses serviços; cada conector pede seus escopos apenas quando é conectado. Essas autorizações não são passadas ao modelo local nem alimentam as respostas do chat.

Para habilitar o login Google no APK:

1. Crie um projeto no Firebase, adicione um app Android com o ID `com.orbitapp.orbit_flutter` e habilite **Google** em **Authentication → Sign-in method**.
2. Registre no Firebase a impressão digital SHA-1 do certificado que assina o APK e baixe o `google-services.json` correspondente. No repositório, configure o secret `GOOGLE_SERVICES_JSON_BASE64` com o conteúdo do arquivo codificado em Base64. Ele precisa conter um OAuth client Web (`client_type: 3`); o workflow extrai esse ID e o passa ao plugin.
3. Ative no Google Cloud as APIs dos serviços que pretende conectar e configure a tela de consentimento OAuth. Enquanto o app estiver em testes, adicione sua conta como usuária de teste. O Google pode exigir verificação antes de liberar escopos sensíveis.
4. Para manter a mesma assinatura entre builds, configure também `ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_PASSWORD` e `ANDROID_KEY_ALIAS`. Sem esses secrets, o runner usa uma chave de depuração temporária e o login Google não funcionará de forma estável no APK.

Para desenvolvimento local, os runners Android/iOS/macOS também precisam da configuração nativa Firebase correspondente (`google-services.json` ou `GoogleService-Info.plist`); esses arquivos não devem ser versionados. Sem configuração, o login Google fica indisponível, mas **Continuar sem conta** funciona normalmente. No Android, sem client ID Web o app informa como configurar o OAuth em vez de exibir `serverClientId must be provided on Android`.

Os tokens Google não são gravados no histórico local nem enviados ao modelo. Sair do Orbit encerra a sessão Firebase; desconectar um serviço Google remove as autorizações gerenciadas pelo SDK sem substituir o login do app.

Os ícones Google Workspace 2026 de Gmail, Drive, Agenda, Docs, Sheets e Tasks são SVGs da [coleção theSVG](https://thesvg.org/category/google-2026). Contatos e YouTube usam os ícones de fallback porque não fazem parte da coleção 2026 indicada.

## O que já funciona

- Interface adaptável: menu móvel e barra lateral no desktop.
- Novo chat, resposta progressiva (local quando há um modelo ativo), busca, renomear, arquivar e restaurar conversas.
- Anexos por seletor de arquivos (o modo demonstração guarda apenas os nomes).
- Histórico salvo localmente e separado por UID autenticado.
- Login e registro Google via Firebase Authentication; o primeiro acesso cria a conta.
- Autorizações OAuth de leitura para os serviços Google listados acima, quando o OAuth está configurado.

## Modelos locais no Android

Na tela inicial, escolha **Continuar sem conta** ou entre com Google. Abra a barra lateral e toque em **Modelos locais**. O Orbit não baixa modelos automaticamente. Instale um e use o chat de texto; após a instalação, a geração não precisa de internet, PC ou servidor. Só o download dos pesos e o login Google (opcional) precisam de internet para esse fluxo.

| Falcon3 Instruct 1.58bit | Download | Espaço livre para instalar | Indicação |
|---|---:|---:|---|
| 3B | 2,22 GB | 4,51 GB | Comece aqui no POCO X7 de 8 GB |
| 7B | 3,28 GB | 6,63 GB | Intermediário; pode ser mais lento |
| 10B | 3,99 GB | 8,05 GB | Experimental; maior consumo de RAM |

Os valores são de espaço em disco para a instalação do zero, não requisitos de RAM. Os arquivos vêm da TII. Em caso de interrupção, **Retomar download** reaproveita os bytes salvos; se o original estiver completo, **Retomar preparo** funciona offline. O primeiro modelo instalado fica ativo; outros podem ser selecionados ou removidos nessa mesma tela. Anexos e conectores não são enviados ao modelo.

Veja [build, validação e teste em modo avião](docs/local-models.md).

## Desenvolvimento local (opcional)

Com Flutter instalado, gere os runners nativos uma vez e inicie o app. Para Android, instale também o [SDK, NDK e CMake indicados](docs/local-models.md#build-do-apk).

```sh
cd apps/orbit_flutter
flutter create --no-pub --project-name orbit_flutter --org com.orbitapp --platforms android,ios,windows,macos,linux .
flutter pub get
flutter test
flutter run
```

## Estrutura

- `apps/orbit_flutter/lib/` — app Flutter, modelos e armazenamento local.
- `apps/orbit_flutter/packages/orbit_local_models/` — plugin Android de instalação e inferência local.
- `.github/workflows/flutter.yml` — análise, testes e geração do APK Android.
- `AGENTS.md` e `docs/ai/` — instruções e mapa do projeto para agentes de IA (`PROJECT_MAP.md`, `ARCHITECTURE.md`, `DEPENDENCIES.md`).

## Manutenção e desenvolvimento

Acompanhe os itens e critérios de aceite no [backlog do Orbit](docs/backlog-orbit.md). O [roteiro de manutenção](CONTRIBUTING.md) descreve a triagem, os checks e como entregar uma atualização sem confundir um build de teste com uma release.
