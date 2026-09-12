# Investigação de impeditivos — térmico, potência, política e instruções

## Resultado operacional

**Não foi obtido clock acima de 35×.** Foram executadas quatro matrizes, cada uma com um worker na CPU2 e seis fases: stock → controle30× → 34× → 35× → 36× → stock. Foram **24 fases com verificação computacional**, totalizando 10945520 blocos verificados. Nenhum erro aritmético foi detectado nessas cargas curtas; isso não equivale a certificação de estabilidade prolongada.

Código executado nas quatro matrizes: `b9a52b8` (controlador, worker e testes commitados antes da execução). Build, hashes e flags em [build.json](build.json). As desassemblagens dos loops estão em `worker-scalar.asm` e `worker-sse2.asm`.

| Carga / política | Controle30×, mediana MHz | Candidato35×, máximo MHz | Candidato36×, máximo MHz | Pico térmico |
|---|---:|---:|---:|---:|
| Inteiro escalar, original | 2999,5 | 3308 | 3309 | 52 °C |
| SSE2, original | 3000 | 3306 | 3276 | 54 °C |
| Inteiro, EPB=0 | 3000 | 3319 | 3290 | 54 °C |
| Inteiro, governor performance | 3000 | 3332 | 3311 | 56 °C |

Medidas: `turbostat Bzy_MHz`, CPU2, Busy>=80%, janelas assentadas. [Resumo completo por fase](summary.json); journals `scalar-none.jsonl`, `sse2-none.jsonl`, `scalar-epb.jsonl`, `scalar-performance.jsonl`, respectivos `.turbostat.log` e `.worker.log`.

## Impeditivos examinados

### 1. Térmico / PROCHOT

- Pico global: **56 °C**, contra preflight<90 °C e corte>=98 °C; referência de temperatura observada103 °C.
- Nenhum aumento dos contadores core/package de throttling.
- Nenhum status atual térmico, PROCHOT externo ou critical temperature observado no package0x1B1 ou worker0x19C. Logs package térmicos/potência permaneceram zero.
- Logs históricos do worker permaneceram `0x0280`; não foram limpos nem tratados como ocorrência desta rodada.
- **Conclusão:** não há evidência de bloqueio térmico nos ensaios. Polling de50ms não exclui todo transiente.

### 2. Potência, clamp, corrente e VRM

Leituras brutas: `0x606=0x00000000000a0e03`, `0x610=0x0007851000158438`, `0x614=0x002f087001b80438`.

- PL1=**135 W**, enabled e clamp ativos; janela codificada1s.
- PL2=**162 W**, enabled e clamp ativos; janela codificada7,8125ms.
- Lock de0x610 não setado. Isso permite configurar o registrador, **não** significa OC desbloqueado.
- Pico package medido nas janelas assentadas: **28,19 W**. Muito abaixo de PL1/PL2.
- Em0x690, nenhum status atual de PROCHOT, thermal, power budget, platform services, autonomous utilization, VR thermal, EDP ou multi-core turbo apareceu. Só foram vistos flags de consequência13–15; têm escopo package e não isolam a causa na CPU2.
- Logs conhecidos de0x690 constantes `0xe042`; incluem histórico térmico/VR anterior. Como já estavam setados, sua ausência de transição não exclui nova ocorrência entre amostras.
- Worker0x19C sem status atual de potência/corrente/cross-domain observado; logs constantes. CPUID leaf6 EAX=`0x77` enumera DTS/power-limit notification/package thermal, mas não HWP. O mapa model-specific lista current/cross-domain; não inventar que todos os predicados arquiteturais genéricos são satisfeitos.
- **Conclusão:** potência e corrente não estão implicadas pelos dados disponíveis. Não há motivo medido para elevar PL1/PL2, desativar clamp ou proteção de VRM. Não se exclui todo limite elétrico instantâneo ou proprietário.

### 3. Clock modulation, turbo e política de energia

- 0x19A=0 em todos os28 CPUs lógicos: modulação de duty-cycle desabilitada.
- Turbo habilitado; `intel_pstate` passive, `intel_cpufreq`, teto publicado3500000kHz, max_perf_pct100.
- 0x1A0 da CPU2=`0x850089`; 0x1FC=`0x29040059`; 0x194=0.
- EPB6→0 não elevou o clock acima de35×. Governor schedutil→performance também não.
- Alterações feitas **separadamente**, só no alvo definido, journalizadas e restauradas. A comparação de políticas inclui todos os EPBs lógicos para detectar efeitos no SMT.
- Pedido de desempenho e teto de cpufreq não são frequência efetiva nem prova de OC; em arquiteturas pós-Sandy Bridge o pedido de um P-state turbo não determina sozinho o maior turbo suportado pelo hardware.

### 4. Tipo de instrução

- Compilado com `-mno-avx -mno-avx2 -fno-tree-vectorize`, sem fast-math.
- Loop inteiro tem XOR/shifts; loop SSE2 tem operações escalares `mulsd`/`addsd`.
- Cada bloco confere resultado esperado; testes com erro injetado retornaram falha.
- **AVX no loop de teste não explica o resultado.** Isso não prova ausência de AVX em processos de fundo nem elimina efeitos globais não medidos.

### 5. Mailbox — consulta específica, sem SET

Foi executado **um único GET0x1C na CPU2**, após preflight idle, conforme implementação Linux selecionada para06_4F. Código do ensaio: `e66d65c`; fonte Linux pinada e SHA-256 conferidos independentemente.

- Requisição: `0x8000001c00000000` em0x150.
- Uma escrita e uma leitura de resposta; sem retransmissão/fallback.
- Resposta: **`0x0000001f00000000`**, completion **31 / 0x1f**, busy desativado.
- **A consulta falhou. Não retornou ratio utilizável.** Não foi atribuído um nome de erro de outra geração, nem isso foi interpretado como prova de impossibilidade universal de OC.
- Não se tentou0x01,0x02 ou qualquer SET: não foi encontrado contrato primário específico para406F1 suficiente para classificá-los como seguros.
- Nenhum replay/rollback de0x150 foi feito: é estado de comando/resposta, não configuração.

Evidência: [mailbox-cpu2.jsonl](mailbox-cpu2.jsonl), [auditoria do protocolo](../../sources/mailbox-query-audit.md), [fonte Linux pinada](../../sources/turbo_max_3-linux-v6.12.c).

## Restauração e integridade

- MSRs de capacidade/OC Lock, semáforo e tabelas stock iguais ao original nas auditorias independentes após cada matriz e após mailbox.
- EPB voltou a6 e governor a schedutil. Limites RAPL e demais políticas capturadas iguais antes/depois de cada matriz.
- Nenhum processo de carga/collector remanescente após os testes.
- Janela do kernel das quatro matrizes: somente avisos associados às escritas MSR/CPU_OUT_OF_SPEC; nenhum MCE ou evento térmico registrado. Taint histórico não é apagado pelo rollback.
- Sem alteração de tensão, BCLK, BIOS, microcódigo, proteções, limites de potência ou CPUs online. Nenhum container foi pausado/interrompido.

## Correção da documentação do guard

A auditoria encontrou uma interpretação anterior incorreta: **Reading Valid bit31 pertence a0x19C do núcleo**. O SDM071 reserva63:23 em0x1B1 do package. A checagem legada de bit31 no package foi mantida como condição conservadora específica do estado observado deste host, **não** validade arquitetural. Os novos ensaios acrescentaram0x19C da CPU2 com seu bit de validade correto. Nenhuma proteção foi relaxada para produzir os resultados.

[Auditoria de registradores](../../sources/limit-audit.md); [trecho do SDM verificado independentemente](../../sources/sdm-package-thermal-excerpt.txt).

## O que permanece aberto — sem declarar “todos os métodos existentes testados”

1. **Contagem de núcleos físicos ativos / teto interno por SKU.** Um worker não elimina tarefas que acordam os outros núcleos. Ratios uniformes removem bins de software não alterados, mas não provam que o hardware abandonou limites internos de fábrica. Nem35× sustentou o alvo; não foi localizado um limite exato35/36.
2. Próximo ensaio causal útil: janela com apenas dois núcleos físicos online para tornar elegível o turbo stock35× enquanto monitor e worker continuam separados. Isso muda a capacidade do host inteiro e pode atrasar serviços/builds/SSH; **não foi executado nem autorizado como uma janela de serviço específica nesta rodada**.
3. Escrita direta de PERF_CTL acima do pedido do driver, mudança de microcódigo, BIOS/EFI, tensão e limites elétricos não foram tentadas. São mecanismos distintos, exigem justificativa/validação específica; não devem ser vendidos como métodos já comprovados.
4. BCLK exige identificar PLL/distribuição de clocks. Ele poderia elevar MHz sem elevar o multiplicador acima35×; não confundir objetivos. Sem identificação do gerador e riscos de memória/I/O, permanece bloqueado.

**Síntese:** os dados não apontam calor, PL1/PL2, clock modulation, EPB, governor ou AVX do worker como explicação suficiente. O caminho de override limita para baixo, mas não demonstrou elevação. A consulta GET1C não forneceu metadado útil. Não existe evidência nesta rodada de sucesso>35×.
