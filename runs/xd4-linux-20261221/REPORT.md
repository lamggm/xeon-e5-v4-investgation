# E5-2680 v4 na X99-XD4 · onde o turbo perde um multiplicador

Com cinco núcleos físicos disponíveis e ocupados medimos **29×**. Com seis, **28×**. O limite lido continua em 29× nos dois casos. A sequência inversa reproduziu o degrau. Esse é o ponto mais útil para investigar antes de tentar 30× nos 14.

O objetivo do projeto original é outro SKU, o E5-2690 v4. Esta réplica usa um E5-2680 v4 M0, CPUID 406F1, 14C/28T, DMI X99-XD4 V2.0, LPC 8086:8d44, BIOS X9XD4002. As séries de carga são de 21/12/2026 UTC, **anteriores** à experiência com a imagem Mi8 O.C. Um único exemplar, cargas escalares curtas. Não demonstramos desbloqueio.

| Físicos online, SMT desligado | Teto lido | Mediana efetiva | MHz estimados | Dados |
|---:|---:|---:|---:|---|
| 4 | 30× | 30× | 2.993 | [033410](boot2/ensaios/033410-normal-24258.jsonl) |
| 5 | 29× | 29× | 2.893 | [033357](boot2/ensaios/033357-normal-24226.jsonl) |
| 6 | 29× | 28× | 2.794 | [033420](boot2/ensaios/033420-normal-24282.jsonl) |
| 14 | 29× | 28× | 2.794 | [033424](boot2/ensaios/033424-normal-24299.jsonl) |

A tabela `0x1AD=0x1d1d1d1d1e1f2121`, `0x1AE=0x1d1d1d1d1d1d1d1d` indica 33× para 1–2, 31× para 3, 30× para 4 e 29× para 5–14. Os 30× com quatro estão dentro da tabela. O número de CPUs online é uma condição controlada pelo Linux. A contagem interna de núcleos ativos pela PCU não foi observada diretamente.

## Reproduzir os cálculos

Na raiz do repositório, com Python 3.10+ e biblioteca padrão, sem acesso privilegiado ou a dispositivos:

```sh
python3 -B runs/xd4-linux-20261221/verificar.py
python3 -B scripts/check_windows_stock.py runs/xd4-20261221
```

Para obter os detalhes por ensaio em CSV num shell com expansão de curingas:

```sh
cd runs/xd4-linux-20261221
python3 -B boot2/metodo/analisar.py
python3 -B boot2/metodo/analisar-transicoes.py
python3 -B boot3/linux/validar.py boot3/linux/*.jsonl
```

O [verificador](verificar.py) confere os resultados esperados desta captura. Para outra CPU, examine as hipóteses de frequência nominal, afinidade e topologia. Os arquivos JSONL contêm telemetria de intervenções já realizadas. O pacote inclui os analisadores e o código das cargas. Os programas de escrita em registradores e os binários de boot ficaram fora da publicação. O identificador do segundo boot foi substituído por um marcador. Os SHA em `source` nos registros identificam as versões dos coletores originais.

## O que ocorreu em cada boot

1. **Referência.** [Dois ensaios](boot1/CONTADORES.md) com 14 trabalhadores deram 28,000×, zero de 16 janelas úteis com todos a pelo menos 29,9× e pico amostrado de 42 °C. No teste independente de [multiplicações dependentes](boot1/resumo-cadeia.json), 930,03 milhões de IMUL/s por trabalhador equivalem a cerca de 2.790 MHz sob a hipótese de três ciclos. A [SSDT](boot1/acpi.txt) associa 1.901 MHz a `0x2100` e 1.900 MHz a `0x1300`. Isso ajuda a interpretar a [referência do Windows](../xd4-20261221/REPORT.md). A entrada ACPI por si só não mede a frequência entregue.
2. **Isolamento e transições.** Nos 62 [ensaios fixos](boot2/ensaios) houve 663 resultados de trabalho conferidos. Dos 35 com 14 físicos, 32 tiveram mediana próxima de 28× e três controles deram 27×. Nenhuma das 166 janelas úteis atingiu 28,9× em todos os trabalhadores com ocupação de pelo menos 97%. Uma dessas configurações usou 28 threads. A série isolada, com um trabalhador por físico, seguiu 6 → 5 → 4 → 5 → 6 → 14. [Seis transições](boot2/transicoes) adicionais conferiram 84 resultados.
3. **Tabela, políticas e controles.** Nos [dez registros](boot3/linux) com 14 trabalhadores, 55 fases produziram 3.850 resultados de cálculo. Foram 220 janelas qualificadas, **136 com pedido explícito de 30×**. Nenhuma atingiu 29,9× nos 14. O máximo individual por janela foi 28,00082×. Pico de 41 °C nas janelas úteis. A série inclui controles, retornos e referências correlacionados no mesmo boot.

Em todos os casos, `0x199` é o pedido. O multiplicador em atividade vem de `24 × ΔAPERF / ΔMPERF`, calculado por trabalhador e comparado entre núcleos. Nos ensaios fixos agregamos os deltas por CPU antes de calcular a mediana. No terceiro boot há cinco intervalos de 250 ms por fase. Descartamos o primeiro, exigimos sobreposição mínima de 95% do intervalo nominal e ocupação entre 97% e 103% tanto por tempo de CPU quanto por MPERF relativo ao TSC calibrado. O critério de êxito usa o **menor** ratio da janela. Uma mediana alta sozinha poderia esconder um núcleo lento.

[Trabalho do segundo boot](boot2/metodo/imul.c) e [do terceiro](boot3/linux/trabalho.c) usam IMUL encadeadas. A recomputação usa a semente, a contagem e o fator 1000003, módulo 2⁶⁴. O segundo boot verifica por trabalhador e o terceiro por trabalhador e intervalo. Os contadores de potência, temperatura e `0x690` são amostras. Distinguir os bits ativos baixos, frequentemente `0xc000`, dos históricos altos. A duração não permite avaliar estabilidade prolongada.

## A restauração precisa de um controle sob carga

| Tabela durante a transição, pedido de 33× | Antes | Durante | Depois |
|---|---:|---:|---:|
| Controle 27×, primeira tentativa | 28× | 27× | 27× |
| Original reaplicada | 27× | 28× | 28× |
| Controle 27× com reaplicação | 28× | 27× | 28× |
| Uniforme 29×, 30× e 30× até a entrada 16, três ensaios | 28× | 28× | 28× |

Na primeira tentativa os valores originais tinham voltado aos registradores, mas o clock continuou a 27×. A reaplicação recuperou 28×. Uma comparação que termina na releitura dos bytes pode contaminar o próximo ensaio. O [controle do terceiro boot](boot3/linux/155918-ctrl-5615.jsonl) também reproduziu a queda e o retorno.

O [ensaio de seis fases](boot3/linux/155905-xd414-5510.jsonl) rodou no Linux. Os pedidos foram 29, 33, 30, 33, 33 e 33×. Nas fases 2 e 4 a tabela indicava 30× para 4–14 físicos. O [ensaio ampliado](boot3/linux/160241-total-6075.jsonl) incluiu `0x1AF` com `0x1AD/AE` e o seletor `0x1AC[63]`, usando 30× de 4 a 24, 30× uniforme e 29× uniforme. Com 14 físicos a mediana permaneceu em 28× em todas essas fases.

## O que ainda pode distinguir as hipóteses

- Repetir a fronteira 5 ↔ 6 em outro exemplar, alternando qual núcleo sai e registrando a residência C de cada núcleo e dos irmãos SMT junto aos contadores da PCU. Separar política de energia, contagem interna de ativos e efeito da carga.
- Fazer a mesma série em uma inicialização independente com a configuração efetiva do Setup documentada. A alteração de várias opções de uma vez e a atualização do microcódigo durante o boot impedem atribuir a diferença a uma única variável.
- No pré-boot, esclarecer o estado do BSP antes de usar os APs. O [registro XD414 v2](boot3/xd414.txt) terminou antes da carga. O firmware informou flags 3. A verificação exigia `flags & 6 == 6` e faltou `0x4`. Nenhum resultado multicore UEFI pode ser atribuído a essa tentativa.
- Para sustentar um ganho, repetir em boots diferentes, com referência de clock conhecida, 14 resultados computacionais simultâneos, carga prolongada e controles antes e depois. 30× nos 14 excederia a tabela multicore. 34× excederia o maior valor de qualquer faixa.

Consulte também a [análise de firmware, PCU, memória e BCLK](PLATAFORMA.md) e a [captura inicial do Windows](../xd4-20261221/REPORT.md).
