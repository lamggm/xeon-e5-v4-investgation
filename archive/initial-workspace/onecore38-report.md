# Xeon E5-2690 v4 — teste de turbo 38× com um worker

**Resultado: 3,8 GHz efetivos não foram observados. A escrita da tabela e do bit de override foi aceita, mas isso não comprovou desbloqueio de frequência.**

| Condição | Stress | Clock efetivo observado | Pico térmico amostrado |
|---|---|---|---|
| Original | 3 s; um worker na CPU 2 | 3272–3339 MHz | 73 °C |
| Limite 1C em 38×; override habilitado | 5 s; um worker na CPU 2 | 3204–3330 MHz | 73 °C |

## O que foi alterado e restaurado
- Somente o byte do limite para 1 núcleo ativo em `0x1AD`: `0x2020202020212323` → `0x2020202020212326`.
- Override `0x1AC`: `0x0` → `0x8000000000000000`.
- Leituras durante a ativação confirmaram os dois valores.
- Ao terminar, `0x1AC=0` e a tabela original foram restaurados e confirmados por uma execução independente do coletor.
- `0x1AE`, tensão, BCLK, BIOS, governor, limites de potência e proteções térmicas não foram alterados.

## Limitações e segurança
- Um worker fixado em um núcleo não significa que só um núcleo físico do pacote esteja ativo. Houve atividade medida em outros núcleos; os limites para 2–14 núcleos ativos permaneceram originais.
- O resultado abaixo de 3,8 GHz não distingue sozinho entre seleção de outro bin por atividade de fundo e uma restrição adicional da CPU.
- Ambas as execuções do stress encerraram com código zero; não houve aumento dos contadores de throttling no intervalo observado. Isso é um ensaio curto, não uma certificação de estabilidade ou de correção de todos os cálculos.
- O kernel registrou a marca `CPU_OUT_OF_SPEC` pela escrita de MSR, sem eventos de machine check/falha térmica na consulta do intervalo. A restauração dos registradores não apaga essa marca.
- Corte configurado em 98 °C, com DTS de pacote lido diretamente e proteções de fábrica preservadas.
- O build `/fun04-suite-build` foi pausado com autorização, retomado e confirmado `running=true, paused=false`. O timer de retomada de reserva foi cancelado e está inativo.
- Nenhum teste com 4 ou 14 workers foi executado.

## Evidências locais
- Journal: `/home/lamggm/.hermes/workspaces/xeon-unlock-investigation/override38-7b12d82ac6774d93b5195f2dcf7b90e6.jsonl`
- Telemetria: `/home/lamggm/.hermes/workspaces/xeon-unlock-investigation/override38-7b12d82ac6774d93b5195f2dcf7b90e6.jsonl.turbostat.log`
- Stress: `/home/lamggm/.hermes/workspaces/xeon-unlock-investigation/override38-7b12d82ac6774d93b5195f2dcf7b90e6.jsonl.stress.log`
- Resumo estruturado: `/home/lamggm/.hermes/workspaces/xeon-unlock-investigation/onecore38-results.json`
