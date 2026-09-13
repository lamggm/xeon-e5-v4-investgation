# Inventário read-only da preparação

## Execução real

- `python3 -B scripts/checks_inventory.py`: testes offline do coletor; RED e GREEN preservados nesta pasta.
- `python3 -B scripts/collect_inventory.py`: somente leitura de uma allowlist proc/sys; resultado em `host-public.json`.
- `nvidia-smi --query-gpu=name,pci.bus_id,driver_version,memory.total,temperature.gpu,utilization.gpu,pcie.link.gen.gpucurrent,pcie.link.gen.max,pcie.link.gen.gpumax,pcie.link.gen.hostmax,pcie.link.width.current,pcie.link.width.max --format=csv`: resultado real em `nvidia-readonly.csv`.
- Leitura de atributos PCI sysfs e `lspci -nn -s 00:1f.0` / `00:1f.3`: `pci-readonly.json`.
- Tamanho/SHA-256 dos dois backups locais existentes: `backup-scope.json`. Nenhum byte de firmware foi publicado.

Uma consulta inicial NVIDIA usou campos `pci.link.*` e foi rejeitada. O `--help-query-gpu` instalado foi consultado; a coleta válida usa `pcie.link.*`. Não houve ajuste de GPU.

## Conclusões delimitadas

- E5-2690 v4, CPUs0–27 online, microcódigo `0xb000038` e parâmetro `dis_ucode_ldr` ainda ativo. Nenhum reboot/boot editado nesta etapa.
- DMI X99-P4 V8.2 e PCI HM55; não identificam fisicamente o PLL nem confirmam a designação comercial ZSUS.
- RTX 5060, driver 610.57.04; snapshot sem benchmark mostra link x8, que reduziu velocidade em idle. A leitura armazenada registra Gen1 corrente e Gen3 máximo da combinação. Isso não é um teste sob carga nem prova de gargalo.
- NVIDIA e sysfs reportam largura máxima 16, enquanto a conexão corrente é 8. Esses campos ficam preservados como observações, não convertidos em prova de número de pistas físicas do produto ou necessidade de mudar slot.
- Clocksource TSC. MONOTONIC/RAW não foram demonstrados independentes do domínio de BCLK; nenhum clocksource foi alterado.
- `perf` não foi encontrado no PATH durante o inventário; turbostat, MangoHud e gamescope estavam disponíveis. Não houve instalação, permissões perf alteradas ou benchmark de jogo.
- Dois backups BIOS idênticos de 8 MiB continuam parciais; não há nova prova de recuperação SPI integral.

O coletor omite cmdline bruto, boot UUID, hostname e números de série. Campos indisponíveis ficam explícitos, nunca convertidos em zero. A coleta não demonstra stock de todos os MSRs, estabilidade, autorização ou prontidão BCLK.
