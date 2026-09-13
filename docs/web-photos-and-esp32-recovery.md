# Fotos públicas e alternativa ESP32 — evidência, não liberação

## Fotos encontradas e efetivamente examinadas

O The Retro Web lista separadamente a [X99-P4 V8.2 HM55](https://theretroweb.com/motherboards/21399) e a [X99-P4 V8.2 PM55](https://theretroweb.com/motherboards/21398). O PCI ID local corresponde a HM55; a semelhança visual da PM55 não a torna a placa local.

Foram examinadas estas imagens públicas:

- [HM55, vista superior](https://theretroweb.com/motherboard/image/82f-685e759a5cff9045915297.png).
- [HM55, outra vista](https://theretroweb.com/motherboard/image/82m-685e759a5c177885373724.png).
- [PM55, referência da outra variante](https://theretroweb.com/motherboard/image/82f-685e758f9fc65063600896.png).
- [X99-P4 no Old Rig Revive, imagem original maior](https://oldrigrevive.com/wp-content/uploads/2025/07/x99-p4.jpg), também examinada em recorte da região dos CIs; inscrições continuaram ilegíveis. A [página](https://oldrigrevive.com/lga-2011-3/motherboards/x99-p4/) não forneceu identificação do PLL na busca textual.

**Resultado:** inscrições gerais como `X99 P4` são legíveis, mas não os códigos do PLL/flash. Na primeira imagem, o CI comprido à esquerda da bateria, perto de um possível cristal, é uma região de inspeção, não uma identificação. Nenhum modelo de PLL foi transcrito com confiança e a revisão impressa também não pôde ser confirmada pela imagem. Ampliar essa resolução não recupera detalhes que não existem.

A pesquisa por fotos na web portanto forneceu referência de localização, **não identidade física do exemplar local nem mapa saída→domínio**. Não foi encontrada nesta busca uma fonte que feche G4. Não usar o próprio repositório da investigação como confirmação independente.

## ESP32 como programador SPI

Existe implementação real: [thisiseth/esp32-serprog](https://github.com/thisiseth/esp32-serprog), inspecionada no commit **`0ca3c7e6d3099ed08b1aaaab80a4f3af64d97275`**. Um checkout foi preservado localmente em área privada, sem executar firmware nem conectar dispositivo.

O [README fixado](https://github.com/thisiseth/esp32-serprog/blob/0ca3c7e6d3099ed08b1aaaab80a4f3af64d97275/README.md) e o [main.c](https://github.com/thisiseth/esp32-serprog/blob/0ca3c7e6d3099ed08b1aaaab80a4f3af64d97275/src/serprog/main/main.c) mostram:

- Implementação serprog compatível com `flashrom`, com SPI e transporte UART ou USB Serial/JTAG; o README exige ESP-IDF 6.0 ou mais novo.
- Há bloco específico de configuração para ESP32 clássico. O bloco genérico para outros chips usa GPIOs altos; **não é pinagem universal** para toda a família. É necessário identificar o ESP32 exato e conferir GPIOs do módulo/placa.
- O firmware inicializa SPI em **8 MHz** no `app_main`; isso é um default observado no fonte, **não uma velocidade aprovada para clip/fiação da placa**. A inicialização configura pinos e não pode ser tratada como conexão eletricamente neutra.
- GPIO opera em 3,3 V. Flash 1,8 V exige alimentação e tradução de nível apropriadas; não copiar a sugestão genérica de conversor do README sem validar sinal, direção, carga e frequência.
- O serviço permite comandos SPI genéricos de leitura e escrita. Isso não cria uma allowlist read-only nem substitui revisar a versão de flashrom/probe antes de conectar a flash.

**Decisão:** ESP32 é uma rota plausível para construir o programador externo; ainda não é recuperação validada. Preferir transporte serial local, sem habilitar Wi-Fi ou serviços de rede para essa função.

O módulo foi informado como `wroom`, sem inscrição completa/sufixo conferido. A referência a WROOM não certifica o alvo do build nem GPIOs de uma variante específica. `idf.py`/PlatformIO não estão disponíveis no PATH observado; nenhum SDK foi instalado e nenhum binário para o dispositivo foi fabricado ou anunciado como pronto.

Antes de preparar firmware/fiação: obter modelo exato do ESP32, marcação/capacidade/tensão da flash local e método de acesso/isolamento. Depois, validar o programador em chip sobressalente compatível; fazer duas leituras integrais consistentes, guardar cópia fora da máquina e estabelecer recuperação independente do host investigado. Não alimentar simultaneamente a flash pela placa e pelo programador; não depender do próprio PC que precisaria ser recuperado.

Não houve build/flash do ESP32, acesso SPI/serprog, `flashrom -p internal`, erase ou escrita na placa. Um programador SPI da flash **não é automaticamente um controlador de BCLK/PLL**. G4/G5 continuam bloqueados.
