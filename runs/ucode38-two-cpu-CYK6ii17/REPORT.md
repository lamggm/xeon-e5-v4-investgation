# Fronteira 35×/36× sob microcódigo de firmware 0x38 — resultado live

## Resultado

**Não foi alcançado 36× efetivo.** Com somente CPU0/CPU2 online, stock e pedido35× sustentaram3500MHz; pedido36× também ficou em3500MHz. O controle30× sustentou3000MHz. Esta janela removeu a ambiguidade de contagem de núcleos da execução anterior com28CPUs online.

O resultado coincide com a fronteira observada no ensaio anterior sob microcódigo0x40. Impedir a atualização Linux0x38→0x40 não liberou36× por esse caminho de override. Não prova um fuse específico, impossibilidade universal ou equivalência de todos os comportamentos entre microcódigos.

## Autorização, controlador e sequência

- Após o aborto inicial documentado em [CK4E7KGN](../ucode38-two-cpu-CK4E7KGN/REPORT.md), o usuário selecionou explicitamente **“Executar novamente com o validador corrigido”**, renovando a janela de até60s com o mesmo escopo.
- Controlador corrigido commitado ANTES da execução: **e224250**. SHA-256 de `scripts/ucode38_two_cpu_probe.py`: `4c283c633ada998644e68270c0f12f4d496578acd3d980378dd673042e9bb406`.
- Wrapper real: `sudo /usr/bin/bash scripts/run_ucode38_two_cpu_window.sh`. Hash gate passou novamente imediatamente antes do live.
- Microcódigo0xb000038, boot comdis_ucode_ldr, CPUID406F1, mesma DMI/BIOS. Preflight não encontrou processos de compilação nem afinidades/cpusets que ficariam sem CPU.
- Um worker escalar CPU2; durante a carga somente CPU0/CPU2 online, em dois núcleos físicos. Stock →30×→35×→36×→stock. Restore do ratio antes da reativação dos outros CPUs.
- Sem novos comandos mailbox, tensão, BCLK, potência, NVRAM, ME, flash ou reboot. Políticas originais foram preservadas/restauradas, não ajustadas para performance.

## Frequência efetiva e cálculo conferido

Fonte: `live.jsonl.turbostat.log`, Bzy_MHz da CPU2, com janelas assentadas selecionadas pelo harness. Não é leitura da tabela programada.

| Fase | Amostras válidas | Mínimo MHz | Mediana MHz | Máximo MHz |
|---|---:|---:|---:|---:|
| Stock antes | 4 | 3500 | 3500 | 3500 |
| Controle30× | 8 | 3000 | 3000 | 3000 |
| Pedido35× | 8 | 3500 | 3500 | 3500 |
| Pedido36× | 8 | 3500 | 3500 | 3500 |
| Stock depois | 4 | 3500 | 3500 | 3500 |

Os cinco workers retornaram `verified=true`, kindscalar e affinity[2]. O binário é o mesmo self-checking worker previamente recompilado e conferido por hash, sem AVX no hot loop inspecionado. Um ensaio curto negativo não é certificação de estabilidade prolongada.

## Limites, transições e restauração

- Janela completa de hotplug/restauração: **30,52s**, dentro do limite autorizado.
- Máximo observado nas412 amostras de telemetria: **51°C**.
- No intervalo assentado correspondente ao candidato36×:61 amostras do monitor, pedidoPERF_CTL35×, flags ativos decodificados de0x690 iguais a0, sem térmico ativo; package **21,41–24,05W**. LimitesPL1/PL2 continuaram135/162W.
- O pedido35× emPERF_CTL é observação, não prova isolada de cap do kernel: gerações posteriores a Sandy Bridge podem escolher outros turbo P-states suportados. Não houve escrita direta emPERF_CTL neste teste.
- Incluindo transições, apareceram pedidos17×/35× e máscara0xa000 do decoder. Não rotular esses flags de consequência/transição como causa térmica/elétrica do clamp. A análise assentada está separada em `verified-results.json`.
- Três overrides ativados e três restaurações; cinco fases completas. Controle, wrapper e auditoria final retornaram sucesso de execução/restauração, **não sucesso de overclock**.
- Auditoria externa somente leitura antes/depois confirmou identidade, MSRs de CPU0/2, todas as políticas, contadores de throttling, BIOS_CNTL e taint iguais. Online0-27 restaurado; afinidade do controlador também restaurada.
- Kernel mostrou os eventos esperados de offline/online e avisoCPU_OUT_OF_SPEC por WRMSR0x1AD, incluindo rate-limit de mensagens anteriores. Nenhum MCE, hardware error ou evento térmico adicional aparece no log capturado. O taint já existente não foi apagado.

## Correção e evidência de software

O primeiro validador confundia contadores dinâmicos de cpuinfo com capacidade física do SKU. A correção exige exatamente2 cores/2 siblings no modo reduzido, mantendo os gates completos separados e CPUID/modelo/microcódigo/core IDs/boot exatos. Agora a checagem corrigida passou no hardware durante toda a janela, validando a correção além da fixture sintética.

Todos107 testes passaram antes desta execução:105 checks de software mais2 integrações sintéticas adicionais. RED/GREEN e resultados em `../ucode38-two-cpu-preparation-20260913-130926/fixed-validation/`. Testes sintéticos são identificados como tais e não substituem os journals live.

Evidências:
- `live.jsonl`: transações, telemetria, resultados e auditoria completa.
- `live.jsonl.worker.log`: cinco resultados de cálculo.
- `live.jsonl.turbostat.log`: frequências e potência observadas.
- `kernel-window.log`, `wrapper-summary.json`: pós-condições do wrapper.
- `verified-results.json`: agregação programática com fronteira assentada e transições separadas.
- `../ucode38-two-cpu-preparation-20260913-130926/before-fixed-live.json` e `after-fixed-live.json`: auditoria independente.
- `../ucode38-two-cpu-preparation-20260913-130926/fixed-invocation-result.json`: retorno real dos comandos.

## Limite da investigação

Esta via de ratio falhou em produzir36× com ambos os microcódigos testados e com a contagem de núcleos controlada. Nenhuma alteração adicional foi aplicada após esse resultado. Não repetir automaticamente o mesmo teste nem ampliar para outros MSRs/opcodes.

BCLK seria outro mecanismo, não desbloqueio de multiplicador36×. Seu eventual uso continua condicionado à identificação do PLL físico e distribuição de clocks. A presença dos módulosICC não supre essa identificação. Não há fundamento aqui para elevar tensão, desativar proteção ou fazer flash experimental. O boot normal continua sendo a escolha recomendada no próximo reinício coordenado; nenhum reboot foi agendado.
