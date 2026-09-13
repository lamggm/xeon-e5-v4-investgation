# Leitura SPI do HM55: auditoria de segurança do flashrom

## Decisão imediata

**Não executar `flashrom -p internal -r ...` em modo automático como se fosse uma operação sem escritas.** Também não basta acrescentar `--ifd -i bios`: o preparo genérico da leitura pode chamar o desbloqueio do chip e escrever seu registrador de status. Isso é diferente de apagar/programar o conteúdo principal, mas viola uma exigência de nenhuma escrita no chip.[4][6]

**Candidato preferido, condicionado à autorização dos efeitos no controlador:** `-p internal:ich_spi_mode=hwseq -c "Opaque flash chip"`, primeiro somente probe, depois leitura. No HM55, o caminho auditado usa leitura por hardware, não identifica o chip via RDID, não instala desbloqueio genérico na definição opaca e não precisa emitir program/erase/WRSR para ler. Isso evita a mutação do chip feita pelo caminho genérico, mas **não evita escritas PCI/MMIO/Super I/O, tentativas de retirar proteções e restauração incompleta de estado volátil**.[3][4][5]

**Se a exigência for zero escrita em qualquer registrador do host, ou nenhuma tentativa de mudar proteções, o `internal` oficial está bloqueado. Não existe uma opção `readonly`/`no-unlock` implementada nesses caminhos que resolva isso.** Parâmetros inventados são rejeitados apenas depois da inicialização, portanto não devem ser experimentados no hardware como teste de sintaxe.[2][3][4]

Nada foi executado contra hardware nesta auditoria; nenhum backup foi produzido. Não instalei ferramentas, não alterei módulos, não fiz commit. Os comandos abaixo são procedimentos futuros, não resultados de execução.

## Alvo e proveniência

Identidade fornecida pelo agente principal, não relida aqui: desktop, LPC Intel HM55 `8086:3b09 rev06`; DMI `X99-P4 V8.2`; BIOS `AMI5.11 2025-02-19`; Xeon E5-2690v4, CPUID `406F1`. Atualização do principal: pacote oficial Arch `flashrom 1.8.0-1` em instalação, DMI ROM 8 MiB, nenhum MTD/SPI exposto e kernel lockdown `none`. O log informa microcode atualizado cedo de `0xb000038` para `0xb000040`; isso não determina permissões SPI nem justifica qualquer alteração de microcode.

Fonte principal fixada: **flashrom v1.8.0**, commit **`90b6b4376c7480a223e7bb5642e7116315ac6d09`**, data do commit `2026-08-27T03:02:36Z`. Consultado também HEAD upstream **`399bffcb7d0dc3de96223163e3477f1137df319f`**, data `2026-09-11T12:53:37Z`, obtido de `git ls-remote https://github.com/flashrom/flashrom.git HEAD refs/heads/main`.

A comparação Git real mostrou conteúdo idêntico entre v1.8.0 e esse HEAD em `chipset_enable.c`, `ichspi.c`, `programmers/internal.c`, `flashrom.c`, `flashchips.c`, `pcidev.c`, `ich_descriptors.c`, `spi25_statusreg.c`, `libflashrom.c` e `include/flash.h`. As diferenças inspecionadas em `cli_classic.c` são mensagens do force-probe; em `hwaccess_physmap.c`, tratamento do mapeamento OS X; em `it87spi.c`, timeout de page-program. Não mudam as conclusões da leitura HM55/Linux. O manual difere fora da seção Intel relevante. As referências abaixo apontam ao commit **v1.8.0**, não a `main` mutável. A correspondência do binário Arch com upstream/patches ainda é responsabilidade do principal.

A tabela contém exatamente, em `chipset_enable.c:2064`:[1]

```c
{0x8086, 0x3b09, B_FS,   DEP, "Intel", "HM55",                     enable_flash_pch5},
```

O alinhamento horizontal foi reduzido acima; os tokens são os da fonte. **`DEP` não significa deprecated:** `include/flash.h:192` define `/* Support depends on configuration (e.g. Intel flash descriptor) */`. O suporte é condicionado à configuração, não prova da segurança específica desta placa; a tabela não faz discriminação por `rev06`.[1][14]

## O que probe e read realmente fazem

O manual chama a ausência de operação de “probe-only”, mas `programmer_init()` é chamado antes do probe; `-r`, `--ifd`, `-i bios` e `-c` não suprimem o enable do chipset.[11][12]

| Etapa no caminho HM55 | Efeito e condicionante | Restauração |
|---|---|---|
| `internal_init`, `programmers/internal.c:162–169,171–257` | Tenta MTD primeiro; sem ele inicializa PCI, permissões de I/O, DMI, probe Super I/O, chipset e board-enables. Isso não é mera leitura de arquivo. | Diversos handlers; não há uma transação atômica global.[2] |
| `enable_flash_pch5` → `enable_flash_ich_spi` → `enable_flash_ich_fwh` | Mapeia RCBA e SPIBAR; HM55 usa geração `CHIPSET_5_SERIES_IBEX_PEAK`, BIOS_CNTL em PCI `0xdc`, SPIBAR em RCBA + `0x3800`. O caminho de enable ocorre mesmo para SPI/read. | Mapeamentos registrados para cleanup.[1] |
| BIOS_CNTL, `chipset_enable.c:306–364` | Calcula valor tentando limpar bit5, setar BIOSWE bit0 e limpar BLE bit1; escreve via `rpci_write_byte` se diferente. O código chama limpar BLE de “futile”. Pode falhar e avisar. Não assumir que bit5 tem exatamente o significado de gerações posteriores: a fonte explica a tentativa inclusive em gerações com diferenças/reservas. | Byte antigo registrado para tentativa de reposição no shutdown; **não** há readback de restauração nessa função.[1][7] |
| FWH decode, `chipset_enable.c:378–550` | Sem `fwh_idsel`, apenas lê as configurações FWH nesse caminho. Com esse parâmetro escreveria mapeamentos; não fornecê-lo. | Escritas opcionais usam wrappers de undo.[1] |
| PREOP/OPTYPE/OPMENU, `ichspi.c:792–819,2219` | Se FLOCKDN estiver livre, programa a tabela de opcodes **mesmo quando foi solicitado hwseq**, pois `ich_init_opcodes()` vem antes da escolha final. Se bloqueado, lê a tabela existente. Ter opcodes de escrita na tabela não significa emiti-los ao chip. | Originais guardados por `rmmio_val*` na primeira programação, para shutdown.[3][8] |
| PR0–PR4, `ichspi.c:2000–2020,2271–2283` | Se FLOCKDN não estiver setado, tenta remover bits de proteção de leitura **e escrita** com `ich9_set_pr(...,0,0)`. Se já livres, não escreve. | `rmmio_writel` registra original; restauração tentada no shutdown.[3][8] |
| BBAR, `ichspi.c:695–730,2339–2343` | Com descriptor válido no HM55, chama `ich_set_bbar(0,...)`; escreve o campo de base, preservando bits fora da máscara. Não há teste de igualdade para evitar essa escrita. | `rmmio_writel`, tentativa no shutdown.[3][8] |
| FDOC/FDOD, `ich_descriptors.c:1336–1370` | Ler o descriptor mapeado usa **escrita do seletor FDOC**, seguida de leitura FDOD. Não é escrita do descriptor armazenado na flash. | Escrita MMIO direta, sem registro de undo nessa função.[9] |
| SSFS/HSFS, FADDR, HSFC, `ichspi.c:1295–1418,1707–1737,2299–2305` | Limpa flags W1C; probe hwseq escreve endereço para consultar geometria de erase, **sem executar erase**. Read escreve endereço, tamanho, FCYCLE=READ e FGO; lê dados de FDATA. | Estado de transação/flags não é integralmente restaurado; limpar histórico W1C não é reversível por replay.[3] |
| ITE Super I/O, `internal.c:245–247`, `it87spi.c:319–435` | Inicialização continua antes do filtro do chip. Se um ITE aplicável tiver tradução LPC→SPI ativa, pode habilitar escrita LPC no reg `0x24` por `sio_write`, mesmo sem opção force. Entrar/sair do modo de configuração também usa OUTB. | Nesse caminho não há undo do reg `0x24`; o shutdown ITE apenas libera memória. Modelo Super I/O desta placa não foi estabelecido nesta tarefa.[2][13] |

Portanto, “temporário” descreve apenas parte dos ajustes. Também não confundir `lockdown none` do Linux com HSFS.FLOCKDN, BIOS Lock, PR ou permissões IFD — o primeiro não fornece os valores dos demais.[1][3]

### Armadilha do modo automático e vantagem limitada de hwseq

O manual aceita `ich_spi_mode=auto|swseq|hwseq`; no HM55 o auto normalmente começa em swseq e pode escolher hwseq quando há múltiplos chips ou opcodes faltantes em configuração bloqueada. A escolha explícita evita essa variação. Hwseq solicitado sem descriptor válido **aborta**, mas a inicialização já pode ter feito ajustes antes de descobrir isso.[3][12]

Trechos literais decisivos de `flashrom.c:1988–1998` e `spi25_statusreg.c:337–338`:[4][6]

```c
 * Given the existence of read locks, we want to unlock for read,
 * erase, write, and verify.
```

```c
blockprotect_func_t *bp_func = lookup_blockprotect_func_ptr(flash->chip);
if (ret && bp_func)
	bp_func(flash);
```

```c
/* Global unprotect. Make sure to mask the register lock bit as well. */
result = spi_write_register(flash, STATUS1, status & ~(bp_mask | lock_mask) & unprotect_mask);
```

A implementação WP mais nova evita seu próprio unlock para read/verify, mas o fallback acima permanece. A reposição de status é registrada por `register_chip_restore()` e executada em `finalize_flash_access()`: **escrever e depois restaurar status continua sendo escrita no chip**, eventualmente não volátil conforme o chip. Não podemos aprovar o caminho genérico sem identificar e auditar seu modelo.[4][6]

Já a entrada `"Opaque flash chip"` em `flashchips.c:89–109` tem `BUS_PROG`, probe/read/write opacos, mas **nenhum `.unlock` nem feature de 4-byte addressing**. No HM55, `ich_hwseq_get_flash_id()` retorna no teste que exige controlador PCH100 para RDID (`ichspi.c:1562–1565`), portanto não substitui esses campos por propriedades de um chip identificado. O probe calcula densidade dos componentes do descriptor; não apaga nada.[3][5]

`-c "Opaque flash chip"` é um **filtro de nome**, não force: `probe_flash()` descarta nomes e buses incompatíveis (`flashrom.c:1261–1266`). Assim evita também sondar definições LPC/FWH/SPI genéricas depois do enable. Não evita o próprio Super I/O/board-enable que ocorreu antes.[2][4]

O read opaco chama explicitamente:[3]

```c
if (ich_exec_sync_hwseq_xfer(flash, HSFC_CYCLE_READ, addr, block_len, ich_generation,
	hwseq_data->addr_mask))
	return 1;
```

**Conclusão delimitada:** nesse caminho HM55 opaco auditado, não há chamada necessária a erase/program/status-write/descriptor-write para o probe e leitura. Isso não é uma trava de hardware contra gravação, nem garantia contra bugs, callbacks de placa não identificados ou escritas independentes do firmware/ME durante a operação. O programa continua contendo funções de gravação e tenta habilitar escrita no controlador.[1][2][3]

## Quando ocorre rollback e o que ele não garante

`rpci_write_*` e `rmmio_write*` leem o valor antigo antes da escrita e registram callbacks. `programmer_shutdown()` percorre-os em ordem inversa. A finalização do acesso ao chip é separada do shutdown do programador.[4][7][8]

A CLI chega ao shutdown tanto depois da leitura normal quanto por vários caminhos de erro de inicialização/probe.[11]

Não há garantia contra SIGKILL, crash, travamento, perda de energia ou término por sinal fora do fluxo de cleanup. A busca no código C não encontrou handlers `signal()`/`sigaction()` que transformem Ctrl-C/timeout em rollback confiável. **Não usar `timeout`, matar o processo nem prometer que Ctrl-C restaura tudo.** Mesmo no encerramento normal, callbacks PCI/MMIO aqui não confirmam readback; a CLI chama `flashrom_programmer_shutdown(NULL)` sem incorporar seu retorno ao resultado. Logo exit code zero e mensagens “Restoring…” não provam restauração completa.[7][8][11]

Uma confirmação rigorosa de BIOS_CNTL/PR/OPMENU/BBAR antes/depois exigiria medição adicional, separadamente autorizada e revisada pelo principal. Reexecutar o próprio probe para “verificar restauração” repetiria as mutações. Não entregar comandos `setpci`, `/dev/mem` ou replay bruto como reparo automático.

## CLI suportada: somente após confirmação

Pré-condição operacional: diretório novo de backup, privado, sem arquivos com os nomes abaixo; espaço livre; console estável e janela sem suspensão/desligamento/update de firmware. O manual informa que `-r` sobrescreve arquivo existente. Os nomes de saída são relativos a esse diretório; não executar em `sources/`.[12]

Checagem da ferramenta, **sem programador e sem acesso SPI**, pelo principal após terminar sua instalação:

```sh
flashrom --version
flashrom --help
```

Verificar que é o pacote esperado `1.8.0-1`, com programador internal disponível e sem patches que mudem os caminhos auditados. Instalar o pacote não autoriza executar o programador.

### 1. Um único probe delimitado, depois parar para ler o log

```sh
sudo flashrom -p internal:ich_spi_mode=hwseq -c "Opaque flash chip" -V -o hm55-probe.log
```

A ausência de `-r/-w/-E` seleciona probe; `-V` e `-o` são opções oficiais de log. **Já requer autorização para os ajustes de controlador/Super I/O descritos acima**; não é descoberta passiva.[11][12]

Revisar antes da próxima invocação: chipset `8086:3b09/HM55`, boot SPI, descriptor válido, densidades/componentes coerentes, único alvo opaco, FRAP/BRRA/BRWA, FREGs e PR, quaisquer falhas de enable/BBAR/restauração, Super I/O/board-enable inesperado e caminho MTD inesperado. Não transformar automaticamente avisos ou falha de detecção em flags force.

### 2A. Leitura completa, somente se todas as faixas forem legíveis

```sh
sudo flashrom -p internal:ich_spi_mode=hwseq -c "Opaque flash chip" -V -o hm55-read-a.log -r full-spi-a.rom
```

Sem layout, a intenção é ler todo o espaço flash lógico reportado, inclusive descriptor/BIOS/ME/GbE/PD quando presentes, não apenas a BIOS. Hwseq pode combinar dois componentes físicos. A quantidade informada por DMI (8 MiB) é pista, não substitui densidade do descriptor e confirmação da topologia real.[3][12]

Depois de revisar sucesso, tamanho e log, uma segunda leitura independente para outro arquivo:

```sh
sudo flashrom -p internal:ich_spi_mode=hwseq -c "Opaque flash chip" -V -o hm55-read-b.log -r full-spi-b.rom
cmp -- full-spi-a.rom full-spi-b.rom
sha256sum -- full-spi-a.rom full-spi-b.rom
stat --format='%n %s bytes' full-spi-a.rom full-spi-b.rom
```

Exigir exit code zero em **cada** leitura; não deixar o retorno de `stat` mascarar falha anterior. Comparação/hash/tamanho só acessam arquivos. Validar offline descriptor, limites das regiões, conteúdo UEFI e ausência de erros/substituição artificial de dados; guardar os logs e copiar o backup validado para outro dispositivo/local seguro. Divergência pode ser leitura defeituosa ou mutação concorrente de NVRAM/ME: investigar offsets, não votar bytes nem inventar uma imagem “corrigida”.

### 2B. BIOS-only, alternativa explicitamente parcial

Se o log mostrar ME ou outras regiões não legíveis, mas descriptor e BIOS legíveis, não tentar destravar. Esta sintaxe oficial grava **arquivo do tamanho da região BIOS**:[10][12]

```sh
sudo flashrom -p internal:ich_spi_mode=hwseq -c "Opaque flash chip" -V -o hm55-bios-a.log --ifd -i bios:bios-region-a.rom -r
```

Para repetição, trocar apenas nomes de log/arquivo por `hm55-bios-b.log` e `bios-region-b.rom`; comparar offline. `--ifd` lê os primeiros `0x1000` bytes da flash e extrai layout (`libflashrom.c:517–575`); **não grava o IFD**. Porém exige que o descriptor seja legível, independentemente da disponibilidade de sua cópia mapeada FDOC/FDOD.[9][10]

A forma também suportada `--ifd -i bios -r bios-only-padded.rom` produz imagem de tamanho da ROM com conteúdo parcial, não um backup completo. Preferir `-i bios:arquivo -r` para não confundir tamanho com cobertura. O aviso do manual “update the IFD ... first” refere-se a mudar layout; **não é necessário nem permitido modificar IFD para usá-lo em leitura**.[12]

Se o descriptor não puder ser lido, parar: não adivinhar offsets, tamanho ou layout. Um layout manual só pode ser etapa separada após comprovar os limites por evidência confiável. Não relaxar o hwseq para auto/swseq como fallback.

## Permissões, cobertura e proibições

- No HM55, o código lê FRAP e usa BRRA/BRWA para acesso do host, além de FREG e PR. Ter somente bloqueio de **escrita** não impede necessariamente leitura; haver proteção de **leitura** impede a região. Não assumir que todo ME está legível, nem que “SMM protection enabled” por si só exige desbloqueio para ler.[3][15]
- Podem existir buracos fora das regiões válidas que falhem em descriptor mode. Leitura full com erro não é backup válido, mesmo que o arquivo tenha tamanho plausível. Não usar preenchimento de erros, force ou votação para chamá-la completa.[15]
- “SPI completa” aqui significa array de endereços exposto pelo controlador, não OTP/security registers, IDs únicos, EC separado nem um segundo chip de recuperação atrás de um seletor DualBIOS. O manual alerta para limites de clonagem de OTP/IDs; hwseq não identifica fisicamente o chip HM55.[3][12]
- **Proibidos nesta etapa:** `-w/--write`, `-E/--erase`, operações WP modificadoras (`--wp-enable`, `--wp-disable`, `--wp-range`, `--wp-region`), RPMC mutador, force, `boardenable=force`, `boardmismatch=force`, overrides de laptop/mainboard, `fwh_idsel`, `dualbiosindex`, troca de porta, alteração de descriptor/straps, HMRFPO/ME disable, escrita em PCI/SPI/MSR, troca de driver/módulo, unbind, mudanças de boot/kernel/reboot. Não acrescentar `--noverify`/`--noverify-all`: não são proteções contra escrita.[12]
- Não importar instruções MTD da documentação para esta máquina. O `internal` atual pode preferir MTD se aparecer; o manual avisa que ali recursos de descriptor/PR/WP ficam indisponíveis. Se isso acontecer, interromper a decisão e auditar essa rota; nenhum unbind ou module-load foi autorizado.[2][12]

## Laptop/EC e confirmação exigida

A classificação de laptop usa DMI/chassis, não simplesmente o nome HM55. Na versão atual, a checagem restringe buses legados quando incerta, mas SPI/opaque são sondados mesmo assim; boot SPI pode suprimir o aviso. O manual e `internal.c` dizem expressamente que **read e probe podem irritar EC**, causando falha de ventoinha e desligamento. Desktop verificado reduz a suspeita, mas ausência de aviso não comprova isolamento do EC nem segurança do Super I/O.[1][2][12]

Antes do probe, o principal deve obter uma confirmação nesta linha:

> Autorizo um probe e, após revisão do log, leitura hwseq opaca neste HM55, sem comandos de gravação/apagamento/status-write/descriptor-write ao chip. Aceito que flashrom oficial tente alterar BIOS_CNTL, PR, BBAR, tabelas de opcodes e use I/O de Super I/O; parte disso tem apenas tentativa de restauração no encerramento normal e parte não tem rollback completo. Nenhum force, módulo, unbind, reboot ou mudança de firmware está autorizado.

Se o usuário não aceitar essas mutações, **bloqueio exato: não há CLI internal oficial que cumpra o escopo**. Uma leitura externa offline pode evitar mudanças nos registradores do host, mas requer tarefa separada: identificar fisicamente cada chip, tensão e pinagem, isolar alimentação/evitar back-power, escolher programador e auditar seu probe/unlock. Só escrever `-r` em um programador externo também não elimina automaticamente o unlock genérico.[4][6]

Ainda faltam, portanto: confirmação dos efeitos, proveniência efetiva do binário Arch, comportamento de Super I/O/board-enable, descriptor/densidades/permissões reais e leituras validadas. Nenhuma recuperação por escrita está autorizada por este documento.

## Sources

[1] https://github.com/flashrom/flashrom/blob/90b6b4376c7480a223e7bb5642e7116315ac6d09/chipset_enable.c — flashrom v1.8.0 — chipset_enable.c
[2] https://github.com/flashrom/flashrom/blob/90b6b4376c7480a223e7bb5642e7116315ac6d09/programmers/internal.c — flashrom v1.8.0 — programmers/internal.c
[3] https://github.com/flashrom/flashrom/blob/90b6b4376c7480a223e7bb5642e7116315ac6d09/ichspi.c — flashrom v1.8.0 — ichspi.c
[4] https://github.com/flashrom/flashrom/blob/90b6b4376c7480a223e7bb5642e7116315ac6d09/flashrom.c — flashrom v1.8.0 — flashrom.c
[5] https://github.com/flashrom/flashrom/blob/90b6b4376c7480a223e7bb5642e7116315ac6d09/flashchips.c — flashrom v1.8.0 — flashchips.c
[6] https://github.com/flashrom/flashrom/blob/90b6b4376c7480a223e7bb5642e7116315ac6d09/spi25_statusreg.c — flashrom v1.8.0 — spi25_statusreg.c
[7] https://github.com/flashrom/flashrom/blob/90b6b4376c7480a223e7bb5642e7116315ac6d09/pcidev.c — flashrom v1.8.0 — pcidev.c
[8] https://github.com/flashrom/flashrom/blob/90b6b4376c7480a223e7bb5642e7116315ac6d09/hwaccess_physmap.c — flashrom v1.8.0 — hwaccess_physmap.c
[9] https://github.com/flashrom/flashrom/blob/90b6b4376c7480a223e7bb5642e7116315ac6d09/ich_descriptors.c — flashrom v1.8.0 — ich_descriptors.c
[10] https://github.com/flashrom/flashrom/blob/90b6b4376c7480a223e7bb5642e7116315ac6d09/libflashrom.c — flashrom v1.8.0 — libflashrom.c
[11] https://github.com/flashrom/flashrom/blob/90b6b4376c7480a223e7bb5642e7116315ac6d09/cli_classic.c — flashrom v1.8.0 — cli_classic.c
[12] https://github.com/flashrom/flashrom/blob/90b6b4376c7480a223e7bb5642e7116315ac6d09/doc/classic_cli_manpage.rst — flashrom v1.8.0 — doc/classic_cli_manpage.rst
[13] https://github.com/flashrom/flashrom/blob/90b6b4376c7480a223e7bb5642e7116315ac6d09/programmers/it87spi.c — flashrom v1.8.0 — programmers/it87spi.c
[14] https://github.com/flashrom/flashrom/blob/90b6b4376c7480a223e7bb5642e7116315ac6d09/include/flash.h — flashrom v1.8.0 — include/flash.h
[15] https://github.com/flashrom/flashrom/blob/90b6b4376c7480a223e7bb5642e7116315ac6d09/doc/user_docs/misc_intel.rst — flashrom v1.8.0 — doc/user_docs/misc_intel.rst
