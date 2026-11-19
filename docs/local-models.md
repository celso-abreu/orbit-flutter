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

- Ao tocar em **Baixar**, o plugin grava o GGUF I2_S em fluxo em pasta privada sem backup. Só prepara o modelo depois de conferir tamanho e SHA-256. A preparação preserva os símbolos ternários, repacota em TQ1_0 com escala FP16 e remove a cópia original. A operação é cancelável; retomada de download parcial não é suportada.
- Reserva espaço para os dois arquivos temporários durante a instalação (aproximadamente 4,51 / 6,63 / 8,05 GB). Depois, fica apenas o GGUF convertido, em torno de 2,13 / 3,02 / 3,62 GB. **Remover** apaga o modelo sem apagar conversas.
- Em Android ARM64, o motor usa CPU com mapeamento do arquivo, até 4 threads, contexto de 1024 tokens e até 128 tokens por resposta. Não usa anexos, conectores nem credenciais. Outros alvos mantêm o chat demonstrativo e não habilitam o download. A seleção é compartilhada pelo app no dispositivo; históricos continuam separados por conta e o chat anônimo não é gravado.

## Validação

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

Esse teste não substitui o teste do APK. No **POCO X7**, comece pelo **3B**:

1. Toque em **Continuar sem conta** ou entre com Google. Em **Modelos locais**, instale o 3B por Wi-Fi e aguarde a preparação.
2. Volte ao chat, confirme **Falcon3 3B · no dispositivo** e ative o modo avião. Em uma conversa nova, envie apenas “Olá”. Confira que a resposta termina após a fala do assistente, sem `{user}`, `user` em uma linha isolada ou uma pergunta atribuída a você. Só então envie “Quanto é 2 mais 2? Responda em uma frase curta.” e confira a resposta ao novo envio.
3. Teste **Parar resposta**, reabra o app ainda offline, toque novamente em **Continuar sem conta** se estiver sem login e confirme a seleção e o histórico. Para medir desempenho, observe tempo até o primeiro texto, velocidade, calor e estabilidade.
4. Repita com 7B e, separadamente, com 10B depois de verificar o espaço livre. Eles não herdam a validação do 3B. O 10B é experimental e pode ficar lento ou ser encerrado pelo Android por pressão de memória.

Não há medição de desempenho no POCO X7 nem comprovação de geração com os três arquivos completos neste ambiente. O teste sintético não é um benchmark.
