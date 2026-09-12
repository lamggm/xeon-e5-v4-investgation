# Auditoria de limites — Xeon E5-2690 v4 / CPUID 406F1

**Escopo:** auditoria documental e dos arquivos existentes; nenhum acesso a `/dev/cpu/*/msr`, WRMSR, carga de CPU, alteração de BIOS, código ou Git. Único artefato: este relatório. Revisão documental principal: Intel SDM 071 (outubro/2019).

## Conclusão

- **O dicionário `CLIPPING` atual está correto para 0x690/06_4FH.** Não trocar seus bits pelo mapa de 0x64F de Skylake. A limitação está na interpretação: escopo **Package**, flags 13–15 descrevem resultados, não identificam necessariamente a causa nem o núcleo CPU2.[1]
- O controlador conserva o valor bruto, mas só nomeia status atuais: **não decodifica os logs sticky**, não mede RAPL 0x606/0x610/0x614 e não lê 0x19C do núcleo do worker. Portanto, não permite excluir definitivamente potência/corrente como causa.
- **Erro documental adicional:** `decode_package()` exige bit 31 em **0x1B1**, mas o SDM citado reserva os bits 63:23 desse MSR; “Reading Valid” no bit 31 pertence a **0x19C**. O bit observado no package pode funcionar nesta implementação, mas não está validado por essa referência; não chamar essa exigência de validação arquitetural.[1][3]

## 1. Aplicabilidade, escopo e mapa exato de 0x690

SDM vol. 4 §2.16.2, pp. impressas 2-261–262 (PDF 277–278), identifica **06_4FH** e diz: “supports the MSR interfaces listed in Table 2-20, Table 2-21, Table 2-29, Table 2-34, Table 2-36, and Table 2-38.” A tabela 2-36, pp. 2-254–257 (PDF 270–273), registra `690H`, `MSR_CORE_PERF_LIMIT_REASONS`, escopo **Package**, “Indicator of Frequency Clipping in Processor Cores”.[1]

| Bit atual | Bit sticky | Nome exato na tabela 2-36 (status) | Nome no código |
|---:|---:|---|---|
| 0 | 16 | PROCHOT Status | external_prochot |
| 1 | 17 | Thermal Status | thermal |
| 2 | 18 | Power Budget Management Status | power_budget |
| 3 | 19 | Platform Configuration Services Status | platform_config |
| 5 | 21 | Autonomous Utilization-Based Frequency Control Status | autonomous_utilization |
| 6 | 22 | VR Therm Alert Status | vr_thermal |
| 8 | 24 | Electrical Design Point Status | electrical_design |
| 10 | 26 | Multi-Core Turbo Status | multi_core_turbo |
| 13 | 29 | Core Frequency P1 Status | below_p1 |
| 14 | 30 | Core Max N-Core Turbo Frequency Limiting Status | below_max_n_core_turbo |
| 15 | 31 | Core Frequency Limiting Status | below_os_request |

Tabela acima transcrita de [1]. Reservados: 4, 7, 9, 11–12; respectivos 20, 23, 25, 27–28; e 63:32. Máscara conhecida de status: `0xe56f`; logs conhecidos: `(raw >> 16) & 0xe56f`. Guardar também `raw`, sem atribuir nomes a reservados.[1]

**Semântica decisiva:** bits 0–3, 5–6, 8 e 10 referem-se a redução abaixo do pedido do SO por seus motivos específicos. PBM não é literalmente “PL1 atingido”; EDP inclui, mas não se limita a, corrente máxima. Bit 13: “When set, frequency is reduced below max non-turbo P1.” Bit 14: “When set, frequency is reduced below max n-core turbo frequency.” Bit 15 indica abaixo do pedido do SO. Nenhum desses três últimos identifica sozinho um mecanismo de bloqueio de overclock.[1]

Para os logs: “This log bit will remain set until cleared by software writing 0.” A leitura não os limpa. **Não limpar nesta investigação.** Um log já alto no início não localiza o evento no ensaio; uma transição 0→1 fornece evidência nova, mas a ausência de transição num log previamente alto é inconclusiva. Escopo Package permite leitura em CPU0, porém não autoriza atribuir o motivo exclusivamente ao worker CPU2.[1]

**0x64F:** nesta revisão aparece, por exemplo, na tabela 2-39 de Skylake e sucessores (p. 2-272/PDF 288) e na tabela 2-12 de Goldmont; não está na cadeia aplicável a 06_4FH. Não tratá-lo como alias portátil de 0x690 nem recomendar sua leitura como diagnóstico documentado deste Xeon. Ausência de documentação não prova o comportamento de um RDMSR não documentado.[1]

## 2. RAPL: 0x606, 0x610 e 0x614

Todos têm escopo **Package**. 0x606 vem da tabela 2-36, pp. 2-253–254; 0x610 e 0x614 da tabela 2-20 herdada, p. 2-175. Definições detalhadas: vol. 3B §§14.9.1/14.9.3, pp. 14-38–41, figuras 14-35/36/38.[1][3]

### Unidades — 0x606 MSR_RAPL_POWER_UNIT (RO)

| Campo | Decodificação |
|---|---|
| PU, bits 3:0 | `power_unit_W = 2**(-PU)` |
| ESU, bits 12:8 | `energy_unit_J = 2**(-ESU)` |
| TU, bits 19:16 | `time_unit_s = 2**(-TU)` |

Usar os campos **lidos**, não valores presumidos. A tabela 2-36 especifica ESU padrão `0EH`, diferente do padrão genérico `10000b` do vol. 3B. A exceção DRAM 0x619 usa 15,3 µJ nessa tabela; não aplicar automaticamente a unidade package a DRAM. Isso não muda a fórmula da energia package em 0x611.[1][3]

### Limites programados — 0x610 MSR_PKG_POWER_LIMIT

| Item | PL1 | PL2 |
|---|---|---|
| Valor em unidades de potência | bits 14:0 | bits 46:32 |
| Enable (0=desabilitado, 1=habilitado) | bit 15 | bit 47 |
| Clamp | bit 16 | bit 48 |
| Janela codificada | bits 23:17 | bits 55:49 |
| Y (expoente) | bits 21:17 | bits 53:49 |
| Z (fração) | bits 23:22 | bits 55:54 |

Potência = valor × unidade W. Janela = `2**Y * (1 + Z/4) * time_unit_s`. **Lock = bit 63**, não bit 31; reservados 31:24 e 62:56. Fonte: figura 14-36 e texto, pp. 14-39–40.[3]

Citações: “Each power limit provides independent clamping control that would permit the processor cores to go below OS-requested state to meet the power limits.” E: “Lock (bit 63): If set, all write attempts to this MSR are ignored until next RESET.” Portanto, clamp=0 **não desabilita** o limite; enable é independente. Lock=1 informa proteção de configuração, **não** que o limite está sendo atingido. O campo temporal de PL2 pode ser fixo em hardware.[3]

Há um aparente erro editorial: o texto de clamp PL2 repete “bits 23:17”; a figura e a definição explícita de janela PL2 usam **55:49**. Preservar essa discrepância em vez de copiar silenciosamente a janela PL1.[3]

### Informações de faixa — 0x614 MSR_PKG_POWER_INFO

| Campo | Bits | Interpretação |
|---|---|---|
| Thermal Spec Power | 14:0 | valor × unidade W; não potência instantânea |
| Minimum Power | 30:16 | valor × unidade W; parâmetro de faixa |
| Maximum Power | 46:32 | valor × unidade W; parâmetro de faixa, não PL2 atual |
| Maximum Time Window | **ver discrepância abaixo** | não confundir com janela programada em 0x610 |

O vol. 3B diz literalmente “MSR_PKG_POWER_INFO is a read-only MSR.” A tabela 2-20 do vol. 4 o rotula R/W: divergência de acesso na própria documentação, irrelevante para a autorização desta auditoria, que é somente leitura.[1][3]

**Janela máxima: não há uma única descrição consistente nas fontes consultadas.** Vol. 3B p. 14-41: “Maximum Time Window (bits 53:48): The unsigned integer value is the equivalent of largest acceptable value to program the time window of MSR_PKG_POWER_LIMIT.” O texto refere a unidade temporal, mas não explicita a fórmula Y/Z nesse campo.[3]

Em contraste, o datasheet **específico E5 v4**, vol. 2 §5.1.3, p. 75, documenta `PACKAGE_POWER_SKU` (registro **PCI CFG**, bus 1/device 30/function 0/offset 0x84) com **54:48**, X=54:53 e Y=52:48: “The timing interval window is Floating Point number given by 1.x * power(2,y).” Isso corresponde a `2**Y * (1 + X/4) * time_unit_s`. Também diz: “The maximal time window allowed for the SKU. Higher values will be clamped to this value.”[4]

**Recomendação de auditoria:** guardar o bruto e os campos de potência; para a janela máxima, declarar a discrepância de seis/sete bits e a proveniência de qualquer interpretação. O formato de sete bits tem apoio específico no datasheet, mas a página consultada descreve PCI CFG, não demonstra por si só identidade bit a bit com MSR 0x614. Não declarar resolvida essa equivalência nem importar uma regra Goldmont. Isso não impede decodificar corretamente PL1/PL2 e suas janelas em 0x610.[1][3][4]

## 3. Térmico/potência/corrente: 0x19C versus 0x1B1

| Status / log | 0x19C IA32_THERM_STATUS — Core | 0x1B1 IA32_PACKAGE_THERM_STATUS — Package |
|---|---|---|
| 0 / 1 | Thermal Status / log | Package Thermal Status / log |
| 2 / 3 | PROCHOT# ou FORCEPR# externo / log | Package PROCHOT# externo / log |
| 4 / 5 | Critical Temperature / log | Package Critical Temperature / log |
| 6 / 7 | Thermal Threshold #1 / log | Package Threshold #1 / log |
| 8 / 9 | Thermal Threshold #2 / log | Package Threshold #2 / log |
| 10 / 11 | Power Limitation / log | Package Power Limitation / log |
| 12 / 13 | Current Limit / log | **Reservados** |
| 14 / 15 | Cross Domain Limit / log | **Reservados** |
| 22:16 | DTS relativo ao TCC | Package DTS relativo ao TCC |
| 31 | Reading Valid | **Reservado pelo SDM citado** |

Fontes: vol. 4 tabela 2-36 pp. 2-251–252 (inclui explicitamente corrente/cross-domain em Broadwell-EP), tabela 2-2 pp. 2-13/16–17; vol. 3B §14.4.5 fig. 14-10, §14.7.5.2 e §14.8 fig. 14-33.[1][3]

- Enumerar CPUID: TM via leaf 1 EDX bit 22; DTS via leaf 6 EAX bit 0; power-limit notification via leaf 6 EAX bit 4; package thermal via leaf 6 EAX bit 6. A tabela arquitetural condiciona current/cross-domain a leaf 6 EAX bit 7 (HWP); a tabela específica 2-36 lista esses campos. Registrar a capacidade real; não inferir de flags zero que o recurso existe ou que HWP está habilitado.[1][3]
- **0x19C bit 12:** “indicates an electrical current limit (e.g. Electrical Design Point/IccMax) is being exceeded and is adversely impacting energy efficiency optimizations.” Bit 14: “another hardware domain (e.g. processor graphics) is currently limiting energy efficiency optimizations in the processor core domain.” É um exemplo de domínio, não prova da presença de iGPU neste Xeon.[3]
- **0x1B1 bit 10:** “Indicates package power limit is forcing one ore more processors to operate below OS-requested P-state.” O texto permite origem em core ou uncore; examinar 0x19C ajuda a localizar. Não transplantar os bits 12–15 do core para o package.[3]
- Logs térmicos são sticky R/WC0; status são RO. Limiar térmico configurável não é automaticamente TCC ativo. O bit 0 de 0x1B1 sozinho não cobre PROCHOT externo, critical temperature nem power limitation.[1][3]
- Temperatura = referência TCC menos DTS. 0x1A2 bits 23:16 fornece Temperature Target na tabela 2-36; em 0x1B1 o SDM lista 63:23 como reservados, diferentemente do “Reading Valid” explícito de 0x19C. Não alterar proteções com base apenas nesta auditoria; qualquer correção do guard exige validação separada.[1][3]

## 4. Confronto com os arquivos e o ensaio existente

Inspecionados: `scripts/controlled_turbo.py`, especialmente linhas 78–85, 156–166 e 191–197; `archive/initial-workspace/research-sdm-broadwell.txt`; `research-haswell-energy.txt`; `runs/boundary-20260912/experiment.jsonl`. O texto local Broadwell corresponde integralmente a um trecho do PDF 071 após normalização apenas de espaços. O artigo de Hackenberg et al. é sobre **Haswell-EP/v3**, não autoridade para substituir o mapa Broadwell-EP.

Reagregação do journal, sem executar o controlador: **505 amostras**. Em 0x690, bits atuais 0,1,2,3,5,6,8,10 nunca aparecem; bit 13 aparece em 67 amostras, bit 14 em 3 e bit 15 em 470. Logs altos constantes em todas: `0xe0c2`, dos quais `0xe042` são conhecidos e `0x0080` é reservado (bit absoluto 23). Logs conhecidos: thermal, VR thermal, abaixo de P1, abaixo do máximo n-core e abaixo do pedido. **Histórico pré-existente não é throttle atual**; não inventar nome para o reservado.

Em 0x1B1, os bits 0–11 ficaram zerados nas 505 amostras. Isso é evidência negativa de eventos térmicos/potência **observados nesse registro e intervalo**, não prova universal de inexistência de limite. O journal não contém as leituras RAPL nem 0x19C do worker necessárias à exclusão mais forte. Os bits genéricos 13–15 de 0x690 não explicam sozinhos por que as fases elevadas não alcançaram o alvo.

**Diagnóstico complementar estritamente RO:** capturar capacidades CPUID e topologia; ler 0x606/0x610/0x614 e 0x1B1/0x690 uma vez por package; 0x19C no core de CPU2 (e outros cores representativos se necessário); conservar brutos/status/logs, timestamps e pedido de CPU2. Correlacionar energia package 0x611 em intervalos definidos com os limites habilitados e clocks efetivos. Ausência de flags em amostras espaçadas não exclui transientes. Não limpar logs, elevar limites, alterar clamp/enable/lock ou emitir comandos de mailbox.

**Limitação de fonte:** o guia térmico E5 v4 adicional retornou HTTP 403; a extração alternativa não estava configurada. Não foi usado como evidência. Permanecem explicitamente abertas a equivalência PCI/MSR da janela máxima de 0x614 e a semântica implementada do bit 31 de 0x1B1.

## Sources

[1] https://kib.kiev.ua/x86docs/Intel/SDMs/335592-071.pdf
[3] https://kib.kiev.ua/x86docs/Intel/SDMs/253669-071.pdf
[4] https://cdrdv2-public.intel.com/333810/xeon-e5-v4-datasheet-vol-2.pdf
