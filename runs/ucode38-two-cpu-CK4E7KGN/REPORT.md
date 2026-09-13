# Janela abortada antes de ratio — identidade de CPUs online

Controlador: commit ba29b2d; SHA-256 original a6627bb297ce371af6bece808e4e7b3a2f0c48a82df551899dceca6a7df9f24d.

A janela autorizada entrou em online=[0,2], mas o preflight reduzido abortou em `Reduced CPU identity mismatch`, antes de workload ou escrita de ratio. O ciclo de hotplug/restauração levou 9,3088 s. Journal não contém phase_start, activated ou write_readback. Isso não é resultado de frequência nem recusa de 36x pelo hardware.

O controlador restaurou online0-27, todas as políticas e afinidade. Seu final_audit passou, e o wrapper retornou2 refletindo o aborto, sem erro adicional de auditoria. Uma comparação externa read-only dos arquivos before-live.json/after-live.json em ../ucode38-two-cpu-preparation-20260913-130926 conferiu igualdade de identidade, MSRs de CPU0/2, políticas, contadores térmicos, BIOS_CNTL e taint. O wrapper capturou kernel sem linhas notáveis de MCE/thermal/MSR nesse intervalo.

## Causa e correção offline

O validador reduzido exigia `cpu cores=14` e `siblings=28`, números da topologia completa. A referência Linux `arch/x86/kernel/cpu/proc.c` expõe respectivamente `c->booted_cores` e peso de `topology_core_cpumask`. `arch/x86/kernel/smpboot.c:remove_siblinginfo` atualiza ambos ao retirar threads/cores. São contadores dinâmicos, não identidade imutável do SKU.

Referências consultadas (master, não apresentadas como cópia exata do kernel instalado):
- https://raw.githubusercontent.com/torvalds/linux/master/arch/x86/kernel/cpu/proc.c
- https://raw.githubusercontent.com/torvalds/linux/master/arch/x86/kernel/smpboot.c

As respostas de cpuinfo DURANTE esta primeira janela não foram preservadas; a mensagem genérica não identifica qual campo divergente. Portanto, a atribuição a esses campos é suportada pelo código e pela transição, não por captura direta desses valores nesta tentativa. O erro corrigido passa a imprimir campos esperados/observados numa recusa.

Criada uma fixture claramente sintética 2 cores/2 siblings, derivada dessa semântica: reproduziu o erro antes do patch. Correção exige exatamente2/2 no modo reduzido, preservando marca/modelo/CPUID/microcódigo/boot/core IDs e recusando14/28 nessa janela. A validação de topologia completa não foi alterada. Todos107 testes, incluindo duas integrações sintéticas adicionais, passaram após correção. SHA-256 corrigido: 4c283c633ada998644e68270c0f12f4d496578acd3d980378dd673042e9bb406.

O teste live de frequência ainda não ocorreu nesta pasta. Não extrapolar este aborto para capacidade de overclock; uma nova janela deve ser delimitada e seus dados preservados separadamente.
