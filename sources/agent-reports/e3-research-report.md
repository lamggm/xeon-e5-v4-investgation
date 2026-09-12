# Xeon E3: métodos reais e transferência para E5-2690 v4

Conclusão: o precedente mais forte de overclock expressivo em E3 é BCLK no Skylake v5, não multiplicador desbloqueado. O exemplo testado chegou a 4078 MHz usando BCLK de 120 MHz.[3] Não encontrei uma receita E3 documentada e validada para transferir diretamente ao 406F1.

| Método / geração | Mecanismo e registradores | Pré-requisitos e evidência | Aplicação ao E5-2690 v4 |
|---|---|---|---|
| E3 v1/v2: supostos +4 bins | Overclock limitado de turbo é uma capacidade do SKU, não uma regra para todo Sandy/Ivy. Código experimental coreboot lê OC bins em 0x194[19:17], verifica capacidade de turbo e escreve a tabela 0x1AD.[19] | O relato com leitura do E3-1230v2 identifica tabela 37/37/36/35 e ausência do recurso presente em determinados Core i5/i7.[1] | Não transportar o significado desses bits de família antiga ao Broadwell-EP sem documentação específica. A evidência do E3v2 não comprova todos os E3v1. |
| E3 v3: MCE / Enhanced Turbo | Igualar os limites por número de núcleos ativos ao turbo máximo do SKU; não multiplicador arbitrário. Família de controles de turbo 0x1AD/0xCE; sequência exata do BIOS citado não publicada. | Relato E3-1230v3 + MSI Z87-G45: 3,7 GHz em todos os núcleos com BIOS antigo; BIOS 1.4/microcode 0x9 deixou de permitir. Evidência disponível apenas no texto indexado, não reabri o corpo.[7] | Analogia de conceito, não de implementação. No 06_4F, há tabelas maiores e semáforo próprio; a documentação condiciona overrides superiores.[8] |
| E3 v4: alegado MCE Broadwell | Não encontrei demonstração primária de turbo máximo sustentado em todos os núcleos. | Validação E3-1285v4 mostra 36 × 102,12 MHz, microcode 0x22, ASUS Z97; isso documenta BCLK leve, não unlock de multiplicador nem MCE.[14] | E3 Broadwell dessa validação é modelo 0x47; o alvo é 0x4F. Nome Broadwell e sufixo v4 não demonstram mesma vulnerabilidade. |
| E3 v5: ASRock non-K BCLK | Alterar referência de clock, mantendo multiplicador limitado. Manual documenta BCLK, slew rate, PLL ORT, divider e FCLK; não fornece endereço de um MSR universal de unlock.[9] | Fatal1ty E3V5 Performance Gaming/OC, C232, BIOS compatível. Teste E3-1230v5: BCLK 120 MHz, +50 mV, 4078 MHz, memória ajustada, opções de economia desabilitadas.[3] | Não é alternativa de escrita em 0x1AD. Investigar clock generator/distribuição da X99-P4 seria pesquisa separada; nenhum resultado prova faixa semelhante nela. |
| Supermicro: non-K Skylake | O teste SuperJet/C7H170-M oferece BCLK 100–145 MHz, passos de 5 MHz, ajustes de tensão e memória.[22] | CPU testada é Core i3-6100, não Xeon. Manual C7C232-CB-ML suporta E3v5 e expõe OverClocking Feature, mas menu não prova sucesso com Xeon.[13] | Não confundir suporte de CPU, existência de menu e overclock medido. Sem transplante direto de BIOS ou registradores. |
| Suposto multiplier unlock via microcode/AMIBCP/ME | Expor opções ou trocar firmware não demonstra aceitação efetiva de multiplicador acima do SKU. | Tópico Xeon 1230v5/MSI Krait contém pedido de unlock, tentativas e relatos conflitantes de BCLK; não há fechamento com multiplicador desbloqueado validado.[10] | Não é receita funcional para adaptar ao 406F1. |

## Evidência verificável

- E3v2, unclewebb, post 15: “If you see the number 9 in that register, that shows the CPU supports up to +4 bins of multiplier overclocking.” O autor diferencia esse caso do Xeon lido; não adoto a alegação de impossibilidade universal do fórum.[1]
- Coreboot: `const uint8_t oc_bins = (flex_ratio.lo >> 17) & 0x7;`. O patch cita Sandy Bridge BIOS Writer’s Guide 504790 rev.1.6.0. É proposta Gerrit 42547, patchset 5, status NEW, não código integrado nem prova de unlock E3.[19]
- E3v3: “Und so läuft mein Xeon dauerhaft mit 3.7 GHz auf allen Kernen”. Relato indexado atribui a mudança ao “CPU Microcode Update auf 0x9”; associação relatada, não causalidade isolada em experimento nosso.[7]
- ASRock, manual pp.50–51: “The CPU speed is determined by the CPU Ratio multiplied with the BCLK.”[9]
- Teste ASRock: “With BCLK set to 120 MHz (up 20% from spec) and adding 50 mV to the processor, we successfully set a stable 4078 MHz clock with all power saving options disabled through the UEFI.”[3]
- Supermicro, manual p.65: “Use this feature to enable or disable processor and memory overclocking.” Confirma opção de firmware, não sua eficácia com qualquer SKU.[13]
- Broadwell-EP, SDM 071 tabela 2-38 p.2-262: 0x1AC, bit 63, seleciona override; p.2-264: “An override configuration lower than the factory-set configuration is always supported.” A frase seguinte condiciona overrides superiores ao processador e plataforma.[8]

## Leitura do experimento fornecido

Os resultados 30x → 2999–3000 MHz e 38x → faixa original mostram que o caminho de override respondeu ao controle inferior, mas não produziu o aumento pretendido. Isso é compatível com a ressalva do SDM; não prova fusível específico nem impossibilidade universal.[8]

Importante: um worker com todos os campos em 38x não equivale a ensaio multicore com todos os campos no turbo máximo de fábrica, 35x. Não declarar MCE 35x definitivamente refutado por esse ensaio. Tampouco existe, nas fontes encontradas, comprovação de que ele funcionaria nesse CPU.

Nenhum hardware foi acessado ou alterado nesta pesquisa. Os dados do host são contexto fornecido, não novas medições. Fontes/evidências temporárias foram salvas somente em /tmp. Não alterei arquivos do workspace principal. Limitações: E3v3 permanece relato indexado, E3v4 sem MCE sustentado demonstrado; nenhuma fonte oferece receita comprovada para 406F1.

## Sources

[1] https://www.overclock.net/threads/xeon-e3-1230v2-3-7ghz.1400267
[3] https://www.tomshardware.com/reviews/asrock-fatal1ty-xeon-e3v5-performance-gaming-oc-atx-motherboard,4914-2.html
[7] https://extreme.pcgameshardware.de/threads/xeon-e3-1230-v3-msi-z87-g45-gaming.318007/page-2
[8] https://kib.kiev.ua/x86docs/Intel/SDMs/335592-071.pdf
[9] https://download.asrock.com/Manual/Fatal1ty%20E3V5%20Performance%20GamingOC.pdf
[10] https://winraid.level1techs.com/t/xeon-1230v5-msi-e3-krait-gaming-v5-help-please/33606
[13] https://www.supermicro.com/manuals/motherboard/C232/MNL-1906.pdf
[14] https://valid.x86.fr/j96l56
[19] https://review.coreboot.org/changes/42547/revisions/5/files/src%2Fcpu%2Fintel%2Fmodel_206ax%2Fmodel_206ax_init.c/content
[22] https://oc.jagatreview.com/2015/12/hands-on-review-overclocking-bclk-core-i3-6100-on-supermicro-c7h170-m/3
