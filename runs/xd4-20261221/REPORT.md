# E5-2680 v4 na X99-XD4 V2.0

Em 21/12/2026, a tabela de turbo do E5-2680 v4 coincidiu com a da Qiyida H9S publicada por outro pesquisador. **O primeiro alvo que excede a tabela com 14 núcleos ativos é 30×.** No caso de um ou dois núcleos ativos, o primeiro é 34×. O Turbo estava habilitado. Nenhuma alteração de multiplicador foi tentada nesta coleta.

| Núcleos físicos ativos | Limite lido | Frequência aproximada com BCLK de 99,90 MHz |
|---|---:|---:|
| 1–2 | 33× | 3.297 MHz |
| 3 | 31× | 3.097 MHz |
| 4 | 30× | 2.997 MHz |
| 5–14 | 29× | 2.897 MHz |

São tetos por faixa. O [CPU-Z](cpuz.json) capturou 2.897,23 MHz como maior leitura entre os núcleos em um instante separado dos cálculos. Essa captura não determina quantos núcleos estavam ativos nem prova frequência sustentada. A [Intel](https://www.intel.com/content/www/us/en/products/sku/91754/intel-xeon-processor-e52680-v4-35m-cache-2-40-ghz/specifications.html) especifica base de 2,40 GHz, turbo máximo de 3,30 GHz e TDP de 120 W.

A [continuação em Linux](../xd4-linux-20261221/REPORT.md) cobre as intervenções posteriores e o resultado do mailbox.

## O que se aplica a esta máquina

Windows 11 Pro build 26200, hipervisor presente. Broadwell-EP M0, CPUID 406F1, 14C/28T, microcódigo 0x0B000038 pelo CPU-Z e pelo registro nos 28 processadores lógicos. DMI INTEL X99-XD4 V2.0, AMI 5.11 de 06/05/2025. CPU-Z identifica C612 rev. 05, PCI LPC 8086:8D44 e SMBus 8086:8D22. O nome DMI não identifica sozinho a revisão elétrica ou a memória flash.

Os 28 blocos do relatório CPU-Z 2.20.2 concordam nos nove MSRs selecionados. 0x1AD e 0x1AE reproduzem a tabela da interface. 0xCE[28]=1 e 0x194[20]=0 coexistem com essa tabela e não demonstram acesso a ratios extras. Os campos de 0x606 e 0x610 indicam PL1 de 120 W e PL2 de 144 W habilitados, com o bit 63 de 0x610 em 1. Esse bit diz respeito aos limites de potência. Não identifica a causa do bloqueio de multiplicador. A captura não trouxe 0x1AC nem uma resposta local do OC Mailbox.

| Evidência | 2680 v4 / XD4 local | 2680 v4 / H9S | 2690 v4 / X99-P4 |
|---|---|---|---|
| 0x1AD | 1D1D1D1D1E1F2121 | 1D1D1D1D1E1F2121 | 2020202020212323 |
| 0x1AE | 1D1D1D1D1D1D1D1D | 1D1D1D1D1D1D1D1D | 2020202020202020 |
| 1–2 / 14 núcleos | 33× / 29× | 33× / 29× | 35× / 32× |
| Mailbox GET 01, domínio 0 | Sem dado | 0x221 | 0x223 |

- A [etapa 01 da H9S](https://github.com/gotardokaique/xeon-v4-clock-research/blob/1c0fad611205b26eeebddbc1a5fa9cad546bfc78/docs/etapas/01-plataforma-cpu-msr.md) relata rejeição do pedido 30× pelo mailbox. A [etapa 16](https://github.com/gotardokaique/xeon-v4-clock-research/blob/1c0fad611205b26eeebddbc1a5fa9cad546bfc78/docs/etapas/16-clocklab-heci-turbo-runtime.md) relata 28,99× em 15 condições UEFI, sem controle da atividade dos demais núcleos. A captura UEFI também coincide com a XD4 em 0xCE e 0x194. Essa concordância permite comparar o estado inicial, sem garantir resposta idêntica a escritas.
- No 2690 v4, o pedido de 36× ficou em 35× com dois físicos disponíveis, tanto sob [0x38](../ucode38-two-cpu-CYK6ii17/REPORT.md) como sob [0x40](../two-core-20260912/REPORT.md). A tabela de restauração em [controlled_turbo.py](../../scripts/controlled_turbo.py) pertence ao 2690 v4. Não usar esse controlador na XD4. O [registro inicial](../../archive/initial-workspace/turbostat-before.txt) também indica seleção cTDP 0 no 2690.
- O [v3x4](https://github.com/freecableguy/v3x4/issues/21) tem resultado negativo para esse método em Broadwell. Os forks [Mysli0210](https://github.com/Mysli0210/v3x4) e [BapiGso](https://github.com/BapiGso/v3x4) tratam o suporte como experimental. [SenorX99](https://github.com/StalinVoter/SenorX99-Firmware-Toolkit) e [SnowMod](https://github.com/snow930/SnowMod-X99BIOS) não demonstram multiplicador livre no 2680 v4.
- A [validação de 3.912 MHz](https://valid.x86.fr/hlp6cj) mostra 31× e BCLK informado de 126,2 MHz. Isso deixa o multiplicador dentro da faixa original. O [relato sobre XD4 e H9S](https://winraid.level1techs.com/t/guide-overclock-bios-mods-for-chinese-x99-mbs/104683/134) não valida a troca de firmware entre estas placas nem demonstra ganho por ratio.

## Por que 1.901 MHz merece atenção

Os eventos 55 de Microsoft-Windows-Kernel-Processor-Power deste boot (grupo 0, CPUs 0–27) anunciam estados ACPI P/T com frequência nominal de 1.901 MHz, máximo de 100% e mínimo de 63%. Win32_Processor.MaxClockSpeed também informa 1.901. O registro ~MHz informa 2.394. Plano equilibrado, máximo de 100%, sem limite explícito em MHz e boost agressivo no momento da consulta.

O campo de seleção 0x64B[1:0] vale 1, o nível 1 em 0x649[23:16] vale 19× e o nominal em 0x648 vale 24×. O CPU-Z mostra 120 W nos dois níveis. A leitura segue o [manual da Intel](https://www.intel.com/content/dam/develop/external/us/en/documents-tps/335592-sdm-vol-41.pdf) e a [decodificação do Linux](https://code.googlesource.com/linux/torvalds/linux/+/24a0b5e196cf70ccff97bc0add6fa7178ad50cc4/drivers/cpufreq/intel_pstate.c). A proximidade entre 19× e a referência ACPI é uma hipótese para investigar. Nenhum teste isolou quem escolheu esse nível ou o efeito de mudá-lo.

Na [janela de 2,07 s](counters.json) na CPU lógica 2, a razão entre os deltas dos contadores brutos e suas bases deu 118,10% de desempenho e 2.245,1 MHz em ActualFrequency. A referência implícita é 1.901,1 MHz. Aplicar o mesmo percentual a 2.394 MHz daria 2.827,3 MHz. Essa última conta ilustra a sensibilidade à referência escolhida. Não é uma medição direta de clock.

## Verificação independente

O [código gerado pelo JIT](chain-jit.txt) contém oito IMUL dependentes de 64 bits por volta. Com a [latência de três ciclos no Broadwell](https://uops.info/html-instr/IMUL_R64_R64.html), 925,69 milhões de multiplicações por segundo na janela longa equivalem a cerca de 2.777 MHz de trabalho entregue. Isso é incompatível com um teto rígido de 1.901 MHz sob esse modelo. Escalonamento, interrupções, SMT, virtualização e o trabalho do laço afetam a estimativa. Ela não substitui APERF/MPERF.

| [Rodadas curtas](windows.json) | Mediana por trabalhador em milhões de multiplicações/s, por rodada | Sobreposição dos intervalos |
|---|---|---|
| CPU lógica 2 | 926,13 / 922,63 / 923,11 | 103,66–104,05 ms |
| Um trabalhador por núcleo físico | 892,84 / 810,92 / 881,27 | 94,36–104,07 ms |

Os 46 resultados foram verificados em C# e Python. Havia 18–25% de uso geral indicado antes das rodadas curtas. Afinidade e sobreposição de intervalos não garantem execução contínua nem isolamento de núcleos. Não houve controle térmico contínuo ou teste prolongado de estabilidade. Estes scripts não escrevem em MSRs, BIOS, tensão, BCLK, políticas de energia ou proteções. O CPU-Z foi usado separadamente com elevação para diagnóstico.

## Como reproduzir

A partir da raiz, com Python 3.10 ou superior, sem acessar o hardware:

```sh
python scripts/checks_xd4.py
python scripts/check_windows_stock.py runs/xd4-20261221
```

Para um relatório CPU-Z em inglês no formato de texto da versão testada, guarde o original em private/ e revise apenas o resumo. O original pode conter números de série e dados de dispositivos.

```sh
python scripts/cpuz_406f1.py private/cpuz/xd4_stock_20261221.txt
```

No PowerShell 7.2+ de 64 bits, o modo padrão só inventaria. Os parâmetros opcionais executam os cálculos breves com a configuração corrente, sem sensor de corte térmico. Use uma pasta nova para preservar os dados.

```powershell
./scripts/windows_stock.ps1
$dir = New-Item -ItemType Directory -Path "private/stock-$(Get-Date -Format yyyyMMdd-HHmmss)" -ErrorAction Stop
./scripts/windows_stock.ps1 -Sample | Set-Content "$dir/windows.json"
./scripts/windows_stock.ps1 -Counters | Set-Content "$dir/counters.json"
python scripts/check_windows_stock.py $dir.FullName
```
