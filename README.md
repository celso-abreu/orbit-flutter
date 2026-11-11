# Orbit Flutter

Recriação do Orbit Native em Flutter, com uma interface adaptável para **Android/iOS** e **Windows/macOS/Linux**. O histórico fica salvo localmente no dispositivo; a resposta de IA é demonstrativa (a integração real ainda não está configurada).

## Sem instalar Flutter no computador

O GitHub Actions instala o SDK nos runners e executa análise, testes e builds. Abra **Actions → Flutter CI and builds → último run bem-sucedido → Artifacts** para baixar:

- `orbit-android-apk` — APK de release para Android.
- `orbit-windows` — aplicativo desktop Windows em ZIP.
- `orbit-macos` — aplicativo desktop macOS em ZIP.
- `orbit-linux` — aplicativo desktop Linux em TAR.GZ.
- `orbit-ios-unsigned` — `.app` iOS sem assinatura; para instalar/distribuir é necessário assinar com uma conta/certificado Apple.

O workflow executa em push para `main`, pull requests e também pode ser iniciado manualmente (`workflow_dispatch`). Cada execução publica os arquivos como artefatos do Actions.

## O que já funciona

- Layout desktop com barra lateral e layout mobile com menu adaptável.
- Novo chat, envio de mensagens com resposta progressiva demonstrativa, busca no histórico, renomear, arquivar e restaurar conversas.
- Anexos por seletor de arquivos (o modo demonstração guarda os nomes; não envia nem analisa o conteúdo).
- Histórico salvo no armazenamento local do app.
- Seletores de modelo/modo de aprovação e tela de conectores como interface demonstrativa; não há chamadas a provedores externos.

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
- `.github/workflows/flutter.yml` — análise, testes e builds multiplataforma.
