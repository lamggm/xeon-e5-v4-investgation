# Teste de boot: microcódigo do firmware, sem regravar BIOS

## Estado entregue

Entrada adicional instalada em `/boot/grub/custom.cfg`:

**Arch Linux - TESTE Xeon - microcodigo da BIOS (verificar)**

- Seleção **manual**; não foi agendado reboot nem boot automático de teste.
- `Arch Linux` normal continua como padrão, com o menu já configurado para aparecer.
- Única diferença nos argumentos Linux: `dis_ucode_ldr`.
- Mesmo kernel, mesmos argumentos de disco/vídeo e mesmos initrds da entrada normal. Os arquivos de microcódigo NÃO foram apagados nem substituídos.
- Nenhuma alteração de BIOS, NVRAM, tensão, BCLK, MSR ou proteção térmica nesta preparação.
- Nenhum serviço de consulta mailbox, alteração de clocks ou stress foi instalado.

## Antes de testar

1. Salvar o ZIP do BIOS **em outro dispositivo**, não apenas no disco desta máquina.
2. Encerrar/salvar trabalho e coordenar a parada dos builds/serviços antes do reboot. A preparação não interrompeu esses processos.
3. Ter teclado e vídeo locais para selecionar o menu e retornar ao boot normal. Não depender apenas de acesso remoto para o primeiro teste.
4. Não usar este modo como configuração diária: deixar de carregar o microcódigo atual pode retirar correções de segurança e estabilidade.

## Execução e retorno

No próximo reboot coordenado, selecionar manualmente a entrada de TESTE. Não selecionar essa entrada significa continuar no boot normal.

A revisão esperada após esse boot é `0x0b000038`, que foi encontrada na BIOS e no log da etapa anterior à atualização Linux. **É uma hipótese a verificar em todos os CPUs, não resultado já medido.** O kernel ainda não foi inicializado nessa entrada.

Após o boot, conferir `/proc/cmdline`, revisões de microcódigo de todos os CPUs, identidade/topologia e logs antes de qualquer consulta adicional. Se continuar em `0x0b000040`, se houver revisões diferentes entre CPUs ou erro de inicialização, não interpretar como comparação válida nem tentar downgrade ao vivo.

Os probes existentes têm validação rígida para a revisão já ensaiada. Não contornar essa validação para executar GET/SET; uma nova consulta sob outra revisão precisa de validação específica. Esta preparação não autoriza SET de ratio/tensão, remoção de proteções ou flash.

**Retorno previsto:** reiniciar e selecionar `Arch Linux` normal, que segue como padrão. O loader normal e seus arquivos permanecem intactos. Se o teste travar, pode ser necessário reset/desligamento; isso pode perder dados não salvos. Não é uma garantia contra toda falha física ou de boot. Não há motivo neste procedimento para remover a bateria.

Para desfazer permanentemente a entrada, remover/renomear apenas `/boot/grub/custom.cfg` depois de verificar que ainda corresponde ao hash instalado em `installation-verification.json`. Não sobrescrever edições posteriores de terceiros. Não é necessário reinstalar GRUB nem regravar BIOS.

## Backup de BIOS entregue

`/home/lamggm/Downloads/BACKUP_X99-P4_V8.2_BIOS-REGION-PARTIAL_20260912.zip`

Contém a região BIOS original de 8 MiB, instruções, SHA-256 e metadados das duas leituras idênticas. O ZIP passou na verificação de CRC; o BIN extraído dele teve SHA-256 comparado ao original.

**NÃO é backup completo da SPI.** ME e descritor locais não foram obtidos. A referência do fabricante possui 16 MiB, com BIOS nos 8 MiB superiores. Não gravar o BIN de 8 MiB como imagem integral de um chip, nem completar as regiões faltantes com bytes do fabricante e chamá-lo de backup original. O pacote pode conter NVRAM privada: não publicar.

## Validação realizada

- `grub-script-check` aceitou a configuração normal, a entrada nova, uma composição estática de ambas e o arquivo efetivamente instalado.
- Comparação por tokens confirmou que a linha `linux` só ganhou `dis_ucode_ldr` e a linha `initrd` permaneceu igual.
- Hashes antes/depois confirmaram intactos: `grub.cfg`, `/etc/default/grub`, `40_custom`, `grubenv`, kernel, imagem de microcódigo e initramfs.
- Não havia `next_entry` não vazio; `GRUB_DEFAULT=0` e nenhum agendamento foram alterados.
- Cópias originais das configurações ficam em `private/boot-preparation/originals/`; kernel/initrds tiveram hashes preservados, não cópias extras.
- **Validação estática não é prova de boot bem-sucedido. O comparativo de microcódigo ainda não foi executado.**

## Fonte do parâmetro

Documentação Linux: <https://docs.kernel.org/admin-guide/kernel-parameters.html> — `dis_ucode_ldr`: disable the microcode loader.

Código da versão base do kernel instalado: <https://raw.githubusercontent.com/torvalds/linux/v7.2/arch/x86/kernel/cpu/microcode/core.c>. A opção compatível `dis_ucode_ldr` é analisada antes de `load_ucode_bsp()` tentar carregar o patch. SHA-256 do arquivo consultado: `c31115445fd010b76250a3279af78a9bb21c6d0c8759151991ffb0459fad7795`.
