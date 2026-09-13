# Xeon E5-2690 v4 — investigação de turbo acima de 3,5 GHz

Repositório de experimentos, evidências e resultados negativos. **Nenhum unlock acima de 3,5 GHz foi demonstrado até agora.**

## Preparação de BCLK — bloqueada para hardware

Estado e evidências atuais: [BCLK_READINESS.md](BCLK_READINESS.md). A preparação de recuperação/metrologia não autoriza BCLK: ainda faltam identidade física do PLL, distribuição de clocks, recuperação validada e os demais gates. Os resultados históricos abaixo permanecem inalterados.

## Objetivo e critérios

Superar o turbo original por frequência **efetiva** (APERF/MPERF ou `turbostat Bzy_MHz`), não apenas por escrita/readback de registradores. Primeiro provar com **um único worker fixado na CPU lógica 2**. Qualquer indício acima do stock precisa de repetição e carga com resultado computacional verificável antes de ser chamado de sucesso; um pico isolado próximo de 3500 MHz não basta.

## Plataforma observada na investigação inicial

- Xeon E5-2690 v4, Broadwell-EP, CPUID `406F1`, 14 núcleos / 28 threads.
- Microcódigo `0xb000040`; placa DMI `INTEL X99-P4 V8.2`, BIOS AMI 5.11 de 2025-02-19.
- PCI indica HM55: LPC `8086:3b09`, SMBus `8086:3b30`. Nome comercial X99 não identifica o chipset real.
- Estado stock: `0x1AC=0`, `0x1AD=0x2020202020212323`, `0x1AE=0x2020202020202020`.
- `0xCE` bit 28 = 1 não garante OC; `0x194` bit 20 = 0 não concede multiplicadores extras.

A identidade e o estado devem ser conferidos novamente antes de cada experimento.

## Resultados preservados

| Ensaio | Frequência efetiva | Interpretação |
|---|---|---|
| 38× apenas no bin 1C | 3204–3330 MHz | Inconclusivo para ativação do bin: um worker não significa apenas um núcleo físico ativo |
| Controle 30× uniforme nos bins 1–14 | 2999–3000 MHz | Override realmente impõe teto menor, apesar de pedidos acima de 30× |
| 38× uniforme nos bins 1–14 | 3221–3358 MHz | Esse caminho não demonstrou aumento acima do turbo original |

No ensaio controlado anterior: pico observado de 54 °C, sem aumento dos contadores de throttling e restauração verificada. **`stress --cpu` sair com código zero não valida correção aritmética**: os registros antigos de “sem erro reportado” não equivalem a estabilidade comprovada.

## Organização

- `archive/initial-workspace/`: cópia imutável dos scripts, journals JSONL, telemetria e relatórios da investigação anterior. Caminhos absolutos nos documentos são históricos.
- `sources/v4-research/`: fontes e páginas capturadas, revisão de forks, EFI publicados, hashes e desassemblagem. Binários são material de auditoria, **não executar nem instalar**.
- `sources/agent-reports/`: pesquisas E3/E5 produzidas pelos subagentes; alegações exigem conferência da fonte.
- `scripts/`: cópias operacionais dos controladores e testes; evoluções ficam em commits separados do arquivo histórico.
- `runs/`: novos ensaios, preflights, dry-runs, testes e relatórios.
- `provenance.json`: origem, tamanho e SHA-256 dos artefatos importados.

Leituras principais: [teste controlado](archive/initial-workspace/controlled-turbo-report.md), [registradores e próximos testes](archive/initial-workspace/registers-next-tests-report.md), [ledger de fontes](archive/initial-workspace/register-research-ledger.json), [pesquisa E5 v4](sources/v4-research/REPORT.md).

## Segurança e escopo

- Um worker; ratios uniformes nos bins 1–14, preservando campos 15–16. Não escalar automaticamente a carga.
- Sem tensão extra, BCLK, alteração de BIOS, potência, proteção térmica, governor, EPB ou hotplug de CPUs.
- Preflight <90 °C; corte >=98 °C; entre fases <80 °C; deadline de 60 s.
- Journal com `fsync`; desativar e conferir `0x1AC` antes de restaurar `0x1AD`/`0x1AE`; leitura independente após o ensaio.
- SIGKILL, hard hang, reset, queda de energia e I/O bloqueado podem impedir rollback por software. Não há watchdog externo.
- Escritas MSR podem marcar `CPU_OUT_OF_SPEC`; restauração não apaga o taint histórico.
- Não interromper builds alheios. Se houver carga pesada, identificar e coordenar a pausa antes da janela.
- Não executar EFI RC9: a auditoria encontrou semáforo Haswell em `0x1AF`, apesar de CPUID v4; uma variante fecha OC Lock.
- Mailbox `0x150`: validar comando GET individual e busy/status antes de consultar. Sem varredura de opcodes/SETs.
- BCLK depende de identificar o PLL físico e a distribuição de clocks; não tentar por nome da placa.

## Ensaio mais recente — fronteira 34× / 35× / 36×

[Relatório completo e dados](runs/boundary-20260912/REPORT.md): controle 30× mediu 3000 MHz; 36× chegou a 3316 MHz. Não houve frequência acima de 3500 MHz. Pico de 55 °C, sem incremento de throttling e restauração independente confirmada. 34×/35× também não sustentaram os alvos; isso não localiza uma fronteira exata em 35×.

```sh
python3 scripts/checks_boundary_turbo.py
python3 scripts/checks_controlled_safety.py
python3 scripts/controlled_turbo.py --boundary --dry-run
```

## Resultado mais recente — dois núcleos físicos online

[Relatório da janela autorizada](runs/two-core-20260912/REPORT.md): com apenas os físicos0/2 online e um único worker, os degraus foram **30×→3000, 34×→3400, 35×→3500 e 36×→3500 MHz**. Stock antes/depois=3500MHz. Isso removeu a ambiguidade que mantinha as medições anteriores perto de3,3GHz; **não liberou bins acima de35×**.

Pico57°C, candidato36× com22,71–25,83W, sem indicação atual dos limites térmicos/elétricos documentados. A janela levou37,86s; online0–27 e112 campos de políticas foram relidos e conferidos com os originais, além dos MSRs. Não há método acima de35× demonstrado; não foram alterados tensão, BCLK, limites de potência ou proteções.

## Rodada anterior — térmico, potência, políticas e instruções

[Relatório e dados completos](runs/limits-20260912/REPORT.md): quatro matrizes com inteiro escalar, SSE2, EPB=0 e governor performance; **24 fases com resultado computacional conferido**. Nenhum clock acima de35×. Pico56 °C, potência package máxima28,19 W nas janelas assentadas, contra PL1/PL2 de135/162 W. Sem indicação atual de PROCHOT, power-budget, VR thermal ou EDP; sem modulação de clock e sem incremento de throttling. EPB/governor e MSRs restaurados e conferidos.

A única consulta mailbox tentada foi GET0x1C da CPU2, com fonte Linux validada: completion31/0x1f, sem ratio válido. Nenhum SET ou fallback. A hipótese seguinte de contagem de núcleos foi depois testada na janela autorizada descrita acima. BCLK segue condicionado à identificação do PLL.

## Avanço de firmware — rota OC da própria BIOS

[Análise e evidências](runs/firmware-20260912/REPORT.md): duas leituras idênticas da região BIOS real de 8 MiB, sem programador flashrom ou alteração de proteção. O código fora do volume NVAR é idêntico à região BIOS da referência V8.2/005/2025-02-19. **Não é backup completo da SPI**: ME/descritor locais não foram obtidos.

O IFR contém menu OC suprimido por constante; `OcInit` usa uma rota distinta de `0x1AC`: campo `IntelSetup[0x1640]` → mailbox `0x150/0x11`, domínio 0. A configuração persistida tem `IntelSetup[0x161E]=0`, e o código exige também bit 8 de uma resposta válida ao GET `0x01`. Menu existente e faixa de UI até 80 não demonstram multiplicador desbloqueado. Habilitar o menu inteiro pode tocar tensão/SMBus/straps/reset e não é um teste autorizado.

O microcódigo `0x0B000038` foi encontrado e teve checksum validado no firmware; o log confirma atualização Linux para `0x0B000040`. Retirar apenas o patch Linux não deixa a CPU sem microcódigo carregado pelo firmware.

**Consulta real autorizada GET `0x01`: completion 0, payload `0x223`, byte inferior 35 e bit 8 (gate de OcInit) = 0.** Uma única submissão no controlador `f3ce224`, sem SET/fallback. A resposta atual mantém o gate fechado mesmo se o menu fosse revelado; não prova fuse nem impossibilidade física. Controles MSR, BIOS_CNTL e online foram conferidos sem alteração. O kernel registrou novamente `CPU_OUT_OF_SPEC` pela escrita de transporte da consulta. O probe passou em 25 testes; as nove suítes isoladas passaram em 80 testes no total.

## Boot opcional preparado — comparação de microcódigo

[Preparação original](runs/microcode-boot-20260912/LEIA-ME.md): entrada manual separada em `/boot/grub/custom.cfg`, acrescentando apenas `dis_ucode_ldr`, sem alterar o boot padrão. Posteriormente o usuário iniciou por essa entrada; **`0x0B000038` foi confirmado nos 28 CPUs e uma nova consulta GET01 explicitamente autorizada retornou o mesmo `0x223`, bit8=0**. [Resultado A/B e auditoria](runs/microcode-get01-20260913/LIVE-RESULT.md). Naquela etapa, nenhum SET ou teste de frequência foi feito nessa revisão; o ensaio de ratio posterior está documentado abaixo. Controles/políticas/BIOS_CNTL e contadores térmicos permaneceram iguais antes/depois; taint CPU_OUT_OF_SPEC foi registrado. O bit63 de `0xCE` difere entre boots, sem interpretação de unlock. Controlador `b7926ec`, 85 testes; autorização de consulta consumida. Nenhum reboot automático foi instalado ou executado.

O ZIP original da região BIOS foi entregue para salvar fora da máquina; CRC e SHA-256 do BIN foram verificados. **Backup parcial, sem ME/descritor locais**, não uma imagem de recuperação integral da SPI.

## Rodada posterior — ratio sob 0x38 e backend ICC

[Ensaio real, dados e limites da conclusão](runs/ucode38-ratio-20260913/REPORT.md): um worker CPU2, 28 CPUs online, stock → 30× → 35× → 36× → stock. Medianas: **3323 / 3000 / 3353 / 3349 / 3347 MHz**. Nenhuma frequência acima de 3500 MHz; 35× também não atingiu 3500, portanto **esta janela não isola a fronteira exata no microcódigo antigo nem prova equivalência integral com 0x40**. Cinco cargas escalares com cálculo conferido; 98 testes de software; pico 50 °C; restauração independente de MSRs, políticas, topologia e demais controles confirmada. A nova janela de dois físicos foi perguntada, mas expirou sem resposta: não executada nem agendada.

[A auditoria dos executáveis ICC](sources/icc-deep-audit.md) identificou ME/HECI, não um driver de PLL local. Inicialização de API e IccPlatform têm efeitos além de leitura: não executar getters/EFI como descoberta passiva. O Intel SDM documenta `0xCE[63:48]` como reservado; o bit63 diferente entre boots não recebeu interpretação de unlock. O PLL físico permanece desconhecido. Sem novos comandos mailbox, hotplug, tensão, BCLK, NVRAM ou flash nesta rodada.

## Resultado atual — fronteira sob 0x38 com dois físicos

A janela de dois físicos foi posteriormente autorizada e executada. Após corrigir um validador que confundia contadores online de cpuinfo com capacidade do SKU, [o ensaio completo](runs/ucode38-two-cpu-CYK6ii17/REPORT.md) obteve **stock→3500, 30×→3000, 35×→3500, 36×→3500, stock→3500 MHz**. Um worker CPU2, somente CPU0/CPU2 online durante a carga, cinco resultados de cálculo conferidos. **36× efetivo não foi alcançado.**

O resultado coincide com a fronteira anterior sob 0x40: impedir a atualização Linux não liberou 36× por esse caminho. Não prova fuse específico ou impossibilidade universal. Pico 51 °C; candidato assentado com 21,41–24,05 W e sem flags atuais de limitação no decoder, sem térmico ativo. Janela de 30,52 s; as 28 CPUs, políticas e MSRs foram restaurados e auditados independentemente. Controlador e224250; 107 testes passaram. O [aborto inicial sem escrita de ratio](runs/ucode38-two-cpu-CK4E7KGN/REPORT.md) também foi preservado. Nenhum novo mailbox, tensão, BCLK, NVRAM ou flash foi aplicado.

## Reprodução sem hardware

```sh
cd scripts
python3 checks_stress38.py
python3 checks_controlled_turbo.py
python3 controlled_turbo.py --dry-run
```

`--execute` exige sudo e altera MSRs reais; não faz parte da validação ordinária de software. O código é específico para este host e aborta em identidade/estado incompatível.

## Repositório público

Esta cópia tem identificadores do host e conversa privada removidos de todo o histórico. Consulte [o escopo de anonimização e o mapa dos commits](PUBLICATION.md); hashes históricos dos registros alterados referem-se aos originais locais.

[lamggm/xeon-e5-v4-investgation](https://github.com/lamggm/xeon-e5-v4-investgation). Os dumps locais de firmware/NVRAM e as ferramentas privadas permanecem fora do Git, em `private/`; os caminhos absolutos nos registros são históricos. A publicação não autoriza executar experimentos em outra máquina nem transforma um backup parcial da região BIOS em recuperação completa da SPI.
