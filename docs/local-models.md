# Falcon3 no Android

A tela **Modelos locais** baixa os pesos oficiais Instruct 1.58bit da TII: [3B](https://huggingface.co/tiiuae/Falcon3-3B-Instruct-1.58bit-GGUF), [7B](https://huggingface.co/tiiuae/Falcon3-7B-Instruct-1.58bit-GGUF) ou [10B](https://huggingface.co/tiiuae/Falcon3-10B-Instruct-1.58bit-GGUF). Não há download automático, conta do Hugging Face nem servidor de inferência. Não confunda os tamanhos do download com uso de RAM.

## Build do APK

O CI existente gera o runner Android e inclui o plugin `orbit_local_models`. Para compilar localmente, use Flutter estável, JDK 17 e o SDK Android com as licenças aceitas. Não coloque pesos na pasta de assets. Execute da raiz:

```sh
sdkmanager "platforms;android-36" "ndk;28.2.13676358" "cmake;3.22.1"
cd apps/orbit_flutter
# Apenas se o runner Android ainda não existir:
flutter create --no-pub --project-name orbit_flutter --org com.orbitapp --platforms android .
flutter pub get
flutter run
```

O primeiro build baixa a revisão fixada de `llama.cpp` e verifica seu SHA-256. Use **Continuar sem conta** no build de desenvolvimento ou no APK de release para abrir o chat sem Firebase. Se quiser usar o login Google, configure Firebase e a assinatura conforme o [README](../README.md). O APK deve conter `lib/arm64-v8a/liborbit_local_models.so`.

## O que fica no aparelho

- Ao tocar em **Baixar**, o plugin grava o GGUF I2_S em pasta privada sem backup, com a URL da revisão, o tamanho, o SHA-256 esperado e a posição salva. **Retomar download** pede só os bytes restantes e aceita anexar apenas se o servidor devolver `206` e o `Content-Range` esperado. Se o servidor responder `200`, recusar o intervalo ou o arquivo salvo corresponder a outra revisão, o app não mescla nem apaga o parcial. **Descartar download** exige confirmação e não inicia um novo download.
- **Cancelar** mantém os bytes salvos; uma leitura bloqueada ainda pode atrasar a interrupção. Em um encerramento abrupto, pode ser preciso baixar novamente o trecho desde o último ponto de salvamento (gravado a cada cerca de 16 MiB). Não há download em segundo plano nem retomada automática. Arquivos parciais de versões sem metadados não são retomáveis; pesos já instalados não mudam.
- **Retomar preparo** funciona sem internet quando o original completo está salvo. O app confere novamente o tamanho e o SHA-256 e refaz a conversão a partir do I2_S, sem tentar continuar a saída incompleta. A conversão preserva os símbolos ternários e repacota em TQ1_0 com escala FP16. Só o GGUF pronto é selecionável; o original é removido depois de instalar.
- O download do zero exige aproximadamente 4,51 / 6,63 / 8,05 GB livres para a origem e a saída. Na retomada, a verificação desconta os bytes já salvos. Depois, fica apenas o GGUF convertido, em torno de 2,13 / 3,02 / 3,62 GB. **Remover** apaga o modelo sem apagar conversas.
- Em Android ARM64, o motor usa CPU com mapeamento do arquivo, até 4 threads, contexto de 1024 tokens e até 128 tokens por resposta. Não usa anexos, conectores nem credenciais. Outros alvos mantêm o chat demonstrativo e não habilitam o download. A seleção é compartilhada pelo app no dispositivo; históricos continuam separados por conta e o chat anônimo não é gravado.

## Validação

O CI testa a instalação com Java 17, sem Android ou rede: simula interrupções, respostas HTTP, reabertura, retomada offline do preparo, pouco espaço e offsets acima de 2 GiB. Da raiz:

```sh
plugin=apps/orbit_flutter/packages/orbit_local_models
mkdir -p build/model-install-tests
javac --release 17 -d build/model-install-tests \
  "$plugin/android/src/main/java/com/orbitapp/local_models/ResumableModelInstall.java" \
  "$plugin/host_test/ResumableModelInstallTest.java"
java -cp build/model-install-tests com.orbitapp.local_models.ResumableModelInstallTest
```

O teste nativo usa pesos sintéticos: confirma a conversão I2_S → TQ1_0 pelo decodificador upstream, gera texto com um modelo de uma camada e testa erros e cancelamento. Ele também verifica que a geração termina antes de outro turno, tanto para o token nativo `<|user|>` quanto para marcadores em texto como `{user}` ou `user` sozinho numa linha, mesmo quando divididos em fragmentos. Da raiz, com CMake e compilador C++:

```sh
cmake -S apps/orbit_flutter/packages/orbit_local_models/android/src/main/cpp \
      -B build/falcon-tests -DCMAKE_BUILD_TYPE=Release -DORBIT_NATIVE_TESTS=ON
cmake --build build/falcon-tests --target orbit_local_models_test --parallel 2
ctest --test-dir build/falcon-tests --output-on-failure
```

Para conferir o motor com um peso oficial baixado e verificado, sem Android nem rede durante o teste, rode o mesmo executável com o arquivo I2_S de origem e um caminho novo para a saída:

```sh
build/falcon-tests/orbit_local_models_test /caminho/ggml-model-i2_s.gguf /tmp/falcon-tq1.gguf
```

Esses testes não substituem o teste do APK. Antes de atualizar por cima, siga a [comparação de certificados](../CONTRIBUTING.md); não desinstale o Orbit para contornar assinaturas diferentes. No **POCO X7**, comece pelo **3B**:

1. Toque em **Continuar sem conta** ou entre com Google. Se o 3B ainda não estiver instalado, abra **Modelos locais**, inicie o download por Wi-Fi e force a parada do app pelas configurações do Android depois de baixar parte do arquivo. Reabra e confirme os bytes salvos e **Retomar download**, sem atividade até tocar no botão.
2. Continue por Wi-Fi. Enquanto estiver em **Preparando**, ative o modo avião e force a parada novamente. Reabra ainda offline e toque em **Retomar preparo**. Confira que a verificação e o preparo terminam sem baixar novamente e só então o 3B fica disponível.
3. Com o 3B ativo, volte ao chat e confirme **Falcon3 3B · no dispositivo** em modo avião. Em uma conversa nova, envie apenas “Olá”. Confira que a resposta termina após a fala do assistente, sem `{user}`, `user` em uma linha isolada ou uma pergunta atribuída a você. Só então envie “Quanto é 2 mais 2? Responda em uma frase curta.” e confira a resposta ao novo envio.
4. Teste **Parar resposta**, reabra o app ainda offline, toque novamente em **Continuar sem conta** se estiver sem login e confirme a seleção e o histórico. Para medir desempenho, observe tempo até o primeiro texto, velocidade, calor e estabilidade.
5. Repita com 7B e, separadamente, com 10B depois de verificar o espaço livre. Eles não herdam a validação do 3B. O 10B é experimental e pode ficar lento ou ser encerrado pelo Android por pressão de memória.

A retomada com a CDN real, a atualização por cima e a geração com pesos oficiais ainda precisam de confirmação no POCO X7. O teste sintético não é um benchmark.
