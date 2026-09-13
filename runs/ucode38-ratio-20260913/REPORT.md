# Microcódigo 0x38: ensaio real de ratio e auditoria ICC

## Resultado

**Nenhuma frequência efetiva acima de 3500 MHz foi observada.** O controle 30× funcionou; 35× e 36× não sustentaram seus alvos. Este ensaio com todos os 28 CPUs online **não identifica uma fronteira exata em 35× e não conclui equivalência integral entre os microcódigos**. A comparação anterior do GET01 continua válida apenas para aquele gate.

O teste live terminou com exit 0, cinco cargas com cálculo conferido e restauração independente confirmada. Exit 0 significa execução/recuperação corretas, não desbloqueio.

## Escopo realmente executado

- Autorização do usuário para aprofundar partes sensíveis; sudo normal autenticado. Escopo anunciado: um worker CPU2, stock → 30× → 35× → 36× → stock, sem hotplug.
- Xeon E5-2690 v4, CPUID 406F1; DMI X99-P4 V8.2; boot `dis_ucode_ldr`; microcódigo `0xb000038` em todos os 28 CPUs.
- Três overrides, somente endereços/valores permitidos de 0x1AC, 0x1AD e 0x1AE. Ratios uniformes nos campos dos 14 físicos, campos 15–16 preservados.
- Nenhuma nova consulta/SET mailbox 0x150. Nenhum ajuste de tensão, BCLK, potência, EPB, governor, NVRAM, ME ou flash. Nenhuma CPU offline e nenhum reboot.
- Janela do controlador: 22,117 s. Corte >=98 °C, preflight <90 °C, monitor com deadline de 60 s e aborto por lacuna detectada >100 ms. Essas proteções por software não cobrem hard hang/SIGKILL/queda de energia.

## Frequência efetiva: turbostat Bzy_MHz, CPU2

Somente amostras assentadas, com atividade adequada, sem sobreposição das transições. Não são números lidos da tabela de ratio.

| Fase | Amostras | Mínimo MHz | Mediana MHz | Máximo MHz |
|---|---:|---:|---:|---:|
| Stock anterior | 3 | 3306 | 3323 | 3363 |
| Controle 30× | 8 | 2999 | 3000 | 3000 |
| Pedido 35× | 8 | 3302 | 3353 | 3369 |
| Pedido 36× | 8 | 3238 | 3349 | 3384 |
| Stock posterior | 4 | 3258 | 3347 | 3368 |

Cinco processos escalares, um por fase, devolveram `verified=true`, resultado aritmético 4142101520 e afinidade `[2]`. O worker foi recompilado antes do teste com os flags existentes: binário byte-idêntico, SHA-256 `dbadaa9642afd30167b8badb6e8b084603dbd4dce692ea6f7156fd15a629e6f2`; desassemblagem escalar e sem AVX no código compilado inspecionado. Isso é validação curta de cálculo, não certificação de estabilidade prolongada.

## Estado e limites

- Preflight externo: máximo 46 °C. Máximo nas 413 amostras do controlador: **50 °C**.
- Potência package no coletor completo: **18,74–24,01 W**, incluindo intervalos de transição; não confundir com faixa exclusiva da fase 36×.
- Comparação externa antes/depois: identidade/topologia, controles MSR de CPU0/CPU2, políticas, limites powercap, contadores de throttling, BIOS_CNTL e hashes de código iguais. Todos os 28 CPUs permaneceram online.
- Três restaurações do override e uma verificação final interna; os arquivos `before-experiment.json` e `after-experiment.json` fornecem uma segunda auditoria independente.
- O kernel registrou o aviso esperado de WRMSR 0x1AD/CPU_OUT_OF_SPEC. O valor numérico do taint já existente permaneceu igual. O intervalo de kernel capturado não contém MCE, hardware error ou evento térmico adicional.

## Interpretação e fronteira não resolvida

O controle inferior elimina a hipótese de um override completamente inoperante. Entretanto, **35× não chegou a 3500 MHz**, portanto o resultado de 36× não isola um clamp em 35× nesse boot. A atividade dos outros núcleos continua não controlada; o comportamento se parece com as janelas antigas de topologia completa, mas isso não prova uma causa única.

A comparação limpa anterior com dois físicos online foi realizada sob 0x40. Uma nova janela de até 60 s com CPU0/CPU2 foi proposta após este resultado, com restauração das 28 CPUs/políticas. A solicitação específica de autorização expirou sem resposta. **Não houve hotplug nem autorização consumida para essa nova janela.** Não agendar, repetir ou ampliar automaticamente.

## Avanço de análise de firmware

Ver [icc-deep-audit.md](../../sources/icc-deep-audit.md), com hashes, offsets de instruções e fontes primárias:

1. IccOverClocking usa protocolo ME/HECI e endpoint ICC 8; isso não identifica um PLL externo nem demonstra serviço utilizável na placa HM55 híbrida.
2. A inicialização do protocolo encadeia comandos e chega à construção/envio de um registro pelo comando 0x09. Não chamar os getters como identificação passiva sem validar a sequência inteira.
3. IccPlatform inclui política de desligamento de clocks não usados, escrita de variável e acesso de escrita ao chipset. Presença de menu não autoriza executá-lo como probe.
4. Intel SDM071 §2.16/Table 2-36 documenta **0xCE[63:48] reservado** para o conjunto que inclui 06_4F. O bit63 que difere entre os boots não tem semântica documentada de desbloqueio. O pai conferiu o PDF e a referência de família independentemente.
5. Inventário Linux somente leitura não encontrou /dev/mei, clientes MEI ou função HECI Intel enumerada. Efivarfs existe, mas os nomes IntelSetup-*, Icc*, ICC* e MeSetup-* não apareceram. Ausência de exposição ao OS não prova ausência física/firmware.

PLL físico, roteamento dos clocks e mecanismo externo de recuperação SPI continuam sem identificação/validação. Não houve varredura SMBus, invocação de EFI ou uso de flashrom internal.

## Reprodutibilidade e falhas de preparação

- Novo entrypoint `scripts/ucode38_ratio_probe.py`: identidade/snapshot/allowlist próprios. Expectativas e decoder são injetados nas mecânicas compartilhadas sem mudar os defaults legados.
- 98 testes em processos separados passaram na cópia congelada: 85 anteriores + 13 do novo probe. Evidência final em `frozen-validation-final/summary.json`. Casos sintéticos incluem escrita parcial, sinais, worker e falha de auditoria final.
- A execução utilizou `private/ucode38-ratio-frozen-20260913/`, com hashes em `frozen-manifest.json`, evitando corrida com trabalho paralelo. O snapshot estava congelado por hash, ainda não commitado no instante da execução; o commit posterior preserva o código correspondente. Todos os arquivos operacionais foram depois comparados byte a byte por hash com essa cópia.
- Primeira validação relocada encontrou um diretório de fixture ausente. Criado somente o diretório privado de fixture; a suíte completa foi repetida e passou, sem enfraquecer testes. Os logs da tentativa inicial foram preservados.
- Um wrapper de auditoria recebeu erroneamente um caminho completo onde esperava apenas nome de fase; falhou ao criar seu JSON. Nenhuma escrita MSR ocorreu nessa etapa.
- A primeira invocação do CLI incluiu a opção inexistente `--authorized-ratio-test`; argparse recusou antes de criar journal ou acessar hardware. Foi confirmada a ausência de journal, lida a interface real e usada somente `--execute --journal`. `before-live.json`/`after-live.json` pertencem a essa recusa de parser, não à matriz real.
- A matriz real está em `live.jsonl`, `live.jsonl.worker.log`, `live.jsonl.turbostat.log`, `before-experiment.json`, `after-experiment.json` e `kernel-experiment.log`. Resumos calculados: `live-summary.json` e `quantified-results.json`.

O boot antigo continua ativo; o Arch normal permanece como padrão. Nenhuma mudança de boot/reinício foi executada nesta rodada.
