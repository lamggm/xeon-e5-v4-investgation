# OcInit real — auditoria estática offline

## Resultado

**Existe uma rota de programação diferente do override Linux em `0x1AC`: mailbox OC `MSR 0x150`, comando `0x11`, domínio 0, com o ratio vindo de `IntelSetup+0x1640`.** Há também uma mailbox por PCI/MMIO com um ramo explícito para Broadwell `CPUID.1:EAX >> 4 == 0x406F`. Isso é avanço na identificação do código real, **não demonstra suporte a >35× no E5-2690 v4**, nem que esses ramos foram executados no boot observado.

O gate decisivo antecede os ramos específicos de modelo: `IntelSetup+0x161E != 0` **e resposta bem-sucedida ao comando OC `0x01`, domínio 0, com bit 8 do payload igual a 1**. Não há bypass desse gate no fluxo principal. Não foi encontrado acesso a `MSR 0x194`/OC Lock, `0xCE`, `0x1AC`, `0x1AD`, `0x1AE` ou `0x1AF` no código examinado. Portanto, não foi encontrado um mecanismo de abrir OC Lock ou contornar a capacidade da CPU.

## Proveniência e convenção

- Arquivo único analisado: `/home/lamggm/Projects/xeon-unlock-investigation/private/firmware/mapped-rom-read1.bin.dump/4 61C0F511-A691-4F54-974F-B9A42172CE53/27 OcInit/1 PE32 image section/body.bin`.
- Tamanho: **9728 bytes**.
- SHA-256: **`e2acf6f50a115a4f3855ad4da21f5af8d7481e776d03ffe94f9a1524323b24e4`**.
- PE32/i386, sem símbolos/imports; `ImageBase=0xFFDC26CC`, entrada `RVA 0x2B0`, VA preferencial `0xFFDC297C`. O cabeçalho informa subsystem `0x0B`; o contexto PEI vem da extração e das chamadas de serviços, não de uma suposta flag PE específica de PEIM.
- `.text`: RVA/file offset `0x200`, tamanho virtual `0x2390`, raw `0x23A0`; `.reloc`: RVA/file offset `0x25A0`, virtual `0x54`, raw `0x60`.
- **Todos os endereços de código abaixo são RVA = offset dentro de `body.bin`.** VA preferencial = `0xFFDC26CC + RVA`; não se presume endereço real de carga. `S[x]` significa offset no payload de IntelSetup, não no arquivo.
- Método: parsing PE com Python e disassembly completo `objdump -d -Mintel`, com revisão de chamadas, argumentos e fluxo. Nenhuma execução/emulação do firmware, acesso a hardware, leitura de NVRAM, Git ou alteração de firmware. GUIDs citados são metadados públicos do código.

## Gates e sequência principal

1. `0x2E3–0x317`: percorre HOBs tipo 4, procura GUID `1e2acc41-e26a-483d-afc7-a056c34e087b` (`0x200`) e exige byte `[HOB+0x5E]` em `{0x13,0x14,0x15}`. **Não é CPUID**; significado da identificação de plataforma não resolvido. Esse HOB não foi consultado ao vivo.
2. `0x32B` chama carregador de políticas `0xB7F`; depois `0x330–0x381` localiza PPI de variável e chama GetVariable. Nome UTF-16 `IntelSetup` em `0x290`, GUID `ec87d643-eba4-4bb5-a1e5-3f3e36b20da9` em `0x210`, tamanho pedido `0x17CB`. Buffer principal `[EBP-0x1874]`; buffer do carregador `[EBP-0x17D4]`.
3. `0x384` / VA `0xFFDC2A50`: testa `[EBP-0x256]`, portanto **S[0x161E]**; zero salta à saída `0x6C8`. O buffer principal foi zerado; o retorno de GetVariable não é testado explicitamente antes desse gate. O carregador `0xB7F` desabilita suas políticas quando GetVariable falha (`0xBCD–0xBD3`).
4. `0x393–0x3AA`: zera estrutura, seleciona domínio 0 e chama `0xF49` / VA `0xFFDC3615`. Esta rotina monta comando `0x01`, executa mailbox tipo 2 e só decodifica se status de transporte e completion forem zero (`0xF90–0xF9C`). Payload: bits 7:0 → byte 0, bit 8 → byte 1, bit 9 → byte 2, bit 10 → byte 3 (`0xF9E–0xFDC`).
5. `0x3B2` / VA `0xFFDC2A7E`: **byte 1 == 0 encerra tudo em `0x6CA`**, antes de straps, CPU-specific MMIO, tensão, ratios ou comando `0x1B`. Interpretar bit 8 como capacidade de ratio é consistente com a estrutura OC e seu consumo; o fato diretamente comprovado é esse teste de bit. Erro da consulta também deixa o byte zerado.
6. `0x434` / VA `0xFFDC2B00`: única instrução CPUID, folha 1. `0x459–0x464` calcula `EAX >> 4`; compara `0x306F` ou `0x406F` em `0x464`, `0x4D1`, `0x540`, `0x56D`, `0x5D2`, `0x5FF`. Abrange o stepping 1 fornecido no contexto, mas **não lê microcode, SKU ou fuses**. Não existe teste literal exclusivo de `0x406F1`.
7. Após ações de straps/MMIO: funções `0x1981`, `0x1A23`, `0x1BA3`; políticas OC `0x898`, `0x6CF`; comando `0x1B` via `0x2153`; por fim `0x1C9A` condicionado a retorno zero de PPI em `0x6B0–0x6B5`.

## IntelSetup → ratio e mailbox OC

`0xB7F` copia os campos abaixo para duas estruturas. Em `0x898`, os domínios percorridos são 0, 2 e 4; em `0x6CF`, 1, 3, 5 e 6. Nomes físicos de domínio além da associação provável 0/core e 2/uncore exigem documentação/IFR; **ID numérico é a evidência primária**.

| S[offset], largura | Leitura/cópia no código | Consumo efetivo |
|---|---|---|
| `0x161E`, u8 | `0xBD8`, também `0x384` | habilita as duas políticas e o fluxo global |
| `0x1640`, u8 | `0xBDE → política+0x18`; `0x9A0` | ratio do domínio 0, enviado no payload `0x11[7:0]` |
| `0x1641`, u8 | `0xBF9`; `0x9A8` | modo do domínio 0; zero escolhe `0x1647`, não zero `0x1642` |
| `0x1642 / 0x1647`, u16 | `0xC0D / 0xC02`; `0x9F4 / 0x9B3` | valor de tensão selecionado, convertido e codificado em bits 19:8 |
| `0x1644`, u16; `0x1646`, u8 | `0xC18 / 0xC73`; `0x9FD / 0xA06` | offset de tensão e sinal: flag == 1 nega o valor |
| `0x167B`, u8 | `0xBED`; `0x9BE` | ratio do domínio 2; também altera `MSR 0x620` |
| `0x167C`, u8; `0x167D / 0x1682`, u16 | `0xC23 / 0xC37 / 0xC2C`; `0x9C6–0xA0F` | modo e valores alternativos de tensão do domínio 2 |
| `0x167F`, u16; `0x1681`, u8 | `0xC42 / 0xC7C`; `0xA14 / 0xA1D` | offset de tensão/sinal do domínio 2 |
| `0x17AD`, u8; `0x17AE`, u8 | `0xC85 / 0xC8B`; `0x9DC / 0x9E3` | byte inicial/modo do domínio 4; o construtor **zera ratio** para domínio 4 |
| `0x17AF / 0x17B4`, u16; `0x17B1`, u16; `0x17B3`, u8 | `0xC91 / 0xCC7 / 0xCA3 / 0xCB6`; `0x9EE–0xA34` | tensão selecionada, offset e sinal do domínio 4 |
| `0x1684`, u16; `0x1686`, u8 | `0xC98 / 0xCCF`; `0x836–0x84C` | offset e sinal do domínio 3; ratio forçado a zero |
| `0x1687 / 0x168A`, u16 | `0xCAB / 0xCBD`; `0x82B / 0x825` | offsets dos domínios 5/6 |
| `0x1690 / 0x1691`, u8 | `0xC4D / 0xC56`; `0xA96–0xAA8` | `(~S)&1` para bits 0/1 do comando `0x15` |
| `0x168E`, u16; `0x168D`, u8 | `0xC5F / 0xC6A`; `0xB09–0xB19` | comando `0x13`: valor convertido e controle invertido em bit 31 |
| `0x17B6`, u8 efetivo | push dword em `0x68C`; byte consumido `0x217B` | se não zero: comando `0x1B`, payload `(S & 0x1F) << 5` |

**Comportamento do ratio:** consulta capacidade `0x01`; exige completion zero e ao menos um dos bits 8/9/10 (`0x933–0x950`); consulta configuração `0x10` (`0x970`); compara estrutura de 8 bytes (`0xA47–0xA5D`); se diferente, chama setter `0xD9F` em `0xA6C`. Não há comparação do ratio pedido com 35 ou clamp ao byte 7:0 da resposta de capacidade. Isso apenas mostra que o firmware encaminha o pedido; **o mailbox/CPU pode recusá-lo, limitá-lo ou aceitá-lo sem frequência efetiva correspondente**.

Exceções: domínio 4 força localmente completion=0 e flag do bit 10=1 em `0x925–0x92E`, mas não remove o gate global domínio 0. O carregador não inicializa os campos usados para ratio/tensão do domínio 1 (`0x7C3–0x7E8`); não se deve tratá-lo como funcional apenas pela presença do loop.

### Construção e transporte `0x150`

- `0x113E` / VA `0xFFDC380A`: construtor. Para `0x01`, interface = `0x01 | domínio<<8`; para `0x10/0x11`, interface = opcode `| domínio<<8` (`0x11AE–0x11DE`, `0x122C–0x125C`, `0x13A4–0x13C8`).
- `0x11` payload: ratio 7:0; tensão 19:8; modo bit 20; offset assinado 31:21. Conversões `0xFE4` e `0x1053`: escala 1024/1000; limite de entrada de tensão `0xFFF`, magnitude do offset limitada a 500. São formatos de programação, não suporte comprovado do SKU.
- Em domínio 2, `0x127D–0x12E7` lê `0x620` e escreve high dword zero, low dword `(old_low & 0xFFFFFF80) | ratio`; payload de ratio passa a `new_low & 0x7F`. Domínios 3/4 têm ratio zerado (`0x12EA–0x130A`).
- Getter `0x1683` / VA `0xFFDC3D4F` e setter `0x14C5` / VA `0xFFDC3B91`: tipo 2 monta `MSR[63]=1`, interface nos bits 63:32, payload nos bits 31:0. **Getter também executa WRMSR**: chamadas em `0x17B1` e `0x15F8` ao wrapper `0x2281`; RDMSR em `0x17C7/0x17F0`, `0x160E/0x1637` e polling.
- `0x184C` / VA `0xFFDC3F18`: polling de busy bit 63, até 1000 iterações com delay de argumento 1; retorna `0x80000012` em timeout. Chamadores verificam timeout antes de enviar, mas não propagam diretamente o retorno do polling pós-envio. Completion é interface low byte (`0x1823–0x182C`, `0x166A–0x1673`). Duas amostras são consideradas inconsistentes apenas quando **ambos** os dwords diferem, não quando qualquer um difere.
- Opções construídas: `0x01`, `0x02` (sem chamada identificada para esse caso), `0x10`, `0x11`, `0x12`, `0x13`, `0x14`, `0x15`; `0x1B` é construído separadamente em `0x2153` / VA `0xFFDC481F`. **Não há `GET 0x1C` neste módulo.**
- **Anomalia importante, confirmada nos bytes:** caso `0x14` em `0x145F–0x1480` cai diretamente no corpo de `0x15` em `0x1483`, que sobrescreve opcode e payload (`0x14AD`). Assim a rotina aparentemente getter `0xDDE` não envia simplesmente um GET `0x14`: seu construtor termina em **`0x15`**. Não reutilizar esse código como receita de consulta inofensiva.

## Ramos específicos de modelo e outros offsets

Defina `B = (RDMSR(0x300).low >> 8) & 0xFF`, `P=0x80000000`; o entrypoint inicializa essa base em `0x2B4`. Helpers `0x2314/0x2320` leem/escrevem `P + offset`. Para os offsets abaixo, formato compatível com PCI ECAM: `B<<20 | device<<15 | function<<12 | registro`.

### Mailbox PCI/MMIO `0x1F92` / VA `0xFFDC465E`

Interface `P + (B<<20 | 0xF8040)` = B:31.0+0x40; data em `...0xF8044`. Espera bit 31 limpar **sem timeout**, grava data=arg2 e interface=`0x80000000 | arg1 | arg3<<16`; espera conclusão e lê interface/data. Seu retorno não é validado pelos ramos principais.

| Gate / fonte IntelSetup | Código | Sequência `(arg1, arg2, arg3)` |
|---|---|---|
| modelo `0x306F` e S[`0x17B7`]==1 | `0x464–0x496` | `(2,0x40008,0)`, `(0x3005,0,2)`, `(3,0,0)` |
| modelo `0x406F` e dword S[`0x17A1`]!=0 | `0x4C7–0x512` | se S[`0x17A5`]!=0 nega dword **na cópia em RAM**; `(2,0x50001,0)`, `(0x4001,valor_assinado,1)`, `(3,0,0)` |
| strap 166 ou 125, S[`0x17A0`]==1, modelo `0x406F` | `0x529–0x56A`, `0x5C3–0x5FC` | `(2,0x50001,0)`, `(0x4001,0,0)`, `(3,0,0)` |

Os ramos `0x306F` dos mesmos straps usam `0x3005`, além de `0x1E7F` com S[`0x17A7`]. `MSR 0x61E & 3` indexa `{100,125,166,250}` (`0x2D3–0x2DF`, `0x3BC–0x3C6`): associação forte a straps/BCLK, **não aos multiplicadores turbo de core**. Sem documentação dos opcodes, não nomear `0x4001` como “unlock” ou atribuir unidade ao dword S[`0x17A1`].

### Mailbox B:30.1 e uncore

- S[`0x17A6`]!=0 em `0x515` chama `0x20AE` / VA `0xFFDC477A`: espera bit 31 de `P+(B<<20|0xF1090)` limpar; escreve data=u8 de S em `...0xF108C`, interface=`0x800001A5` em `...0xF1090` (`0x2113–0x214A`). Sem espera pós-envio/validação de completion. Sem gate de modelo adicional, mas subordinado ao gate global OC.
- `0x1E7F`, com u8 S[`0x17A7`]: exige bit 5 em `P+(B<<20|0x8705C)`; envia data=0 e interface=`0x800000A4 | r<<8 | r<<16` a B:30.1 (`0x1F09–0x1F53`); atualiza `0x620` para high=0, low=`(old_low & 0x80FF) | r<<8` (`0x1F58–0x1F86`). É controle coerente com **uncore**, não tabela de turbo de cores.
- No strap 100, só chama `0x1E7F` se S[`0x17A7`]>12 (`0x633–0x648`), inclusive sem comparação adicional de modelo. Nos straps 125/166, existem gates S[`0x17A0`]==1 e ramos Haswell específicos.

### SMBus e reconciliação de strap

- PPI GUID `9ca93627-b65b-4324-a202-c0b461764543` em `0x260`, ABI compatível com SMBus2. `0x1981`: S[`0x16C4`] u8, endereço de 7 bits `0x60`, comando 1, operação 7, buffer de 1 byte (`0x19E4–0x1A05`).
- `0x1A23`: S[`0x16BE`] / S[`0x16C0`] u16 não zero → endereços `0x42/0x44`, comando `0xD2`, operação 7, 2 bytes. `0x1BA3`: S[`0x16C2`] u16 não zero **e** S[`0x168D`]==0 → endereço `0x76`, mesma operação. Payload de 16 bits: `0x30 | ((v<<8)&0xFFFF) | ((v>>8)&1)`. Não identifica fabricante/modelo de VRM/PLL nem prova que os dispositivos existam nessa placa.
- `0x3D0–0x414`: lê `P+0xB0060` bits 2:0 e faz OR desses bits deslocados por 2 em `P+(B<<20|0x87068)`.
- `0x1C9A`: lê `0x61E`, PCI `P+0xB0000` e registros `0xB0040/48/60/64/68/6C`; sai se device ausente ou strap igual. Se diferente, escreve `0x61E = old | strap | 8` (`0x1D7C–0x1DA7`), condiciona bit 23 de `P+0xF80A0` ao bit 21, escreve `0x60000001` em `P+0xB004C` e espera status em `P+0xB0040` com contador 100000. Há caminho de CMOS índice `0x98` e chamadas de reset via PPI em outros ramos (`0xB64–0xB70`, `0x191D`). **São efeitos descritos estaticamente; nada foi executado.**

## Inventário MSR e limites da conclusão

| MSR | Acessos comprovados |
|---|---|
| `0x150` | mailbox OC, leituras e escritas nas rotinas acima |
| `0x300` | somente leitura: `0x3E5`; chamadas `0x1E92`, `0x1F9C`, `0x20BC`; deriva B |
| `0x61E` | leitura `0x3C1`, chamada `0x1CB3`; escrita chamada `0x1DA7`; straps |
| `0x620` | leitura chamadas `0x1282`, `0x1F5D`; escrita chamadas `0x12C9`, `0x1F86`; ratios uncore |

Instruções reais: RDMSR em `0x3C1`, `0x3E5`, wrapper `0x2263` / VA `0xFFDC492F`; WRMSR somente no wrapper `0x228D` / VA `0xFFDC4959`. Todos os chamadores diretos desses wrappers foram revistos. A biblioteca também contém transporte tipo 1 por MMIO `M+0x5DA0/0x5DA4`, onde `M=read32(P+0x48)&~1`, mas os chamadores OC identificados selecionam **tipo 2**, não esse transporte alternativo.

- **Confiança alta:** bytes, SHA, mapeamento PE, offsets IntelSetup, fluxo/gates, constantes de comandos, MSRs e a rota distinta `S[0x1640] → 0x150/0x11/domínio 0`.
- **Confiança média:** nomes funcionais inferidos (capacidade de ratio no bit 8, tensão/uncore/straps); preservar IDs e formatos ao cruzar com IFR e documentação específica.
- **Não determinado:** valores atuais de IntelSetup/HOB, completion das mailboxes no boot, lock estabelecido por outros módulos, semântica exata de `0x4001/0x3005/0xA4/0xA5/0x1B`, suporte do SKU a pedidos acima do turbo nominal. Nenhuma frequência nova foi medida.
- **Próximo avanço offline:** cruzar IFR/estado já extraído com S[`0x161E`, `0x1640`, `0x167B`, `0x17A0–0x17A7`, `0x17B6–0x17B7`] e localizar em outros módulos quem fecha `0x194`. Não alterar NVRAM para “testar”: S[`0x161E`] habilita um conjunto de escritas, incluindo tensão/SMBus/reset, não apenas ratio. Até o comando aparentemente getter `0x14` apresenta fall-through para `0x15` neste binário.
