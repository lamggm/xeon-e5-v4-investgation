# Plano de execução — Xeon E5-2690 v4: correções, desempenho single-core e preparação de BCLK

**Data:** 13/09/2026
**Repositório:** `lamggm/xeon-e5-v4-investgation`
**Revisão de referência conferida:** `d2db64209437d49739ddc7144cc6bd2d03c14c4f` (`main`)
**Ambiente:** Arch Linux; Xeon E5-2690 v4, Broadwell-EP, CPUID 406F1.
**GPU:** tratar a menção “rtc 5060” como RTX 5060, provisoriamente; confirmar o modelo pelo inventário, sem pressupor fabricante ou variante Ti.
**Estado deste documento:** plano de implementação e validação. Não representa código implementado, suíte executada nesta revisão ou autorização para alterar hardware.

## 1. Objetivo, escopo e resultado esperado

Determinar quanto desempenho útil single-thread e nos jogos efetivamente usados pode ser recuperado nessa máquina, corrigindo primeiro a segurança e a metrologia do experimento. Preparar uma rota específica e verificável de BCLK, e somente executá-la após cumprir os critérios técnicos e obter autorização para a janela e os valores exatos.

O indicador de sucesso não é o maior número de MHz exibido. É trabalho correto executado mais rapidamente, com melhoria repetível de FPS e frametimes, sem novos erros de CPU, memória, GPU, PCIe ou armazenamento e com retorno ao estado original conferido.

Não fazem parte desta campanha: aumentar tensão manualmente; alterar LLC, PL1/PL2 ou limites de corrente; desligar proteções térmicas; remover mitigações de segurança; repetir tentativas de multiplicador arbitrariamente; instalar EFI RC9; varrer opcodes mailbox; usar strap de 125/133 MHz sem outro projeto aprovado; ou fazer crossflash por semelhança do nome comercial.

### 1.1 Estado experimental já conhecido

Os ensaios publicados com dois núcleos físicos produziram 30× → 3.000 MHz, 35× → 3.500 MHz e 36× → 3.500 MHz nos microcódigos 0x0B000040 e 0x0B000038. Não houve 36× efetivo por essa rota. Isso não identifica um fusível específico nem demonstra impossibilidade universal. [R1–R3]

O ensaio 0x40 manteve quatro CPUs lógicos (0/14 e 2/16); o 0x38 manteve dois (0 e 2). A comparação não foi de variável única. [R2–R3]

Há quatro pendências principais:

1. O contexto externo de hotplug pode reativar os demais CPUs mesmo quando a restauração dos registradores não foi confirmada. Esse é um caminho possível de falha, não um incidente comprovado nos ensaios publicados. [R4]
2. A vazão integral do worker foi cerca de 15,8% menor no candidato 36× que no candidato 35×, apesar dos resumos de frequência semelhantes. A janela integral de cálculo e a janela assentada de frequência não são idênticas; não atribuir causa antes de instrumentar. [R5]
3. A placa informada comercialmente é ZSUS X99-8D4, mas o projeto registra DMI X99-P4 V8.2 e identificação PCI associada a HM55. A equivalência física não está fechada. [R1, R6]
4. PLL e distribuição de clocks locais não foram identificados. Os módulos ICC auditados usam ME/HECI e têm efeitos de inicialização; não são um driver de PLL local comprovado nem uma descoberta inteiramente passiva. [R6–R7]

O backup existente é da região BIOS de 8 MiB, não da SPI integral local com descritor e ME. [R8]

## 2. Organização da implementação

Trabalhar em branches locais/revisões pequenas a partir do SHA de referência. Os nomes abaixo são propostos; não significam branches ou PRs já criadas. Preservar `archive/initial-workspace/` e os resultados históricos.

| Entrega | Branch/PR sugerida | Resultado exigido |
|---|---|---|
| E1 | `fix/recovery-state-machine` | Recuperação fail-closed, identidade e testes sem contaminação |
| E2 | `feat/benchmark-metrology` | Workload verificável, tempo por thread, janelas alinhadas e custo do coletor medido |
| E3 | `feat/gaming-baseline` | Inventário, perfis fixados e medições de jogos sem OC |
| E4 | `research/pll-and-recovery` | Placa/PLL identificados, mapa de clocks e recuperação documentada |
| E5 | `feat/bclk-dry-run` | Backend específico, simulado, limitado aos valores aprovados; escrita real desarmada |
| E6 | `experiment/bclk-step-results` | Somente após aprovação: resultados de passos individuais e relatório comparativo |

Cada entrega deve especificar arquivos alterados, testes executados, resultados, limitações, commit e hashes. Não modificar hash histórico para fazê-lo coincidir com um arquivo novo. A publicação pública já anonimiza alguns artefatos: registrar manifestos próprios dos novos arquivos públicos e preservar a proveniência dos originais. [R9]

### 2.1 Estrutura sugerida

```text
docs/
  plans/xeon-bclk-gaming.md
  recovery-runbook.md
  clock-tree.md
  benchmark-protocol.md
profiles/
  host-profile.example.json
  benchmark-profile.example.json
  bclk-plan.example.json
scripts/
  safety_state.py
  collect_inventory.py
  benchmark_runner.py
  analyze_performance.py
  validate_timebase.py
  bclk_backend.py
  bclk_probe.py
  checks_recovery_state.py
  checks_benchmark_metrology.py
  checks_bclk_backend.py
runs/
  <run-id>/
    manifest.json
    preflight.json
    transaction.jsonl
    telemetry.jsonl
    worker.jsonl
    perf.csv
    frames.csv
    kernel-before.log
    kernel-after.log
    restoration.json
    summary.json
    REPORT.md
private/
  firmware/
  board-photos/
  host-profile.json
```

Usar caminhos relativos à raiz do projeto e arquivos de configuração explícitos. Arquivos de perfil privado não devem ser publicados. IDs persistentes, números de série e dumps integrais podem identificar a máquina.

## 3. E1 — corrigir o controlador antes de novos ensaios

### 3.1 Máquina de estados e dependência da recuperação

Substituir a recuperação implícita por estados verificáveis:

```text
BASELINED → PREPARED → APPLIED_UNVERIFIED → APPLIED_VERIFIED
          → MEASURING → RESTORING → RESTORED_VERIFIED

Qualquer falha relevante → FAILED_UNCERTAIN
```

Não inferir que `finally` executado significa hardware restaurado. O estado precisa registrar separadamente: cargas próprias encerradas; MSRs restaurados; BCLK restaurado quando aplicável; leitura independente concluída; topologia restaurada; políticas/afinidades restauradas.

Reativar CPUs retirados pelo experimento somente após confirmar o estado de clock/ratio anterior, ou após demonstrar que nenhuma mutação de clock/ratio ocorreu e que o estado original permaneceu íntegro. Uma falha puramente de log após restauração já comprovada deve ser distinguida de uma falha que deixou o hardware desconhecido.

Se a restauração não for confirmada: parar apenas as cargas pertencentes ao ensaio; não reativar automaticamente CPUs que ampliem a carga possível; não iniciar outro candidato; não presumir que um reboot resolve estado persistente; emitir estado de falha e aplicar o procedimento de recuperação previamente aprovado. Nenhum desligamento/reboot automático deve ser acrescentado implicitamente.

A restauração deve ser idempotente e limitada a campos cuja semântica de escrita/retorno foi auditada. Não reaplicar um dump bruto de registradores com bits reservados, W1C, comandos ou efeitos de disparo. Mailbox não é memória de configuração para replay.

### 3.2 Auditoria de identidade e sensores

Separar capacidade física do SKU, CPUs presentes, CPUs online e irmãos SMT. Não usar `cpu cores`/`siblings` de `/proc/cpuinfo` como capacidade imutável durante hotplug. Validar a máscara efetivamente autorizada em cada fase.

Conservar leituras brutas de registradores, mas aplicar semântica apenas aos campos documentados para 06_4F. Uma mudança em bit reservado requer registrar/revisar identidade; não interpretar como unlock nem escrever nele. Consolidar o decoder térmico correto, sem transportar o bit de validade do MSR de núcleo para o registrador de package. [R1, R7]

Separar código genérico de mecânica e perfil exato do host. Não enfraquecer uma allowlist de hardware para fazer um teste passar.

### 3.3 Journal e custo de observação

Manter o journal transacional durável antes de mutações e nos estados críticos. Separar a telemetria de desempenho, que pode usar buffer limitado e gravação em lotes, do registro de autorização/intenção/aplicação/restauração. Perda eventual das últimas amostras precisa ficar explícita; não chamar telemetria em RAM de evidência durável.

O supervisor de segurança continua verificando temperatura, estado e timeout; ele não pode depender de o benchmark responder. Preservar inicialmente as garantias de amostragem do controlador atual para ensaios curtos, medir a latência real e reprovar lacunas. Não remover guardas para reduzir overhead. As provas longas terão um perfil e deadline próprios, não apenas o timeout de 60 s desabilitado.

O monitoramento não deve escrever em disco de produção durante um primeiro experimento de BCLK com risco de I/O. Planejar mídia descartável/isolada e uma cópia de evidências fora do host; registrar a possibilidade de perda parcial de dados em travamento.

### 3.4 Testes obrigatórios

Testar normalidade e falha antes/depois de cada transição: escrita parcial; erro de readback; falha em desativar override; restauração incompleta; leitura independente indisponível; SIGINT/SIGTERM/SIGALRM durante mutação e recuperação; falha do worker; falha do coletor; disco cheio; erro/atraso de journal; sensor inválido; identidade/topologia alterada; concorrência; rejeição de caminhos externos e execução não autorizada.

Adicionar especificamente a combinação **falha real da restauração de ratio + saída do contexto externo de hotplug**. A asserção deve verificar que o contexto não reativa CPUs sem o estado seguro exigido.

Para SIGKILL, hard hang, perda de energia e I/O bloqueado no kernel, documentar o limite de recuperação por software. Um processo supervisor no mesmo host não elimina essas classes de falha.

Corrigir o teste que altera estado global de outro módulo: usar objetos fake/injeção de dependências ou patches com escopo e restauração. Rodar suítes isoladas, descoberta conjunta e ordem invertida/embaralhada. O resultado não pode depender da ordem. [R8]

**Gate G1:** todas as suítes passam sem sudo e sem hardware; injeções de falha demonstram a ordem de recuperação; `--dry-run` não abre MSR, PCI config, `/dev/mem`, I²C, MEI nem altera sysfs; nenhum teste de CI executa workload de hardware ou boot.

## 4. E2 — validar a medição de desempenho

### 4.1 Revisar o worker verificável

Manter a carga escalar conhecida e o teste com erro injetado, acrescentando:

- trabalho de tamanho fixo, além do modo por duração;
- contagem de blocos por janela, com resultado computacional conferido;
- tempo de parede monotônico e `CLOCK_THREAD_CPUTIME_ID`;
- CPU/afinidade inicial e final e identificação do binário/compilador/flags;
- leituras por lote, evitando syscall por iteração pequena;
- referência de resultado calculada/validada por implementação independente para os novos testes.

Calcular tanto `blocos / segundo de parede` quanto `blocos / segundo de CPU da thread`. Não comparar vazão da fase integral com frequência que excluiu warmup e transições. Produzir dois resumos claramente rotulados: fase integral e janela assentada compartilhada.

Usar `perf stat` por tarefa/thread para ciclos, instruções, task-clock, trocas de contexto e migrações. Consultar eventos disponíveis e registrar time-enabled/time-running; não interpretar contador não suportado como zero. Evitar excesso de eventos multiplexados. [S1]

### 4.2 Medir a interferência do coletor

Comparar em stock: worker com instrumentação mínima; worker + contadores por tarefa; worker + `turbostat`; worker + supervisor completo. Medir tempo de CPU dos coletores, latência do journal e atividade nos outros núcleos.

**Atenção:** `turbostat --cpu` filtra a apresentação, mas a documentação informa que a coleta continua cobrindo todos os CPUs. Não usar essa opção como prova de coleta fisicamente limitada. Para uma janela realmente restrita, validar um coletor específico ou usar o perfil de topologia reduzida, com autorização separada. [S2]

Meta proposta: overhead do modo de medição de desempenho até 1% na carga de referência, e repetibilidade stock com coeficiente de variação até 1%. Essas são metas da campanha, não especificações do processador. Quando o ganho esperado for menor, a resolução experimental terá de melhorar. Se as metas não forem atingidas, publicar a incerteza e não certificar um ganho marginal.

### 4.3 Diagnóstico da queda anteriormente observada

Primeiro repetir stock → controle 30× → stock, no mesmo perfil e boot, para conferir medição e restauração. Reproduzir 35× versus 36× apenas em uma janela explicitamente aprovada e somente para diagnosticar a anomalia; não transformar isso em outra varredura de multiplicadores.

Classificar: menor tempo de CPU recebido; menor trabalho por segundo de CPU; diferença de instruções/ciclos; contaminação nas transições; resultado não reproduzível. Não chamar de clock stretching sem evidência específica.

Não é obrigatório retornar a 0x38 para seguir ao BCLK. Usar o boot normal, com a atualização de microcódigo normalmente instalada e efetivamente conferida. Se uma comparação de microcódigos for reaberta, usar exatamente a mesma máscara online/SMT, perfil, kernel e binário.

### 4.4 Validar a base de tempo antes de BCLK

Salvar clocksource ativo/disponível, frequência/calibração de TSC exposta, mensagens de watchdog do clocksource e contadores brutos APERF/MPERF/TSC quando suportados. Não transformar um `100 MHz` nominal ou texto da BIOS em medição física.

A documentação do `turbostat` descreve dependência do TSC e limitações quando suas premissas de frequência não se mantêm. Uma mudança de BCLK precisa ser acompanhada da verificação dessas premissas. [S2]

`CLOCK_MONOTONIC_RAW` não será considerado uma referência independente apenas por ter “RAW” no nome: identificar a fonte efetivamente usada. Se dois medidores dependem da mesma referência afetada, concordância entre eles não é validação independente.

Comparar tempo de trabalho fixo com uma referência demonstravelmente não afetada pelo domínio alterado, ou com medida externa apropriada. Não forçar HPET globalmente nem manipular relógios como otimização de jogo. Se não for possível validar a escala de tempo, rotular MHz e ganho como provisórios, sem alegação de desempenho comprovado.

**Gate G2:** worker detecta erro injetado; resultados e janelas concordam; ruído/overhead quantificados; teste negativo histórico explicado ou delimitado; base de tempo com estratégia de validação aprovada.

## 5. E3 — baseline da máquina e dos jogos, sem BCLK

### 5.1 Inventário sem mudança de configuração

Registrar CPU/microcódigo/BIOS, PCI IDs e árvore PCIe, DIMMs instalados/capacidade/frequência efetiva/canais confirmados, NVMe/SATA, GPU e driver, kernel, ambiente gráfico/compositor, versão de Steam/Proton/DXVK/VKD3D quando aplicável, swap, resolução, taxa do monitor e configurações dos jogos.

Não deduzir quad-channel de quatro módulos nem topologia PCIe pelo tamanho físico do slot. Associar cada DIMM/slot e confirmar o que estiver disponível; deixar desconhecido o restante.

Identificar os jogos instalados e selecionar os efetivamente utilizados, sem instalar/comprar títulos por iniciativa do agente. Preferir benchmark integrado, replay ou save/caminho reproduzível; não usar uma partida online variável como único teste.

A RTX 5060 padrão tem 8 GB e interface PCIe x8 em modelos documentados por fabricantes. O E5 v4 oferece PCIe 3.0. Verificar a ligação real sob carga; Gen3 x8 pode ser o esperado nessa combinação, e não se deve exigir x16 elétrico da placa para considerá-la normal. Não quantificar impacto em FPS sem medição. [S3–S5]

Registrar suporte/estado de Resizable BAR, sem tratá-lo como autorização para mod BIOS. Leituras de GPU podem retornar N/A: indisponível não significa zero nem ausência de falha. [S6]

### 5.2 Dois perfis de uso, sem misturá-los

**LAB_SINGLE:** um worker fixado em núcleo físico conhecido; monitor em outro; sem compartilhar o irmão SMT do worker. Topologia reduzida é opcional e exige janela autorizada; usada apenas para investigar teto, não como configuração padrão de jogos.

**GAME_STOCK:** todos os 14 núcleos/28 threads no estado normal original, mesma política de energia e demais configurações em todas as comparações BCLK. Não desativar núcleos para exibir 3,5 GHz e depois apresentar isso como ganho de jogo.

Correções de RAM, slot, driver ou política que forem necessárias devem ser ensaios separados em stock. Gerar uma nova baseline após cada correção, preservando a anterior. Não combinar essas correções com o primeiro teste BCLK.

### 5.3 Protocolo de jogo

Para cada título, definir cenário, duração, resolução, preset, API gráfica, versão do executável, modo de upscaling, reflex/latência e demais opções. Aquecer shader cache antes das passagens medidas, mantendo o mesmo cache entre A/B; registrar qualquer recompilação.

Executar uma condição com a configuração habitual e outra reduzindo somente resolução/escala de renderização, mantendo o máximo possível das opções que afetam CPU. Isso ajuda a discriminar GPU versus CPU, mas não prova sozinho a causa de todo stutter. Evitar mudar para um preset globalmente baixo que também altere densidade, simulação ou distância de visão.

Desativar Frame Generation/Multi Frame Generation, V-Sync e limites de FPS para a comparação de throughput bruto. Não confundir frames gerados com aumento do desempenho do CPU. Depois da comparação bruta, conferir a experiência no perfil habitual de uso, inclusive o limitador se usado.

MangoHud no caminho gráfico suportado é o coletor de referência; para gamescope, respeitar a integração documentada via mangoapp. Salvar dados localmente, sem upload automático. Fixar a versão e validar que o log tenha resolução por quadro suficiente para os percentis; não calcular 1% low a partir de médias periódicas de FPS. [S7]

Medir FPS médio, frametime p50/p95/p99, 1% low com fórmula registrada, quantidade de quadros longos por minuto, uso/frequência/temperatura da GPU, VRAM, RAM/swap, atividade por thread e frequência efetiva do CPU. p99.9/0,1% low é exploratório quando a amostra de cauda é pequena.

Adotar `FPS médio = número de quadros / duração medida`. Definir o 1% low, por exemplo, como `1000 / média dos 1% maiores frametimes em ms`; não renomear `1000 / p99` como a mesma métrica. Preservar dados brutos e a definição usada pela ferramenta para evitar comparar fórmulas diferentes.

Proposta de repetição: duas passagens de aquecimento fora da análise; pelo menos cinco passagens válidas por configuração na triagem, e sete pares A/B na confirmação, com ordem alternada ou randomizada por seed registrado. Cada passagem usa o mesmo trecho, tipicamente 60–120 s. Se só houver benchmark integrado com outra duração, usar sua duração fixa e documentá-la.

Calcular incerteza por passagem/par A/B, não tratando milhares de frames correlacionados como milhares de experimentos independentes. Não descartar passagens ruins sem critério prévio. Registrar motivo e todos os resultados.

**Gate G3:** baseline reproduzível, estado PCIe/VRAM conhecido, cenários definidos, gargalo descrito por jogo e margem estatística suficiente para detectar o ganho buscado.

## 6. E4 — preparação física e de firmware para BCLK

### 6.1 Identificar a placa real e o caminho de clocks

Fotografar frente e verso, serigrafia/revisão do PCB, PCH quando legível sem intervenção arriscada, chip SPI, PLL e buffers associados. Não assumir equivalência entre X99-8D4 e X99-P4 pelo DMI.

Há uma pista no projeto para ICS/IDT `932SQ420DGLF` numa X99-8D3 relacionada. Isso é alvo de inspeção, não identificação da placa local. O datasheet do fabricante contém um domínio comum CPU/SRC/PCI; portanto, a rota exata dos sinais da placa é tão importante quanto ler o nome do CI. [R6, S8]

Construir `clock-tree.md` com cada saída, destino, fonte de evidência, domínio PLL, divisor, frequência nominal, limite e grau de confiança. Verificar CPU BCLK0/BCLK1, interfaces de memória/uncore, referências PCIe/PEG/DMI e dispositivos de armazenamento. O datasheet Intel distingue referências de núcleo/uncore/memória e referências de I/O; não assumir que a placa híbrida as distribui de forma isolada. [S5]

Evidência aceitável: esquema da revisão exata, rastreio de continuidade com placa desenergizada e metodologia segura, análise corroborada de firmware ou medição elétrica adequada. Não levantar clock diferencial de alta velocidade com instrumento ou ponta inadequados. Não reprogramar antes de identificar.

Classificar a rota:

- **Isolada e documentada:** o ajuste pretendido não altera indevidamente referências de I/O; segue para preparação do backend.
- **Compartilhada e documentada:** não aprovar uso diário automaticamente. Um ensaio de margem em bancada exige aceitação explícita de risco de I/O, discos de produção desconectados e roteiro específico.
- **Desconhecida/ambígua:** bloquear escrita BCLK; continuar identificação offline.

### 6.2 Não usar descoberta supostamente passiva sem revisar efeitos

Não executar i2cdetect/i2cdump/setfsb genéricos ou escolher um PLL “parecido” numa lista. O próprio manual de i2cdetect avisa que os probes podem confundir o barramento e causar efeitos adversos. [S9]

Não chamar getters ICC/EFI só porque seus nomes sugerem leitura. A auditoria local encontrou efeitos de inicialização e caminhos de escrita. Não transportar semântica de outra geração de ME ou outra placa. [R7]

Quando existir contrato específico, registrar endereço/protocolo, comandos autorizados, busy/completion, payloads válidos, bits reservados, efeitos de leitura, condição de aplicação, reset e retorno. Endereço de PLL ainda desconhecido deve permanecer `null`, nunca um palpite.

### 6.3 Recuperação e proteção de dados

Antes da primeira escrita BCLK desta campanha, fechar o plano de recuperação da rota selecionada. Para qualquer alteração pré-OS/persistente, exigir backup SPI integral local e mecanismo externo compatível.

Identificar chip, capacidade e tensão pelo componente/datasheet. Obter três leituras integrais consistentes em condição elétrica estável, verificar tamanho e SHA-256 e inspecionar se o conteúdo não é vazio/repetitivo. Guardar cópia fora da máquina. A região BIOS parcial já existente não satisfaz esse critério. [R8]

Documentar alimentação e isolamento do programador; não conectar fontes concorrentes sem projeto elétrico específico. Não assumir 3,3 V ou 1,8 V antes da identificação. A leitura interna com ferramenta de flash precisa de auditoria de efeitos; não classificá-la genericamente como passiva.

Validar o processo de escrita/verificação num chip sobressalente compatível ou arranjo de recuperação apropriado, sem sobrescrever o chip de produção apenas para “testar o backup”. Registrar o que foi realmente validado e o que ainda depende de intervenção manual.

Preparar boot stock conhecido, acesso local, mídia de teste e armazenamento descartável/clonado. Desconectar discos de produção quando houver risco de domínio compartilhado; somente montar arquivos de produção como read-only não é isolamento elétrico. Não prometer que clear-CMOS desfaz variáveis UEFI/ME ou qualquer ajuste persistente.

Preservar checksums de arquivos de teste e leituras iniciais de erros de armazenamento/PCIe/GPU. Escrever somente em arquivos/mídia identificados como descartáveis; nunca apontar ferramentas de stress de disco para dispositivos de produção.

**Gate G4:** identidade física e rota fechadas; efeitos por domínio conhecidos; recuperação disponível e delimitada; dados protegidos; operadores sabem como retornar ao stock sem depender de SSH.

## 7. E5 — preparar backend e dry-run antes de habilitar escrita

O backend deve ser específico para a placa/PLL ou serviço comprovado. Preferir a rota com menor alteração persistente somente se ela suportar aplicação dinâmica e retorno documentados; “volátil” não torna uma troca dinâmica de PLL segura por si só.

Interface proposta, conceitual:

```text
identify()               → identidade e evidências
read_supported_state()   → campos legíveis documentados
plan(target)             → frequência realizável, delta por domínio, mutações previstas
apply_once(plan)         → somente com autorização, identidade e estado exatos
verify_applied(plan)     → readback + validação do clock/tempo
restore(original)       → sequência de retorno específica e documentada
verify_restored()       → auditoria independente
```

Na entrega E5, `apply_once()` real permanece desarmado. Toda execução comum e de CI usa backend fake. A interface `identify()` não pode conter init que dispare SETs ocultos.

Allowlist de endereço, campos, sequência, valores e número de tentativas. Não fazer fallback para outro protocolo, outro PLL ou outro opcode. Não liberar permissões globais para todo acesso MSR/I²C.

Plano assinado/aprovado operacionalmente deve conter hash do código e perfil, boot/identidade, valores realizáveis, limites, método de recuperação, validade da janela e razão do teste. A autorização não se reaproveita automaticamente após um reboot ou mudança de perfil.

Usar representação racional/Hz inteiros para frequências e comparar quantização explicitamente. Se o PLL só oferecer passos discretos, o planner deve mostrá-los; não arredondar silenciosamente nem inventar 100,5 MHz.

Exemplo de perfil preparatório, **sem parâmetros de escrita**:

```json
{
  "mode": "dry-run",
  "write_enabled": false,
  "target": "E5-2690 v4 / Arch Linux / placa a confirmar",
  "pll_id": null,
  "clock_tree_verified": false,
  "recovery_ready": false,
  "supported_bclk_hz": [],
  "requested_candidates_hz": [],
  "proposal_first_campaign_max_delta_pct": 2.0,
  "allow_voltage_changes": false,
  "allow_ratio_changes": false,
  "allow_power_limit_changes": false,
  "allow_persistent_changes": false,
  "allow_automatic_reboot": false,
  "allow_auto_escalation": false
}
```

Testar estado inesperado, quantização não permitida, alvo fora da allowlist, retorno de erro, timeout, falha de transporte, persistência inesperada, mudança em domínio não autorizado e impossibilidade de restaurar. Conferir que nenhum teste de software tenha endereço genérico operacional como fallback.

**Gate G5:** dry-run reproduzível; backend testado com injeção de falhas; conjunto exato de escritas revisado; custo de medição conhecido; G1–G4 cumpridos. Só então propor a primeira execução real, com a frequência realizável e seus efeitos exatos.

## 8. E6 — campanha BCLK, após todos os gates

### 8.1 Separar BCLK de multiplicador e demais ajustes

Usar a tabela de turbo original durante a campanha BCLK e conferir seu estado antes/depois. Não adicionar 36×, uniformização de bins ou undervolt simultaneamente. Tensão, PL1/PL2, proteções, SMT, governor, EPB, GPU, driver e cenário permanecem constantes dentro de cada comparação.

Não habilitar perfil automático de OC da BIOS. Mesmo com a mesma configuração de tensão, registrar tensão/potência observadas quando disponíveis: automações do firmware podem alterar o comportamento elétrico. Se houver aumento inesperado relevante ou campo não confiável, interromper para revisar, não esconder o efeito.

### 8.2 Valores candidatos e sequência

Roteiro inicial nominal: stock → 100,5 → stock → 101,0 → stock → 101,5 → stock → 102,0 MHz. **É apenas uma proposta e só vale se o hardware documentado suportar esses valores.**

Se o passo realizável for diferente, substituir pelo conjunto validado no datasheet/backend; informar a quantização e o delta real. Um PLL cujo primeiro passo seja 101,3 MHz, por exemplo, não recebe um comando inventado de 100,5 MHz. Cada candidato e eventual passo maior precisam ser revisados antes do ensaio.

Nenhum valor é previamente declarado estável. Teto da primeira campanha: aproximadamente +2% sobre a referência stock medida, sem arredondar acima do limite aprovado. 103/104/105 MHz não entram por uma rotina de busca automática. Reavaliar faixa apenas após retorno stock correto, ausência de erros e ganho útil na primeira campanha.

Quando a rota só aplicar no boot, tratar cada boot como ensaio separado e autorizado. Não implantar loop de reboot ou serviço que tenta aumentar até travar.

### 8.3 Testar primeiro retorno, depois desempenho

No primeiro candidato: aplicar o menor passo aprovado; verificar frequência e base de tempo; coletar telemetria curta; retornar imediatamente a stock; verificar estado de CPU, memória/I/O e controles. Só avançar depois de provar esse retorno normal. Isso não simula uma recuperação de hard hang; a recuperação externa continua necessária.

Depois, por candidato aprovado:

| Camada | Protocolo proposto | Condição de passagem |
|---|---|---|
| Sanidade | Janela curta, até 60 s com retorno incluído, workload verificável leve | Clock/tempo coerentes, nenhum erro, restauração conferida |
| Triagem | 10–15 min em perfil separado: CPU, RAM e I/O de teste | Sem erros de cálculo, memória, AER, Xid, reset ou corrupção |
| Single-thread | Trabalho fixo repetido; perfil LAB_SINGLE idêntico ao stock | Ganho além da incerteza e cálculo correto |
| Multithread diagnóstico | Carga progressiva controlada, sem alterar ratios | Não surgir regressão/erro ao aproximar uso real |
| Jogos | Perfil GAME_STOCK, cenários fixos e pares A/B | FPS/frametimes comparáveis e sem novos problemas |
| Candidato final | 1–2 h de cargas relevantes + memória dedicada + sessões longas nos jogos-alvo | Evidência adicional de estabilidade no escopo testado |

As durações são especificações do protocolo, não prazo de execução deste plano nem garantia universal de estabilidade. Eventos de idle/carga, reinício e cold boot também devem ser conferidos quando a rota aprovada envolver persistência; o boot padrão permanece stock durante a pesquisa.

### 8.4 Critérios conservadores de interrupção

Proposta térmica da campanha: começar abaixo de 70 °C; parar ao atingir o menor valor entre 85 °C e Tjmax validado menos 15 °C. Esses valores são margens de laboratório, não limites oficiais novos da Intel. Não alterar proteções do hardware. Registrar temperatura ambiente e monitorar VRM de forma válida quando não houver sensor confiável; ausência de sensor não prova margem térmica.

Reprovar diante de: qualquer erro computacional; incremento de erro ECC/EDAC ou MCE; AER novo, inclusive corrigido; novo Xid/timeout/reset de GPU; erro SATA/NVMe/CRC ou checksum; queda inesperada persistente de link PCIe sob carga; sensor/coletor inválido; base de tempo inconsistente; throttling; alteração não autorizada; travamento ou recuperação não confirmada.

Comparar novos eventos com baseline, não tomar contadores históricos acumulados como evento atual nem ignorá-los quando já estavam saturados. Ausência de contador suportado significa limite de observabilidade; não certificação de ausência de erro. Xid pode ter causas diferentes: registrar o código, reprovar a janela e diagnosticar em stock antes de atribuir causalidade ao BCLK. [S10]

Se o clock aumentar e a vazão cair, a configuração é reprovada como melhoria até explicar o motivo. Nunca subir tensão ou o próximo passo automaticamente para “resolver” uma falha.

## 9. Quantificar expectativa e decisão

Assumindo BCLK inicial de exatamente 100 MHz e o mesmo multiplicador, apenas para cenários matemáticos:

| BCLK | Frequência a 35× | Frequência a 32× | Variação de clock |
|---|---:|---:|---:|
| 100 MHz | 3,500 GHz | 3,200 GHz | 0% |
| 100,5 MHz | 3,5175 GHz | 3,216 GHz | +0,5% |
| 101 MHz | 3,535 GHz | 3,232 GHz | +1% |
| 102 MHz | 3,570 GHz | 3,264 GHz | +2% |
| 103 MHz | 3,605 GHz | 3,296 GHz | +3% |
| 105 MHz | 3,675 GHz | 3,360 GHz | +5% |

As linhas 103/105 MHz não são metas autorizadas nem indicação de estabilidade. Usar no relatório final o BCLK efetivamente validado e a frequência efetiva de cada carga, não esses valores nominais.

Para trabalho limitado apenas pela taxa do núcleo e com o restante inalterado, +3% de clock corresponde a aproximadamente +3% de throughput, não +20%. Um jogo a 100 FPS passaria a cerca de 103 FPS somente nesse cenário idealizado. GPU, memória, I/O, escalonamento e diferentes bins de turbo podem mudar a resposta real; não prometer eliminar um gargalo acentuado.

A maior frequência de boot, a maior frequência que passa uma carga curta e a melhor configuração para uso diário são três resultados distintos.

### 9.1 Relatório final obrigatório

Apresentar por configuração: identidade, BCLK nominal e validado, domínio afetado, frequência efetiva, vazão por tempo de parede/thread, potência/temperatura, erros, estabilidade ensaiada e estado restaurado. Por jogo: configuração, FPS médio, 1% low, p99, stutters, incerteza e alteração relativa ao stock.

Classificar cada candidato como:

- **Ganho comprovado:** diferença positiva repetível, além da incerteza, sem novos erros/regressões relevantes no escopo.
- **Ganho não resolvido:** diferença pequena em relação ao ruído ou metrologia insuficiente; não arredondar para sucesso.
- **Regressão/instabilidade:** erro ou piora consistente, mesmo que MHz aumente.

Critério proposto de interesse prático, a fixar antes das medições: pelo menos +2% no FPS médio do jogo prioritário ou +3% no 1% low, com demais métricas sem regressão relevante acima da incerteza. Ganhos menores podem ser documentados como reais, mas não justificam automaticamente manter risco de I/O/firmware numa máquina de uso diário.

A conclusão pode ser que o BCLK dessa plataforma não oferece benefício suficiente. Isso é resultado válido da campanha, não motivo para falsificar melhoria, ampliar risco ou comprar outra plataforma sem antes medir.

## 10. Instrução operacional resumida para o agente

Implementar E1–E5 em mudanças pequenas e revisáveis, sem executar writes de hardware, alterar boot, parar serviços, instalar firmware ou publicar dados privados como consequência automática deste documento. Rodar testes sintéticos e validações offline disponíveis; registrar exatamente o que foi executado.

Inventário que dependa de privilégios, mudança de topologia ou comandos com efeitos exige escopo explícito. Usar dados já existentes quando bastarem, mas conferir identidade e estado antes de qualquer futura janela de hardware.

Ao concluir a preparação, produzir `BCLK_READINESS.md` com G1–G5 em PASS/BLOCKED, evidência por item, PLL real, mapa de clocks, recuperação, candidato exato, frequência realizável, riscos e sequência de retorno. Não oferecer um comando de escrita real quando PLL, rota ou recuperação estiverem desconhecidos. Não confundir preparação com autorização consumida ou ensaio realizado.

## Referências e proveniência

### Repositório analisado, revisão fixada

- [R1 — README e estado da investigação](https://github.com/lamggm/xeon-e5-v4-investgation/blob/d2db64209437d49739ddc7144cc6bd2d03c14c4f/README.md)
- [R2 — Dois núcleos sob 0x40](https://github.com/lamggm/xeon-e5-v4-investgation/blob/d2db64209437d49739ddc7144cc6bd2d03c14c4f/runs/two-core-20260912/REPORT.md)
- [R3 — Dois núcleos sob 0x38](https://github.com/lamggm/xeon-e5-v4-investgation/blob/d2db64209437d49739ddc7144cc6bd2d03c14c4f/runs/ucode38-two-cpu-CYK6ii17/REPORT.md)
- [R4 — Controlador de hotplug/ratio](https://github.com/lamggm/xeon-e5-v4-investgation/blob/d2db64209437d49739ddc7144cc6bd2d03c14c4f/scripts/ucode38_two_cpu_probe.py)
- [R5 — Log de resultados computacionais](https://github.com/lamggm/xeon-e5-v4-investgation/blob/d2db64209437d49739ddc7144cc6bd2d03c14c4f/runs/ucode38-two-cpu-CYK6ii17/live.jsonl.worker.log)
- [R6 — Identificação de PLL/firmware](https://github.com/lamggm/xeon-e5-v4-investgation/blob/d2db64209437d49739ddc7144cc6bd2d03c14c4f/sources/pll-firmware-identification.md)
- [R7 — Auditoria ICC](https://github.com/lamggm/xeon-e5-v4-investgation/blob/d2db64209437d49739ddc7144cc6bd2d03c14c4f/sources/icc-deep-audit.md)
- [R8 — Aquisição e análise de firmware](https://github.com/lamggm/xeon-e5-v4-investgation/blob/d2db64209437d49739ddc7144cc6bd2d03c14c4f/runs/firmware-20260912/REPORT.md)
- [R9 — Anonimização e proveniência](https://github.com/lamggm/xeon-e5-v4-investgation/blob/d2db64209437d49739ddc7144cc6bd2d03c14c4f/PUBLICATION.md)

### Documentação primária consultada

- [S1 — Manual perf-stat distribuído pelo Arch](https://man.archlinux.org/man/perf-stat.1.en)
- [S2 — Manual turbostat distribuído pelo Arch](https://man.archlinux.org/man/turbostat.8.en)
- [S3 — NVIDIA: família RTX 5060](https://www.nvidia.com/pt-br/geforce/graphics-cards/50-series/rtx-5060-family/)
- [S4 — MSI: RTX 5060 8G VENTUS 2X OC V1, interface x8](https://www.msi.com/Graphics-Card/GeForce-RTX-5060-8G-VENTUS-2X-OC-V1/Specification)
- [S5 — Intel: E5 v4, datasheet elétrico 333809-003US](https://cdrdv2-public.intel.com/333809/xeon-e5-v4-datasheet-vol-1.pdf)
- [S6 — NVIDIA System Management Interface](https://docs.nvidia.com/deploy/nvidia-smi/index.html)
- [S7 — MangoHud, documentação do projeto](https://github.com/flightlessmango/MangoHud/blob/master/README.md)
- [S8 — Renesas/IDT: 932SQ420D datasheet](https://www.renesas.com/en/document/dst/932sq420d-datasheet)
- [S9 — Manual i2cdetect distribuído pelo Arch](https://man.archlinux.org/man/i2cdetect.8.en)
- [S10 — NVIDIA: introdução aos erros Xid](https://docs.nvidia.com/deploy/xid-errors/introduction.html)

As fontes suportam características e limitações técnicas. Durações, thresholds, gates, estrutura de arquivos e critérios de interesse prático são decisões propostas neste plano, não resultados já obtidos nem especificações de fabricantes. O PLL citado como pista não foi identificado na máquina do usuário.
