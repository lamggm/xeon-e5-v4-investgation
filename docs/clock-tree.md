# Identificação física e árvore de clocks — BLOCKED

## Evidência disponível

O inventário read-only desta preparação confirma DMI `X99-P4 V8.2`, LPC HM55 `8086:3b09` e SMBus `8086:3b30`. DMI e nome de anúncio não identificam o PCB real. A menção a ZSUS X99-8D4 no plano continua uma informação a corroborar por serigrafia/foto.

| Nó/domínio | Evidência | Estado |
|---|---|---|
| CPU | E5-2690 v4; datasheet Intel citado na pesquisa anterior | Identificado; referência nominal não é BCLK físico medido |
| PCH | PCI ID HM55 observado | Identificado; alimentação dos clocks não mapeada |
| GPU | RTX 5060 `10de:2d05`, link corrente x8 | Identificada; referência física não mapeada |
| PLL local | Nenhuma inscrição da placa real disponível | **Desconhecido** |
| CPU BCLK0/BCLK1 | Nenhuma netlist/medição da revisão real | **Desconhecido** |
| SRC/PEG/DMI/SATA | Nenhuma correlação saída→destino da revisão real | **Desconhecido** |
| Chip SPI, tensão e isolamento | Nenhuma identificação física validada nesta preparação | **Desconhecido** |

ICS `932SQ420DGLF` é uma pista de OUTRA placa. Seu domínio compartilhado CPU/SRC/PCI é um motivo para investigar acoplamento, não para selecionar esse chip numa ferramenta. Não há endereço de PLL, registro ou valor de BCLK autorizado neste documento.

## Próxima evidência necessária

Em janela coordenada, depois de encerrar os testes de software e sem desligar serviços por iniciativa do agente:

1. Foto geral da placa real mostrando serigrafia e revisão do PCB.
2. Macro nítida da área junto à bateria, com inscrição completa do CI comprido, cristal, referência no PCB e orientação/pino 1.
3. Macro do chip SPI para identificar modelo, capacidade e tensão pelo datasheet.
4. Se o CI relevante estiver em outra área, fotos que permitam correlacionar o close com a placa inteira.

Para fotografar internamente, desligar corretamente e remover alimentação da tomada. Não remover dissipador, dessoldar, energizar pinos ou medir continuidade com a placa energizada. O envio de fotos não exige compartilhar números de série; armazenar originais em `private/board-photos/`, fora do Git.

Mesmo com a inscrição do PLL, falta confirmar quais saídas chegam a CPU e I/O: esquema/boardview da revisão exata, ou mapeamento desenergizado tecnicamente adequado. Nenhum teste BCLK enquanto a rota for desconhecida.

## Não usar como descoberta

Não executar i2cdetect/i2cdump, setfsb genérico, setters/getters ICC/EFI ou flashrom interno. As auditorias existentes mostram inicialização ICC com comandos de configuração e efeitos em hardware; um nome GET não garante passividade.

Referências: [identificação anterior](../sources/pll-firmware-identification.md), [auditoria ICC](../sources/icc-deep-audit.md), [inventário PCI](../runs/bclk-preparation/inventory/pci-readonly.json).
