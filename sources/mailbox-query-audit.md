# Auditoria de consultas OC mailbox — E5-2690 v4 / MSR 0x150

## Parecer e escopo

**GET 0x1C, exatamente como no Linux, é a única consulta desta auditoria com evidência upstream explícita de seleção do modelo Intel 06_4F.** Sua semântica é leitura de desempenho por núcleo, não alteração de ratio/voltagem. Porém a submissão é uma **WRMSR**: não é uma operação exclusivamente RDMSR, nem posso garantir inocuidade absoluta ou resposta útil neste SKU/microcode sem ensaio autorizado.[1][2]

**Nenhuma consulta foi executada no hardware.** Não houve acesso a `/dev/cpu/*/msr`, alterações de módulos, kernel, proteção, tensão, potência ou Git. O único arquivo deliberadamente escrito é este relatório. CPUID `406F1`, microcode `0xb000040`, controle positivo 30x e resultados anteriores são contexto fornecido, não medições refeitas.

| Operação | Evidência de semântica e compatibilidade | Decisão |
|---|---|---|
| GET 0x1C, parâmetros/data todos zero | Driver Intel upstream seleciona 06_4F e lê ratio para prioridade | Elegível para futura autorização individual, sob as condições abaixo; **não executar no escopo atual** |
| GET capabilities 0x01 | Nomes/layout encontrados em software de terceiros; não encontrada validação primária para 406F1 | **Bloqueado**, inclusive domínio IA=0 |
| GET per-core ratio limit 0x02 | Layout de terceiros; falta contrato para 406F1 e mapeamento do índice de núcleo | **Bloqueado**, inclusive índice=0 |
| Outros GET, SET, varredura de opcodes/domínios/índices | Não validados individualmente | **Não executar** |

Ausência de evidência encontrada para 0x01/0x02 não demonstra que sejam inexistentes; apenas impede classificá-los como consultas seguras deste processador. O binário v3x4 que compara 406F1 mas usa o semáforo Haswell 0x1AF não é evidência de suporte ao mailbox; não foi usado como tal.

## 1. Evidência Linux, fixada em código

Referência principal: Linux **v6.12**, commit `adc218676eef25575469234709c2d87185ca223a`, resolvido pela API GitHub a partir da tag anotada v6.12. `drivers/platform/x86/intel/turbo_max_3.c`, SHA-256 do conteúdo obtido: `c1bf4fc585690cf75c3dff227a3f5358df3b401a115a6fe3b02efcdb9687ca57`.[1]

A cópia local foi localizada em `archive/initial-workspace/research-turbo_max_3.c.txt`, **não** em `sources/Linux/...`. Ela contém a mesma construção/decodificação essencial, mas usa `wrmsrq_safe`/`rdmsrq_safe` e inclui `asm/msr.h`; o pin v6.12 usa `wrmsrl_safe`/`rdmsrl_safe`. Não atribuir automaticamente à cópia local o hash ou a versão do pin.

- Linhas 21–33: MSR 0x150; deslocamento comando/resposta 32; busy bit63; comando 0x1C; limite de duas leituras.[1]
- Linhas 35–74: uma submissão, polling e retorno do byte inferior; comentário literal `Issue favored core read command`.[1]
- Linhas 90–110: resultado vira `sched_set_itmt_core_prio(priority, cpu)`; ITMT é habilitado quando prioridades diferentes aparecem.[1]
- Linhas 116–133: `X86_MATCH_VFM(INTEL_BROADWELL_X, NULL)` e `INTEL_SKYLAKE_X`; `INTEL_BROADWELL_X` é família6/modelo0x4F. A macro usa wildcards de stepping e feature.[1][2][3]

A decodificação aritmética de `0x406F1` resulta em família6/modelo0x4F/stepping1. Portanto o alvo corresponde ao **filtro de modelo** do driver. Esse filtro não distingue Xeon E5 de Core i7 Broadwell-E, não consulta nome comercial, não exige um bit de OC e não verifica revisão de microcode. É evidência primária de que o Linux considera apropriado tentar esta consulta na família/modelo, **não certificação individual do E5-2690 v4 com 0xb000040**.[1][3]

## 2. Construção exata de GET 0x1C

Apenas descrição de protocolo; não é comando para executar:

```text
MSR = 0x150
request = (uint64(1) << 63) | (uint64(0x1C) << 32)
        = 0x8000001C00000000
EDX/interface = 0x8000001C
EAX/data      = 0x00000000
```

O cast para 64 bits deve ocorrer **antes** do deslocamento. Valor calculado offline, sem instruções MSR. O Linux constrói o valor do zero, não por read-modify-write do conteúdo anterior.[1]

| Bits absolutos do MSR | Requisição 0x1C comprovada pelo Linux | Resposta/limite de conhecimento |
|---|---|---|
| 63 | Run/Busy=1 | 1=em processamento; 0=avaliar conclusão |
| 62:56 | Zero | Não interpretados pelo driver |
| 55:48 | Zero | Não interpretados; não usar para selecionar outro core em 0x1C |
| 47:40 | Zero | Não interpretados; não enumerar domínios |
| 39:32 | Comando=0x1C | Completion/status de 8 bits; 0=sucesso, qualquer não zero=erro |
| 31:8 | Data=0 | Não interpretados; guardar apenas como bruto |
| 7:0 | Data=0 | Ratio/performance de 8 bits retornado ao scheduler |

O layout genérico publicado por terceiros dá nomes adicionais: 47:40=Param1, geralmente Domain ID; 55:48=Param2, usado como CoreIndex em ratio limits; 62:56=reservado. Isto explica o envelope, mas **não prova que esses seletores existam em 0x1C para Broadwell-EP**. O campo Param1 tem 8 bits no envelope; a anotação popular “domínio 42:40” descreve somente a parte baixa, não autoriza os bits47:43.[7]

### Seleção de núcleo: localidade de execução, não payload

`get_oc_core_priority(cpu)` **não coloca `cpu` em nenhum campo do mailbox**. O argumento serve para log/associação de prioridade; a instrução MSR é local. A chamada acontece no callback `CPUHP_AP_ONLINE_DYN`, executado pelo thread de hotplug fixado no CPU correspondente. Assim, request constante não significa “consultar sempre core0”.[1][5]

Em eventual implementação via `/dev/cpu/N/msr`, o alvo das operações é N; o driver MSR encaminha a escrita para esse CPU. Não trocar N entre submissão e polling, nem confundir número lógico Linux com CoreIndex/APIC ID. Para 0x1C, **não há índice numérico para inserir na mensagem validada**.[1][11]

A atribuição por CPU não estabelece exclusividade física do mailbox: as fontes examinadas não demonstram se todo o estado de transporte é compartilhado pelo pacote, núcleo ou thread. Não presumir mailboxes independentes para executar em paralelo.

## 3. Resposta, erros e tempo de espera

Decodificação exata do Linux, nesta ordem:[1]

```text
busy       = (response >> 63) & 1
completion = (response >> 32) & 0xFF
payload    = response & 0xFFFFFFFF
ratio      = payload & 0xFF

se leitura falhou: erro de transporte, não decodificar
se busy == 1: ainda pendente; não decodificar ratio
se completion != 0: erro de comando; não decodificar ratio
senão: retornar ratio (inclusive zero, que o Linux não rejeita)
```

**Não exigir que todo o DWORD alto seja zero**; o Linux testa somente completion depois de busy. Tampouco esperar que o byte de comando continue 0x1C após conclusão: ele é agora status. Campos superiores remanescentes não são um identificador de transação comprovado; resposta só pode ser atribuída ao pedido com transporte sem concorrência.[1]

O driver faz **uma WRMSR e até duas RDMSR**, sem retransmissão. Erro da escrita retorna imediatamente; erro de leitura interrompe; busy em ambas resulta em `-EBUSY`; completion não zero resulta em `-ENXIO`. O callback ignora falha de consulta para fins de CPU online (`return 0`), não demonstra sucesso do mailbox.[1]

**Não existe timeout numérico em microssegundos no driver.** O comentário estima latência típica de mailbox ~3 µs e mais ~3 µs para processar a leitura após a escrita num Broadwell 3,4 GHz. Não há `udelay`, sleep ou deadline; duas leituras são um limite de tentativas, não uma garantia de 6 µs/10 µs/1 ms. Não foi encontrada especificação Intel de latência máxima para 406F1.[1]

Política conservadora proposta para um futuro ensaio, distinta do upstream: primeiro fazer uma leitura de disponibilidade; se busy=1 ou erro, **abortar antes da submissão**. Se idle e as demais precondições forem satisfeitas, emitir uma única mensagem exata e permitir no máximo as duas leituras do Linux. Busy persistente termina como inconclusivo; não limpar busy, não reenviar, não fazer “reset” do mailbox. Um watchdog monotônico externo pode limitar a observação do processo, mas nenhum valor desse watchdog está validado aqui como prazo do hardware; ele não cancela um comando já aceito nem garante interromper I/O bloqueado.

O preflight idle é uma proteção adicional: **o Linux não faz leitura inicial nem adquire um mutex de mailbox nessa função**. Uma leitura idle seguida de escrita também não é aquisição atômica de posse. Serialização apenas entre nossos processos não bloqueia firmware/SMM ou outro consumidor do kernel.[1]

### Significado dos status

Para 0x1C/06_4F, a interpretação autoritativa encontrada é somente `0=sucesso`, `não zero=erro`. Não converter automaticamente um status5 em prova de “CPU inteira sem OC”.[1]

O header Intel público de **Coffee Lake**, não Broadwell-EP, enumera 0=SUCCESS, 1=OC_LOCKED (“Service is read-only”), 2=INVALID_DOMAIN, 3=MAX_RATIO_EXCEEDED, 4=MAX_VOLTAGE_EXCEEDED, 5=OC_NOT_SUPPORTED. Esses nomes são contexto de outra plataforma, não um dicionário validado de erros 0x1C/406F1. O header não fornece layout/opcodes 0x01/0x02 nem prazo numérico. Sua implementação pública `BaseCpuMailboxLibNull` retorna `EFI_UNSUPPORTED` em MailboxRead/Write e `EFI_SUCCESS` sem polling em PollMailboxReady: um stub não comprova funcionamento.[8][9]

## 4. “max_ratio” versus prioridade e utilidade acima de 35x

Não é correto dizer que a resposta é um ranking ordinal arbitrário: o próprio Kconfig afirma `This driver reads maximum performance ratio of each CPU`; o debug diz `max_ratio`, e o scheduler documenta prioridade proporcional à frequência máxima de boost.[1][4][6]

Mas **o consumo efetivo é de prioridade de escalonamento**, não capabilities de overclock. GET0x1C não retorna o bit `RatioOcSupported`, não identifica o maior override legal e não descreve a tabela por quantidade de núcleos ativos. Não é equivalente a GET0x01 ou GET0x02.[1][7]

Um resultado válido poderia revelar heterogeneidade entre núcleos e orientar afinidade numa investigação autorizada. Valor zero, igual em todos os núcleos ou falha não fornece rota de desbloqueio. Valor superior a35 seria dado a investigar, não comprovação de frequência sustentada acima de35x nem autorização para SET. As fontes examinadas não distinguem para este SKU se o valor reflete limite configurado, limite de fábrica ou efeito de override anterior; não chamar o byte de “fuse máximo absoluto”.

Portanto **utilidade potencial limitada**: metadado de desempenho por núcleo. Não resolve por si só a diferença entre pedidos34/35/36/38 e as frequências efetivas informadas no contexto; não comprova bloqueio físico absoluto nem multiplica a lista de bins seguros.

## 5. GET0x01 e GET0x02: construção conhecida, autorização ausente

O pin de terceiro `a1ive/nwinfo`, commit `db4b378c1dcb73c8642a49bf1f7602af1ce185e4`, `ioctl/ocmb.h`, define ambos os comandos, envelope e estruturas de dados. Isso permite registrar a hipótese **sem executá-la**.[7]

```text
Envelope genérico (não validado para 406F1):
request = (uint64(1)<<63) | (uint64(Param2)<<48)
        | (uint64(Param1)<<40) | (uint64(opcode)<<32) | uint32(data)

GET0x01, IA domain0, Param2=0, data=0:
    0x8000000100000000              NÃO EXECUTAR
    resposta em sucesso: bits7:0 MaxOcRatioLimit;
    bit8 RatioOcSupported; bit9 VoltageOverridesSupported;
    bit10 VoltageOffsetSupported; bits31:11 reservados.

GET0x02, IA domain0, CoreIndex=k, data=0:
    0x8000000200000000 | (uint64(k)<<48)     NÃO EXECUTAR
    k=0: 0x8000000200000000; k=1: 0x8001000200000000
    resposta em sucesso: bits7:0 CoreRatio; bits31:8 reservados.
```

Esses valores foram calculados offline. A convenção Param1=IA domain0/Param2=CoreIndex também aparece no comentário técnico da issue123 do nwinfo. **Não foi localizado um contrato Intel/upstream que ligue esses pedidos e decodes a CPUID406F1, ao E5-2690v4 e à revisão0xb000040.** Também não foi validado o mapeamento CoreIndex para os IDs Linux, a numeração física/sparse do die, a largura útil do índice nesse modelo, nem um timeout desse firmware. Nem o exemplo k=0 deve ser tentado “por ser zero”.[7]

Outras pistas não suprem a lacuna:

- `pyhwinfo/msrbox.py`, pin `7d0ead1781ccf41d415dbe7cfd0ffb2d0588dfe3`, atribui o layout a fontes BIOS vazadas. Contém uma função antiga marcada `# ChatGPT ;-)` com empacotamento diferente; na função nova, comentários Core ID/Domain ID contradizem a chamada capabilities com domínio em Param1. Também compara todo o DWORD alto a zero, diferentemente do Linux. Não usar esse script como validador seguro do alvo nem executá-lo para “ler tudo”.[10]
- Headers Intel de Kaby/Coffee Lake disponíveis publicamente mostram que até MailboxRead **escreve o pedido** e documentam status genéricos; não documentam suporte desses opcodes em Broadwell-EP.[8]
- O match 06_4F do Linux autoriza inferência apenas sobre **o pedido0x1C exato**, não sobre todos os serviços de MSR0x150.[1]

Evidência necessária para desbloquear pesquisa experimental de0x01/0x02: documento Intel específico de06_4F ou implementação primária verificável com seleção desse modelo, semântica de leitura, layout e parâmetros definidos; depois verificar também tratamento de busy/status, indexação e condições de firmware. Um relato de resposta plausível ou nome GET num header de outra geração não basta.

## 6. Precondições para qualquer futura consulta0x1C

1. Autorização explícita para **uma escrita de comando de leitura em0x150**, distinta da autorização atual de auditoria sem MSR writes. Não oferecer comando shell pronto neste relatório.
2. Reconfirmar CPU alvo físico online, fabricante/família/modelo/stepping e microcode; o contexto não substitui essa verificação no momento do ensaio. Não assumir passthrough fiel em VM.
3. Garantir CPU de submissão e polling idênticos e ausência de hotplug concorrente. Não alterar CPUs online para provocar o driver.
4. Inspecionar consumidores concorrentes e preferir metadados/logs já existentes. Se não houver controle razoável da concorrência, parar; não descarregar módulos/serviços para contornar esse bloqueio.
5. Acesso MSR já disponível e permitido; não instalar/carregar módulo, alterar `allow_writes`, lockdown, OC lock, BIOS ou microcode para obter resposta.
6. Se mailbox ocupado, erro de acesso ou status não zero, parar sem fallback de opcode/domínio. `_safe` trata falha de acesso da instrução; não certifica que o comando é semanticamente seguro.
7. Preservar resposta bruta e erro de transporte separadamente. Conteúdo0x150 lido sem pedido conhecido pode ser residual; não o tratar como capabilities atuais.
8. **Não restaurar0x150 escrevendo o valor anterior**: é estado de comando/resposta, não configuração reversível. Não escrever zeros para “limpar”.
9. Considerar efeitos do caminho de acesso: no pin Linux analisado, escrita userspace via driver `msr` adiciona `TAINT_CPU_OUT_OF_SPEC` antes da instrução; isso é distinto da WRMSR interna do driver turbo. Verificar o kernel real antes de ensaio e comunicar possível taint/warning, sem modificá-lo.[11]

Kconfig do driver é `bool`, depende de `X86_64 && SCHED_MC_PRIO`; ele se destina ao caso sem HWP. Essa destinação está no texto de ajuda, **não é um teste HWP explícito na função de inicialização do pin**. Não inventar precondição `CE bit28=1` ou `OC_LOCK=0`: o caminho0x1C examinado não verifica nenhum dos dois. Eventual erro de lock é para registrar, nunca motivo para destravar.[1][4]

## 7. Verificação e limitações desta auditoria

- Código pinado, hashes/construções numéricas e trechos de evidência foram verificados por ferramentas. Teste **puramente sintético**, sem acesso ao hardware, passou em cinco casos: busy, erro de completion, sucesso com ratio35, sucesso com zero e sucesso com parâmetro alto residual. Isso valida a reprodução das máscaras, não o suporte do processador.
- Pesquisa incluiu Linux, headers Intel públicos em edk2-platforms, árvores edk2/slimbootloader e fontes de terceiros. Não há alegação de busca exaustiva em documentação NDA ou firmware proprietário.
- `web_extract` estava indisponível neste backend; os fontes foram obtidos por HTTPS/API diretamente em memória. A página Intel ARK do SKU retornou403; não foi usada para afirmar presença/ausência de Turbo Boost Max3.0 neste SKU. A conclusão sobre0x1C repousa no código Linux, não nesse acesso bloqueado.
- Nenhuma medição confirma aqui que GET0x1C retorna valor útil no E5-2690v4/0xb000040. **Nenhum resultado demonstra desbloqueio acima de35x.**

## Sources — URLs pinadas e evidência literal

As entradas abaixo foram geradas de um mapa em memória para cumprir a restrição de não criar outro arquivo. As citações literais foram conferidas no conteúdo obtido.

[1] https://raw.githubusercontent.com/torvalds/linux/adc218676eef25575469234709c2d87185ca223a/drivers/platform/x86/intel/turbo_max_3.c

> `Issue favored core read command`

[2] https://raw.githubusercontent.com/torvalds/linux/adc218676eef25575469234709c2d87185ca223a/arch/x86/include/asm/intel-family.h

> `INTEL_BROADWELL_X`

[3] https://raw.githubusercontent.com/torvalds/linux/adc218676eef25575469234709c2d87185ca223a/arch/x86/include/asm/cpu_device_id.h

> `X86_STEPPING_ANY, X86_FEATURE_ANY, data`

[4] https://raw.githubusercontent.com/torvalds/linux/adc218676eef25575469234709c2d87185ca223a/drivers/platform/x86/intel/Kconfig

> `This driver reads maximum performance ratio of each CPU`

[5] https://raw.githubusercontent.com/torvalds/linux/adc218676eef25575469234709c2d87185ca223a/Documentation/core-api/cpu_hotplug.rst

> `which is pinned on the hotplugged CPU.`

[6] https://raw.githubusercontent.com/torvalds/linux/adc218676eef25575469234709c2d87185ca223a/arch/x86/kernel/itmt.c

> `priority proportional`

[7] https://raw.githubusercontent.com/a1ive/nwinfo/db4b378c1dcb73c8642a49bf1f7602af1ce185e4/ioctl/ocmb.h

> `MAILBOX_OC_CMD_GET_OC_CAPABILITIES`

[8] https://raw.githubusercontent.com/tianocore/edk2-platforms/4ba14d4a731275a744a5b9816a1d809503cf424c/Silicon/Intel/CoffeelakeSiliconPkg/Cpu/Include/Library/CpuMailboxLib.h

> `Service is read-only.`

[9] https://raw.githubusercontent.com/tianocore/edk2-platforms/4ba14d4a731275a744a5b9816a1d809503cf424c/Silicon/Intel/CoffeelakeSiliconPkg/Cpu/Library/BaseCpuMailboxLibNull/BaseCpuMailboxLibNull.c

> `return EFI_UNSUPPORTED;`

[10] https://raw.githubusercontent.com/remittor/pyhwinfo/7d0ead1781ccf41d415dbe7cfd0ffb2d0588dfe3/msrbox.py

> `def make_oc_mailbox_cmd_OLD`

[11] https://raw.githubusercontent.com/torvalds/linux/adc218676eef25575469234709c2d87185ca223a/arch/x86/kernel/msr.c

> `add_taint(TAINT_CPU_OUT_OF_SPEC, LOCKDEP_STILL_OK);`
