# Orbit Flutter

Recriação do Orbit Native em Flutter, com interface adaptável para Android e desktop. O histórico fica salvo localmente; as respostas do chat ainda são demonstrativas.

## Builds pelo GitHub Actions

O Actions instala o Flutter nos runners e compila o APK Android.

- **Releases do GitHub**: Acesse **Releases** no repositório (`https://github.com/celso-abreu/orbit-flutter/releases`) e baixe `orbit-flutter.apk`.
- **Branch release-apk**: O APK atualizado também fica disponível diretamente no branch `release-apk`.
- **Artifacts**: Abra **Actions → builds → último run bem-sucedido → Artifacts** e baixe `orbit-android-apk` (quando houver cota de armazenamento de artefatos disponível).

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

## Modelos de IA (seletor local)

A tela **Modelos** (ícone de chip na barra lateral) lista um catálogo de modelos GGUF `Q4_K_M` escolhido para rodar com velocidade e inteligência em aparelhos intermediários como o **POCO X7 (Dimensity 7300-Ultra)**, evitando as quantizações de 1 bit com problemas de compatibilidade. Os modelos ficam em três níveis:

- **Rápidos (~0,5–1,3 GB):** Qwen3.5 0.8B, LFM2.5 1.2B Instruct, Llama 3.2 1B Instruct e Qwen3 1.7B.
- **Equilibrados (~1,9–2,0 GB):** Qwen2.5 3B Instruct, Llama 3.2 3B Instruct (padrão, marcado como *Recomendado*) e SmolLM3 3B.
- **Inteligentes (~2,5–3,5 GB):** Qwen3.5 4B, Phi-4-mini Instruct, Gemma 3 4B e Gemma 4 E2B.

Cada cartão mostra tamanho aproximado, pontos fortes e o repositório no Hugging Face, com um botão para copiar o link direto do arquivo `.gguf` (para baixar no navegador ou com `huggingface-cli`). A escolha fica salva no dispositivo (`SharedPreferences`) e aparece na tela inicial e nas respostas demonstrativas do chat. A inferência local (llama.cpp) ainda **não** está integrada: o catálogo organiza e lembra quais modelos baixar e usar quando a integração real chegar.

## O que já funciona

- Interface adaptável: menu móvel e barra lateral no desktop.
- Novo chat, resposta demonstrativa progressiva, busca, renomear, arquivar e restaurar conversas.
- Anexos por seletor de arquivos (o modo demonstração guarda apenas os nomes).
- Histórico salvo localmente e separado por UID autenticado.
- Login e registro Google via Firebase Authentication; o primeiro acesso cria a conta.
- Autorizações OAuth de leitura para os serviços Google listados acima, quando o OAuth está configurado.
- Seletor de modelos de IA GGUF Q4_K_M com três níveis de desempenho e preferência salva no dispositivo.

## Desenvolvimento local (opcional)

Com Flutter instalado, gere os runners nativos uma vez e inicie o app:

```sh
cd apps/orbit_flutter
flutter create --no-pub --project-name orbit_flutter --org com.orbitapp --platforms android,ios,windows,macos,linux .
flutter pub get
flutter test
flutter run
```

## Estrutura

- `apps/orbit_flutter/lib/` — app Flutter, modelos e armazenamento local.
- `.github/workflows/flutter.yml` — análise, testes e geração do APK Android.
- `AGENTS.md` e `docs/ai/` — instruções e mapa do projeto para agentes de IA (`PROJECT_MAP.md`, `ARCHITECTURE.md`, `DEPENDENCIES.md`).
