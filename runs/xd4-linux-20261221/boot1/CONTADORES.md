# Contadores diretos do Xeon E5-2680 v4

Cálculo de 24 × ΔAPERF/ΔMPERF. A primeira janela de cada fase foi descartada. O coletor mede um lógico por núcleo. Um trabalhador não garante isolamento. O indicador 0x690 é do pacote e precisa ser interpretado pela tabela 2-36 do volume 4 do manual Intel.

## teste-1.jsonl

### Repouso

2.019 s úteis, pacote médio de 11.52 W, máximo por janela de 11.58 W e pico amostrado de 28 °C.
Leituras de 0x690 em fim de janela — 0xe0800000 em 4.

### CPU 2

4.032 s úteis, pacote médio de 18.62 W, máximo por janela de 18.64 W e pico amostrado de 36 °C.
Leituras de 0x690 em fim de janela — 0xe080c000 em 7, 0xe0808000 em 1.

1 trabalhadores verificados. 8/8 janelas com pelo menos 90% de ocupação simultânea nos alvos.

Mediana entre núcleos de 30.975×. Faixa de 30.830× a 31.140× nas janelas válidas.
Médias ponderadas por ΔMPERF, em ordem de CPU — 30.975×.

### 14 núcleos

4.019 s úteis, pacote médio de 39.75 W, máximo por janela de 39.80 W e pico amostrado de 41 °C.
Leituras de 0x690 em fim de janela — 0xe080c000 em 8.

14 trabalhadores verificados. 8/8 janelas com pelo menos 90% de ocupação simultânea nos alvos.

Mediana entre núcleos de 28.000×. Faixa de 28.000× a 28.000× nas janelas válidas.
Médias ponderadas por ΔMPERF, em ordem de CPU — 28.000×, 28.000×, 28.000×, 28.000×, 28.000×, 28.000×, 28.000×, 28.000×, 28.000×, 28.000×, 28.000×, 28.000×, 28.000×, 28.000×.

Janelas com todos os 14 em pelo menos 29,9× ao mesmo tempo — 0/8.

## teste-2.jsonl

### Repouso

2.019 s úteis, pacote médio de 11.93 W, máximo por janela de 13.17 W e pico amostrado de 28 °C.
Leituras de 0x690 em fim de janela — 0xe0800000 em 4.

### CPU 2

4.032 s úteis, pacote médio de 18.62 W, máximo por janela de 18.66 W e pico amostrado de 38 °C.
Leituras de 0x690 em fim de janela — 0xe080c000 em 8.

1 trabalhadores verificados. 8/8 janelas com pelo menos 90% de ocupação simultânea nos alvos.

Mediana entre núcleos de 30.992×. Faixa de 30.799× a 31.166× nas janelas válidas.
Médias ponderadas por ΔMPERF, em ordem de CPU — 30.992×.

### 14 núcleos

4.019 s úteis, pacote médio de 39.75 W, máximo por janela de 39.79 W e pico amostrado de 42 °C.
Leituras de 0x690 em fim de janela — 0xe080c000 em 8.

14 trabalhadores verificados. 8/8 janelas com pelo menos 90% de ocupação simultânea nos alvos.

Mediana entre núcleos de 28.000×. Faixa de 28.000× a 28.000× nas janelas válidas.
Médias ponderadas por ΔMPERF, em ordem de CPU — 28.000×, 28.000×, 28.000×, 28.000×, 28.000×, 28.000×, 28.000×, 28.000×, 28.000×, 28.000×, 28.000×, 28.000×, 28.000×, 28.000×.

Janelas com todos os 14 em pelo menos 29,9× ao mesmo tempo — 0/8.
