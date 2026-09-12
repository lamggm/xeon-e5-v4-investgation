# Fronteira com dois núcleos físicos online

## Resultado

**Nenhum clock efetivo acima de 35×. A seleção por atividade de outros núcleos deixou de mascarar a fronteira observada neste ensaio.**

O usuário autorizou explicitamente uma janela de até 60 segundos de redução de CPUs online, reconhecendo o impacto possível em serviços. Foram mantidos CPU0/14 (núcleo físico0) e CPU2/16 (núcleo físico2). Um único worker escalar, sem AVX, executou na CPU2; o controlador ficou em CPU0/14. Todos os CPUs voltaram ao terminar.

| Fase | Mínimo/mediana/máximo efetivo | Amostras estabilizadas | Potência do pacote |
|---|---:|---:|---:|
| Stock antes | 3500 / 3500 / 3500 MHz | 4 | 24,05–25,24 W |
| Controle30× | 3000 / 3000 / 3000 MHz | 8 | 21,76–24,07 W |
| Candidato34× | 3400 / 3400 / 3400 MHz | 8 | 22,17–24,53 W |
| Candidato35× | 3500 / 3500 / 3500 MHz | 8 | 22,64–25,42 W |
| Candidato36× | **3500 / 3500 / 3500 MHz** | 8 | **22,71–25,83 W** |
| Stock restaurado | 3500 / 3500 / 3500 MHz | 4 | 22,81–23,55 W |

Os valores são `turbostat Bzy_MHz`, CPU2 com Busy>=80%, descartando o primeiro segundo e a borda final. As seis fases foram recalculadas independentemente a partir do arquivo bruto, e os seis resultados computacionais passaram na verificação.

## O que o teste resolve

- Com todos os núcleos online, as matrizes anteriores não sustentavam34×/35×. Com apenas dois físicos online, os degraus30×/34×/35× passaram a ser exatos.
- 36× permaneceu em35×, mesmo após eliminar a ambiguidade da condição anterior de múltiplos núcleos online.
- A tabela e o semáforo controlam o teto para baixo. **Continuam sem demonstrar bins extras acima do stock.**
- O resultado é evidência de uma fronteira efetiva no caminho testado, não identificação definitiva de fusível, microcódigo ou firmware responsável.

## Temperatura e potência

- Pico térmico: **57°C**.
- Sem aumento dos contadores durante a janela reduzida: core0=13, core2=626, package=32349, todos históricos e constantes.
- O preflight de14 núcleos tem um conjunto diferente de chaves; comparar o dicionário inteiro dele com o de2 núcleos produziria falso alerta. O baseline correto é `reduced_baseline`.
- PL1=135W e PL2=162W continuaram inalterados. No candidato36×, o pacote ficou em22,71–25,83W.
- Nas93 amostras de telemetria da fase36×, `0x690=0x00000000e0c20000`: nenhum bit atual documentado de PROCHOT, thermal, PBM, PCS, VR thermal ou EDP foi observado ativo. A parte alta é histórico, não evento novo.
- O kernel contém50 mensagens no intervalo, incluindo hotplug normal e `CPU_OUT_OF_SPEC` pela escrita deMSR, sem MCE, watchdog ou evento térmico identificado nessa janela.

Não há evidência que justifique subir limites de potência ou desligar proteção. Amostragem e potência média não excluem universalmente eventos subamostragem ou limites internos não expostos.

## Bit adicional e pedido do sistema operacional

O bit7 de0x690 apareceu em parte das fases de underclock30×/34×, **não no candidato36×**. O SDM071, tabela2-36, página impressa2-255, o marca como reservado. O valor bruto foi preservado; não foi inventado nome ou mecanismo para ele.

Durante36×, IA32_PERF_CTL continuava solicitando35×. Isso foi conferido, não ignorado. A documentação do Linux `intel_pstate`, seção *Turbo P-states Support*, distingue Sandy Bridge das gerações posteriores: nas posteriores, um pedido dentro da faixa turbo permite ao hardware escolher também P-states turbo acima do pedido, até o máximo suportado. Portanto, **não é correto importar para Broadwell a premissa de que pedido35× é necessariamente um cap rígido35×**. A orientação genérica da Variorum sobre frequência-cap é mais ampla e não substitui essa distinção por geração. Não foi feita escrita direta emPERF_CTL nem se passou a disputar o registrador com o driver.

Fontes completas e hashes: `sources/perf-ctl-citations.json`, `sources/linux-intel-pstate.rst`, `sources/variorum-perf-ctl.rst`; mapa de0x690 em `archive/initial-workspace/research-sdm-broadwell.txt`.

## Segurança e restauração

- Preflight de afinidades/cpusets repetido antes da execução; nenhum alvo ficaria sem CPU disponível.
- A redução/ensaio/restauração levou **37,860833339s**, dentro da janela autorizada.
- Online restaurado para **0–27**.
- Governadores, limites mínimos/máximos de cpufreq e EPB capturados antes do hotplug, restaurados e relidos.
- MSRs de ratio/override restaurados entre degraus e comparados a auditorias independentes antes/depois.
- RAPL/powercap inalterados.
- O harness passou em testes sintéticos de caminho normal, falha durante a carga, falha depois de desligamento parcial, autorização obrigatória e dry-run sem hardware.
- A proteção de sinais é software; não garante recuperação após SIGKILL, hard hang, reset ou perda de energia. Nada foi tornado persistente.

## Artefatos

- Controller commit: `a54a67e`.
- `experiment.jsonl`: journal original, intenções, telemetria, clocks e restauração.
- `experiment.jsonl.worker.log`: resultados computacionais.
- `experiment.jsonl.turbostat.log`: telemetria bruta.
- `msrs-before.json`, `msrs-after.json`: auditorias independentes.
- `kernel-window.jsonl`: mensagens originais do kernel.
- `summary.json`: agregação e SHA-256.
- `tests-red-window.txt`, `tests-green.txt`, `safety-green.txt`: validação sintética.

## Limite operacional atual

A rodada identificou o motivo de a prova anterior ficar abaixo do turbo nominal, mas **não encontrou método para passar de35×**. MailboxGET0x1C já retornou erro0x1f na rodada anterior. Opções seguintes exigem método novo e documentado de firmware/microcódigo ou identificação física do gerador de clocks antes de sequer considerar BCLK. Não foram executados EFI, SETs de mailbox, alterações de tensão/potência/proteção ou escrita deBCLK.
