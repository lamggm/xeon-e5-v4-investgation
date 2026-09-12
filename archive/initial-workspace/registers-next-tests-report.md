# Xeon E5-2690 v4 — registradores, métodos E3/v3 e próximos ensaios

## Conclusão operacional

Ainda não foi identificado um método reproduzível de elevar este E5-2690 v4 acima do turbo original. Isso não equivale a uma prova de impossibilidade. Há perguntas experimentais que o teste de 30×/38× não respondeu: se limites intermediários são aceitos, se a mailbox expõe capacidades adicionais neste SKU e quanto a política energética influencia a seleção de frequência.

Nesta rodada houve pesquisa, leitura de registradores nas CPUs lógicas 0 e 2, inspeção PCI/sysfs e desassemblagem do workload. Não houve alteração de ratios, tensão, BCLK, limites de potência, proteções, BIOS ou microcódigo. Nenhum comando de mailbox foi enviado.

## 1. Estado observado no hardware

CPU: Intel Xeon E5-2690 v4, família6/modelo79/stepping1, microcódigo `0xb000040`. Placa DMI `X99-P4 V8.2`, BIOS5.11 de02/19/2025.

O PCI identifica o LPC como **HM55, 8086:3b09**, e o SMBus como **5 Series/3400, 8086:3b30**. Portanto, não basta encontrar um procedimento para uma placa anunciada como X99. Não há gerador de clock identificado entre os clientes I2C já enumerados; não foi feita varredura de SMBus.

| Registro/estado | Leitura | Interpretação delimitada |
|---|---|---|
| `0xCE` | `0xa0080c3bf2811a00` | Bit28=1: indicador de programação de ratios; não é desbloqueio irrestrito. |
| `0x194` | `0` | Bit20, usado como OC/Flex Ratio Lock nas implementações consultadas, já está zerado. Não há esse bit para simplesmente limpar. |
| `0x1AC` | `0` | Override inativo. |
| `0x1AD` | `0x2020202020212323` | Tabela original. |
| `0x1AE` | `0x2020202020202020` | Tabela original. |
| `0x1AF` | `0x2020202020202020` | Apenas lido; nenhum campo adicional foi modificado. |
| `0x1A0` | `0x850089` | Turbo-disable bit38=0; EIST bit16=1. |
| `0x19A` | `0` | Modulação de clock desabilitada. |
| `0x610` | `0x0007851000158438` | PL1=135W, PL2=162W, ambos habilitados; lock bit63=0. |
| `0x620` | `0x0c1b` | Limites do uncore, não do multiplicador dos núcleos. |
| `0x1FC` | `0x29040059` | Leitura bruta apenas; não copiar layouts de outra geração para alterar bits de energia/PROCHOT. |
| `0x150` | `0x0000001f00000000` | Conteúdo bruto da mailbox. Sem uma transação própria, não é resposta atribuível a uma consulta de capacidades. |
| EPB da CPU2 via sysfs | `6` | Variável de política energética ainda não controlada no ensaio anterior. |

A documentação específica distingue a programação dos limites da existência de suporte a aumentá-los: overrides inferiores são garantidos; superiores dependem do processador e da plataforma. O `0x620` controla LLC/ring, não transforma cache mais rápido em core overclock.[3]

O ensaio anterior continua válido como observação: 30× resultou em2999–3000MHz; 38× resultou em3221–3358MHz, faixa semelhante ao original; pico54°C, sem incremento nos contadores de throttling. Não demonstra sozinho o comportamento de34×,35× ou36×.

## 2. O que o método dos Xeon E3 realmente faz

### E3 antigos: bins de OC não são uma receita universal

A discussão do E3-1230v2 diferencia o Xeon lido dos Core i5/i7 com overclock limitado de +4 bins. É evidência específica, não uma regra de que todo E3 v1/v2 tenha bins extras.[21]

Há código experimental de coreboot para Sandy/Ivy que lê os bits19..17 de0x194 como quantidade de OC bins e condiciona a programação aos recursos reportados pelo processador. O comentário cita o BIOS Writer’s Guide504790; a proposta permanece com statusNEW. Essa leitura de capacidade não justifica gravar os mesmos bits no Broadwell-EP para inventar bins extras.[20]

### E3 v5: o caso de overclock real por BCLK

Há um caso concreto com resultado medido na ASRock E3V5 Performance Gaming/OC: a análise relata BCLK120MHz, acréscimo de50mV e clock estável de4078MHz. O próprio texto identifica o método como aumento de BCLK apesar de multiplicadores bloqueados; relata também dificuldades de ajuste da memória.[12]

**Adaptação possível em princípio:** investigar a geração e distribuição do clock na placa atual. **Não é adaptação direta de MSR:** o método da placa C232 não fornece os parâmetros de um PLL desconhecido na X99-P4/HM55. Não copiar os ajustes de tensão do review.

Com ratio35×, 3800MHz exigiria BCLK108,5714MHz, isto é, aproximadamente8,57% acima de100MHz. Esse cálculo não demonstra que a placa suporte esse BCLK nem que memória/I/O permaneçam estáveis. Identificar o chip e seus domínios de clock é pré-requisito; temperatura baixa não protege um barramento instável de corromper dados.

## 3. Xeon E3 não é Xeon E5 v3

Também foi examinado o método v3x4, para não confundir o nome E3 com o sufixo v3. O README descreve o aproveitamento do maior turbo de fábrica de um núcleo como turbo para as demais contagens de núcleos. Seu exemplo de E5-2696 v3 a3,8GHz usa justamente o bin1C de fábrica; não demonstra multiplicador arbitrário acima desse teto.[15]

A transposição direta para Broadwell já foi examinada no experimento local pelo bit63 do semáforo específico `0x1AC`. Repetir uma escrita no endereço Haswell apenas porque aparece em um tutorial não cria evidência nova.[3]

### Auditoria nova dos executáveis RC9 publicados

Foram comparados os hashes dos três assets baixados da release oficial com os arquivos desassemblados localmente. Nenhum EFI foi executado. Os caminhos inspecionados nos três binários comparam o CPUID com406F1 e usam o bit63 de0x1AF ao programar o override, não o semáforo0x1AC documentado para06_4F.[16][17][18]

A variante `v3x4-0.10b-i306f2-rc9_no_ucode_lock_oc.efi`, apesar do nomei306f2, compara406F1 e contém `bts rax,0x14` seguido deWRMSR para0x194: **seta o bit20 de lock ao terminar**, não o desbloqueia.[16]

| Asset | SHA-256 dos bytes verificados |
|---|---|
| `v3x4-0.10b-i306f2-rc9_no_ucode_lock_oc.efi` | `7ca355824f4d945b63666d1b3c0e522b3362b926d5c21294f1d38fbf051f1869` |
| `v3x4-0.10b-i406f1-rc9.efi` | `c9d3c0c3edb7e9123ae22b09f62feb299b25a29d9770429946de39bec0c98875` |
| `v3x4-0.10b-i406f1-rc9_no_ucode_check.efi` | `e1126e9e5f4663b7e58d8a19a93d9d7f6b3620016e8ace4d4771f6973f16556a` |

Isso resolve parcialmente a divergência entre fonte, nome e binário; não demonstra que toda falha publicada ocorreu somente pelo endereço do semáforo. Também não é uma solução nova para o ensaio local, que já usou0x1AC com um controle inferior obedecido. Trechos de disassembly e hashes estão preservados junto deste relatório.

## 4. Pessoas que efetivamente tentaram no v4

- **E5-2696v4, relato positivo de BCLK:** o autor relata RealBench a102MHz, Cinebench a103MHz, máximo alcançado de103,50MHz e falha em104MHz. É um relato de BCLK, não multiplier unlock. O texto alterna referências a ASUS e MSI; não atribuir o resultado a uma placa específica sem resolver essa ambiguidade, nem extrapolar o limite para a HM55 local.[19]

- **v3x4 issue6:** o autor relata verificação pessoal de falha em Xeon v4 numa configuração dual. Esse é o escopo da observação, não um ensaio exaustivo de todas as plataformas.[13]
- **v3x4 issue21:** um usuário relata E5-2696v4 numa ASUS X99 Deluxe II, remoção de microcódigo e uso do RC9 sem obter o undervolt pretendido. O mantenedor esclarece que o exploit de multiplicador é limitado a Haswell/v3 e diz explicitamente que a impossibilidade se refere a esse método; undervolting v4 permanece uma questão separada.[14]
- **Pesquisa Plundervolt:** os pesquisadores testaram um Broadwell-EP E5-1630V4 e relatam que a MSR0x150 não pareceu afetar a tensão. Isso é evidência experimental de um SKU/caminho específico, não prova de que toda consulta à mailbox ou todo v4 seja idêntico.[4]

Nenhuma dessas fontes demonstra sucesso reproduzível acima de3,5GHz no2690v4. Tampouco justifica baixar microcódigo ou aplicar firmware modificado sem uma hipótese específica e recuperação validada.

## 5. A trilha nova: OC mailbox0x150

O Linux tem uma implementação concreta que usa `0x150`, comando `0x1C`, para consultar a prioridade/ratio máximo de um núcleo, com correspondência explícita para `INTEL_BROADWELL_X`. Verifica busy, código de conclusão e só então utiliza os bits7:0.[1]

Isso torna a consulta um candidato melhor fundamentado do que varrer MSRs desconhecidas. Mas há duas ressalvas importantes:

1. A operação é semanticamente uma consulta, **mas exige WRMSR para enviar o comando**. Uma leitura direta de0x150 não executa a consulta. Não se deve “restaurar” um conteúdo antigo como se a mailbox fosse um registrador de configuração: ela é uma interface de comandos.[1]
2. A existência do mesmo CPUID/família no driver não garante que esse SKU aceite a consulta ou suporte overclock. Status diferente de sucesso ou ratio inválido não deve ser decodificado como uma capacidade válida.[1]

Também existem implementações públicas de consultas como `GET_OC_CAPABILITIES (0x01)`, com campos de ratio máximo e suporte a overclock, e `GET_VOLTAGE_FREQUENCY (0x10)`. O coreboot distingue a consulta0x10 da escrita0x11. A aplicabilidade detalhada dessas consultas ao06_4F ainda precisa de validação; definições de software para gerações mais recentes não são prova de compatibilidade.[5][6]

O primeiro probe proposto deve ter allowlist de GETs individualmente validados, timeout, exclusão de concorrentes conhecidos, registro de status e **nenhum SET de tensão, corrente ou ratio**. Não efetuar varredura de comandos.

## 6. Ordem recomendada de novos testes

### A. Degraus34× →35× →36×, mantendo um worker

Manter o controlador já validado, o controle30×, os limites iguais para as contagens ativas1–14 e referências originais antes/depois. Validar a ampliação da allowlist e os caminhos de rollback antes da execução.

- Se35× elevar o clock mas36× não, aparece uma fronteira útil entre aumento de bins de carga e ultrapassagem do turbo máximo original.
- Se36× superar efetivamente3500MHz, há um resultado positivo novo, a repetir com computação auto-verificável.
- Se34×/35×/36× ficarem na faixa original, a hipótese de que apenas38× era um valor recusado fica mais fraca.

Isso não é uma previsão de sucesso. É a maneira barata de não tratar um único candidato alto como levantamento completo do comportamento. Mesmo que35× funcione neste desenho, isso não prova35× sustentado com14 workers; o ensaio continua limitado a um worker. Preservar os cortes e rollback já validados, incluindo98°C como limite solicitado.

### B. Consultar a mailbox, antes de tentar novos ajustes por ela

Começar pelo GET0x1C documentado no driver para essa família. Registrar exatamente o resultado e a causa de falha; não chamar qualquer erro de “fuse bloqueado”. Validar separadamente o GET de capacidades0x01 antes de adicioná-lo. Nenhum comando foi enviado nesta rodada.

### C. Controlar política energética sem confundi-la com unlock

EPB da CPU2 está em6. Comparar temporariamente a política de desempenho com a original pode retirar uma variável do ensaio. Estudos em Haswell-EP mostram que a seleção de turbo eficiente depende de EPB e características da carga; isso fundamenta uma hipótese de controle, não comprova a causa no2690v4.[9]

Não escrever em0x1FC com base em layouts Skylake/Purley. Uma mudança de política que só mantém melhor o turbo original não atende ao objetivo de ultrapassar3,5GHz.

O pedido de35× do driver tampouco é, isoladamente, prova de teto: a documentação intel_pstate diz que gerações posteriores a Sandy Bridge podem escolher turbo suportado acima do P-state solicitado. Portanto, não iniciar uma disputa de escritas repetidas em PERF_CTL contra o driver.[8]

### D. BCLK e firmware ficam para uma fase com pré-requisitos

Para BCLK: identificar fisicamente o gerador de clock e sua documentação, quais domínios são compartilhados e os riscos à memória/I/O; preservar dados antes de qualquer ensaio. Para firmware/microcódigo: trabalhar primeiro sobre imagem correspondente à placa, offline, com hipótese testável, backup íntegro e recuperação. Nada de crossflash por nome X99.

## 7. Hipótese de AVX revisada

A desassemblagem local do `stress` mostra um loop `rand()` → conversão SSE2 → `sqrt()`. A resolução da `libm` leva a `__sqrt_finite`, cuja instrução de cálculo é `sqrtsd`, sem prefixo VEX. Isso enfraquece a hipótese de o loop principal ser uma carga AVX. Não é uma auditoria de todas as instruções executadas por outros processos no pacote.

## Limite atual

Há candidatos concretos para novos ensaios, mas não há nesta pesquisa um desbloqueio confirmado acima do turbo original. A prioridade é obter uma fronteira de ratios e capacidades consultadas corretamente, não trocar a falta de evidência por uma coleção de bits modificados.

## Sources

[1] https://raw.githubusercontent.com/torvalds/linux/master/drivers/platform/x86/intel/turbo_max_3.c
[3] https://kib.kiev.ua/x86docs/Intel/SDMs/335592-071.pdf
[4] https://plundervolt.com/doc/plundervolt.pdf
[5] https://raw.githubusercontent.com/coreboot/coreboot/main/src/drivers/intel/oc_mailbox/oc_mailbox.c
[6] https://github.com/a1ive/nwinfo/issues/123
[8] https://docs.kernel.org/admin-guide/pm/intel_pstate.html
[9] https://tu-dresden.de/zih/forschung/ressourcen/dateien/projekte/firestarter/2015_hackenberg_hppac.pdf?lang=en
[12] https://www.tomshardware.com/reviews/asrock-fatal1ty-xeon-e3v5-performance-gaming-oc-atx-motherboard,4914-2.html
[13] https://github.com/freecableguy/v3x4/issues/6
[14] https://github.com/freecableguy/v3x4/issues/21
[15] https://github.com/freecableguy/v3x4
[16] https://github.com/freecableguy/v3x4/releases/download/v3x4-0.10b-i406f1-rc9/v3x4-0.10b-i306f2-rc9_no_ucode_lock_oc.efi
[17] https://github.com/freecableguy/v3x4/releases/download/v3x4-0.10b-i406f1-rc9/v3x4-0.10b-i406f1-rc9.efi
[18] https://github.com/freecableguy/v3x4/releases/download/v3x4-0.10b-i406f1-rc9/v3x4-0.10b-i406f1-rc9_no_ucode_check.efi
[19] https://www.overclock.net/threads/support-question-on-a-xeon-e5-2696-v4.1595804
[20] https://review.coreboot.org/changes/42547/revisions/5/files/src%2Fcpu%2Fintel%2Fmodel_206ax%2Fmodel_206ax_init.c/content
[21] https://www.overclock.net/threads/xeon-e3-1230v2-3-7ghz.1400267
