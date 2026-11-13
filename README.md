# Orbit Flutter

Recriação do Orbit Native em Flutter, com interface adaptável para Android e desktop. O histórico fica salvo localmente; as respostas do chat ainda são demonstrativas.

## Builds pelo GitHub Actions

O Actions instala o Flutter nos runners e compila o APK Android.

- **Releases do GitHub**: Acesse **Releases** no repositório (`https://github.com/celso-abreu/orbit-flutter/releases`) e baixe `orbit-flutter.apk`.
- **Branch release-apk**: O APK atualizado também fica disponível diretamente no branch `release-apk`.
- **Artifacts**: Abra **Actions → builds → último run bem-sucedido → Artifacts** e baixe `orbit-android-apk` (quando houver cota de armazenamento de artefatos disponível).

## Conectores Google

A tela **Conectores** oferece autorização Google com acesso somente de leitura para Gmail, Drive, Agenda, Contatos, Docs, Sheets, Tasks e YouTube. Cada serviço é autorizado separadamente. A autorização ainda não é usada pelas respostas demonstrativas do chat; não há leitura ou envio de dados aos serviços pelo Orbit neste estágio.

Para habilitar o login Google no APK:

1. Crie um projeto no Firebase, adicione um app Android com o ID `com.celsoabreu.orbit_flutter` e ative o provedor Google.
2. Ative no Google Cloud as APIs dos serviços que pretende conectar e configure a tela de consentimento OAuth. Enquanto o app estiver em testes, adicione sua conta como usuário de teste. O Google pode exigir verificação antes de liberar escopos sensíveis.
3. Registre no Firebase a impressão digital SHA-1 do certificado que assina o APK e baixe o `google-services.json` correspondente. No repositório, crie o secret `GOOGLE_SERVICES_JSON_BASE64` com o conteúdo desse arquivo codificado em Base64. O arquivo precisa conter um OAuth client Web (`client_type: 3`); o workflow detecta esse ID e o passa ao plugin.
4. Para manter a mesma assinatura entre builds, configure também os secrets `ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_PASSWORD` e `ANDROID_KEY_ALIAS`. Se eles não estiverem configurados, o runner usa uma chave de depuração temporária; o login Google não funcionará de forma estável com esse APK.

Sem um client ID Web, o app informa que a autenticação precisa ser configurada em vez de mostrar o erro `serverClientId must be provided on Android`. Configure o secret `GOOGLE_SERVICES_JSON_BASE64`, gere um novo APK pelo Actions e instale-o. Para a configuração Firebase, adicione também o SHA-1 da chave de assinatura usada naquele build.

Os tokens de autorização não são enviados ao histórico local nem à resposta de demonstração. Desconectar a conta remove a autorização Google gerenciada pelo SDK. No Windows e Linux, o login Google ainda não está disponível.

Os ícones Google Workspace 2026 de Gmail, Drive, Agenda, Docs, Sheets e Tasks são SVGs da [coleção theSVG](https://thesvg.org/category/google-2026). Contatos e YouTube usam os ícones de fallback porque não fazem parte da coleção 2026 indicada.

## O que já funciona

- Interface adaptável: menu móvel e barra lateral no desktop.
- Novo chat, resposta demonstrativa progressiva, busca, renomear, arquivar e restaurar conversas.
- Anexos por seletor de arquivos (o modo demonstração guarda apenas os nomes).
- Histórico salvo no armazenamento local.
- Autorizações OAuth de leitura para os serviços Google listados acima, quando o Firebase/OAuth está configurado.

## Desenvolvimento local (opcional)

Com Flutter instalado, gere os runners nativos uma vez e inicie o app:

```sh
cd apps/orbit_flutter
flutter create --no-pub --project-name orbit_flutter --org com.celsoabreu --platforms android,ios,windows,macos,linux .
flutter pub get
flutter test
flutter run
```

## Estrutura

- `apps/orbit_flutter/lib/` — app Flutter, modelos e armazenamento local.
- `.github/workflows/flutter.yml` — análise, testes e geração do APK Android.
- `AGENTS.md` e `docs/ai/` — instruções e mapa do projeto para agentes de IA (`PROJECT_MAP.md`, `ARCHITECTURE.md`, `DEPENDENCIES.md`).
