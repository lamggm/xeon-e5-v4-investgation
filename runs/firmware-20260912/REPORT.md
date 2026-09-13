# Firmware real: rota OC distinta, ainda sem unlock demonstrado

## Resultado

Foi obtida e analisada a **região BIOS real de 8 MiB**, por duas leituras idênticas do mapeamento físico, sem executar o programador interno do flashrom. Foi identificado no firmware um caminho OC diferente da tabela de turbo: `IntelSetup[0x1640] → OcInit → MSR 0x150 / comando 0x11 / domínio 0`. Sua entrada exige `IntelSetup[0x161E] != 0` e resposta válida ao **GET 0x01 / domínio 0 com bit 8 ativo**.

A configuração armazenada mantém `IntelSetup[0x161E]=0`. O menu existe, mas sua referência está sob `SuppressIf` com constante verdadeira. **Isso identifica uma rota e seus gates, não prova que o SKU permita >35×.** Nenhum novo clock, flash, reboot, alteração de NVRAM, tensão, BCLK ou SET mailbox ocorreu nesta análise.

## Aquisição e integridade

- Leituras `/dev/mem`, aberto exclusivamente com `O_RDONLY|O_CLOEXEC`, intervalo `0xFF800000–0xFFFFFFFF`. `/proc/iomem` identifica a janela superior de 16 MiB como reservada/PNP0C02. O mapeamento foi uma hipótese inicialmente, depois correlacionada com a estrutura do firmware de referência.
- Dois arquivos reais de 8.388.608 bytes, idênticos; hashes e método em [mapped-read-metadata.json](mapped-read-metadata.json). O parser encontrou oito assinaturas `_FVH` e decodificou volumes/FFS/PE e NVAR.
- Raw firmware/NVRAM, extrações e ferramentas ficam em `private/`, excluído do Git; diretório de entrada restrito. Não publicar esses binários: podem conter estado privado da máquina.
- `flashrom 1.8.0` foi instalado, mas **nenhum programador de hardware foi invocado**. Seu `-r` não é genericamente passivo: a inicialização altera controles de escrita e certos fluxos removem proteção do chip. Ver [auditoria](../../sources/firmware-read-safety.md).
- `BIOS_CNTL` do HM55 foi lido antes e depois: `0x08`; online permaneceu `0-27`. Não houve escrita de PCI config ou de MSR nesta aquisição.

## Região BIOS não é backup completo da flash

A imagem V8.2/005/2025-02-19 do domínio do fabricante foi baixada separadamente e seu único BIN extraído, **sem executar os EXE/EFI/BAT/NSH do pacote**. O download é HTTP, sem assinatura de fabricante autenticada; constitui referência offline, não autorização para flash.

- BIN de referência: 16.777.216 bytes, SHA-256 `e54037684767151b8af265a7ddd69c3502574bd4983f943b61dafca895ea4c67`.
- Seu descritor define BIOS em `0x800000–0xFFFFFF` (8 MiB), ME em `0x1000–0x7FFFFF`, descritor em `0–0xFFF`.
- O dump real foi comparado ao intervalo BIOS dessa referência. **Todas as diferenças ficam no primeiro volume NVAR de 256 KiB**: 179.624 bytes diferentes, entre `0x1AF2` e `0x3FFEF`. O restante da região BIOS é byte-idêntico.
- Uma leitura de 4 KiB em `0xFF000000` retornou somente `0xFF`, não um descritor Intel. **Não obtivemos o ME nem o descritor locais.** Não completar artificialmente o dump real com os bytes do fabricante e chamar isso de backup da máquina.
- Evidências: [vendor-comparison.json](vendor-comparison.json), [region-microcode-analysis.json](region-microcode-analysis.json), [pesquisa da referência/PLL](../../sources/pll-firmware-identification.md).

## Microcódigo: duas etapas comprovadas

O log de boot mostra revisão anterior `0x0B000038`, atualizada cedo pelo Linux para `0x0B000040`. O dump contém patch de CPUID `0x406F1`, revisão **`0x0B000038`**, no offset BIOS `0x6A5E20`, com 30.720 bytes e checksum Intel de 32 bits válido.

Portanto, impedir somente a atualização Linux **não** entrega uma CPU sem patch: ainda permanece o microcódigo carregado pelo firmware. Nenhuma alteração de microcódigo foi efetuada.

## IFR e configuração armazenada

O formulário relevante não está no módulo AMI `Setup`, e sim no módulo **`Platform`**, GUID `16D0A23E-C09C-407D-A14A-AD058FDD0CA1`, FormSet `IntelRCSetup`, GUID `EC87D643-EBA4-4BB5-A1E5-3F3E36B20DA9`. VarStore `IntelSetup`, ID 1, tamanho `0x17CB`.

| Campo | Offset em IntelSetup | Registro terminal extraído |
|---|---|---:|
| OverClocking Feature | `0x161E`, u8 | 0 |
| Core Max OC Ratio | `0x1640`, u8 | 0 |
| Core Voltage Mode | `0x1641`, u8 | 0 |
| Core Override Voltage | `0x1642`, u16 | 0 |
| Core Voltage Offset | `0x1644`, u16 | 0 |
| Core Extra Turbo Voltage | `0x1647`, u16 | 0 |
| Filter PLL | `0x161D`, u8 | 0 |
| Adjust PLL | `0x17A0`, u8 | 0 |

O estado foi obtido **seguindo 23 nós da cadeia NVAR**, começando na entrada nomeada/GUID e terminando em `1018 IntelSetup`, DataOnly/Valid. Foram conferidos offsets relativos contra os headers, validade, ausência de ciclo e tamanho final de 6.091 bytes. Não foi escolhido simplesmente o último arquivo com nome parecido, nem um `StdDefaults`. Isso representa configuração persistida no dump, não comprovação de que OcInit executou neste boot. [Dados selecionados](intelsetup-selected-state.json).

No IFR extraído, a referência ao FormId `0x3F0` está sob `SuppressIf Uint64(1)`. O campo de ratio, no FormId `0x3F6`, descreve mailbox `0x150`, comandos `0x10/0x11`. A faixa genérica 0–80 da UI **não é capacidade declarada deste processador**.

## Código real e próximo teste discriminante

[Auditoria OcInit](../../sources/ocinit-static-audit.md): binário PEI de 9.728 bytes, SHA-256 `e2acf6f50a115a4f3855ad4da21f5af8d7481e776d03ffe94f9a1524323b24e4`. O pai conferiu o hash e desassemblou os gates/getter/construtor: [trechos revisados](ocinit-parent-reviewed-disassembly.txt).

1. Há gate adicional de identificação de plataforma via HOB; seu estado ao vivo não foi determinado.
2. `IntelSetup[0x161E]=0` faz o fluxo principal sair.
3. Quando habilitado, consulta **GET 0x01 / domínio 0**, exige transporte/completion bem-sucedidos e testa bit 8 antes dos ramos de programação. O mesmo módulo inclui ramos explícitos para `CPUID.1:EAX >> 4 == 0x406F`.
4. A programação de ratio do domínio 0 usa comando `0x11`, em payload que também inclui tensão/modo/offset. Não há evidência de bypass da capacidade; a CPU pode recusar ou limitar o pedido.
5. A consulta discriminante **GET 0x01 / domínio 0** foi preparada com testes sintéticos, autorizada individualmente pelo usuário e executada no controlador do commit `f3ce224`, com pedido exato `0x8000000100000000`. Houve uma única submissão, sem SET/fallback/replay. Resultado real na seção abaixo.

## Resultado real do GET 0x01 autorizado

- **Completion 0**, resposta `0x0000000000000223`, payload `0x00000223`.
- Byte inferior: **35**; bit 8, o gate testado por OcInit: **0**; bit 9: **1**; bit 10: **0**. Os demais campos permanecem brutos, sem promover bit 9 a suporte comprovado de tensão ou undervolt.
- O journal contém exatamente uma intenção/submissão e uma resposta concluída; processo terminou com exit code 0. Isso é sucesso da consulta, **não sucesso de overclock**.
- Com o microcódigo atual, a resposta mantém fechado o gate que a BIOS exige antes da programação OC. Revelar/habilitar apenas o menu não remove esse segundo gate. Não identifica sozinho fuse versus microcódigo, nem demonstra impossibilidade universal.
- Preflight na CPU2: 44 °C. Leituras independentes posteriores confirmaram `0x194`, `0x1AC`, `0x1AD`, `0x1AE`, `0x610` e `0x19A` idênticos; online `0-27`; BIOS_CNTL `0x08`.
- O kernel registrou a escrita GET em `0x150` como MSR não reconhecido e marcou **CPU_OUT_OF_SPEC**, taint já existente na investigação. Não se tentou apagar esse histórico. O journal da janela não contém MCE ou erro térmico; isso não é teste de estabilidade nem medição de frequência.
- Evidências: [autorização](get01-authorization.json), [journal real](get01-live.jsonl), [preflight](get01-live-preflight.json), [controle posterior](get01-live-after.json), [kernel](get01-kernel-window.jsonl).

### Validação de software

O pai repetiu **25 testes do probe e 80 testes no total**, executando cada uma das nove suítes em seu próprio interpretador. A descoberta conjunta num único processo produziu cinco falhas/cinco erros também reproduzidos no HEAD anterior; `checks_controlled_safety` substitui globalmente `legacy.h`, contaminando os testes antigos subsequentes. As nove execuções isoladas passaram sem falhas. Logs RED/GREEN sintéticos foram preservados sem normalizar espaços de saída; não são dados de hardware. [Resumo isolado](parent-isolated-summary.json).

**Não habilitar o menu inteiro como experimento.** Esse gate pode liberar escritas de tensão, SMBus, uncore, straps e reset. O código também contém uma anomalia em que o construtor de `0x14` cai em `0x15`; não transportar supostos getters indiscriminadamente. A existência de uma função não prova que ela seja segura nem suportada pelo SKU.

## Limite operacional

O PLL físico da placa continua não identificado. Nenhum SMBus scan foi feito. Recuperação externa e backup completo permanecem pendentes; não há autorização decorrente desta análise para flash, boot experimental, alteração de NVRAM, tensão, BCLK ou comandos SET.
