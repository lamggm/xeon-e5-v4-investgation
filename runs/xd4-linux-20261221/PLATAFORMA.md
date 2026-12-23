# X9XD4002 · evidência de firmware e caminhos em aberto

## Antes da troca de imagem

Os registros [UEFI e Linux do segundo boot](boot2/comparacao.txt) e [do terceiro](boot3/comparacao.txt) são pares separados por cerca de 11 segundos. O [coletor UEFI](../../uefi/xd4.zig) amostrou apenas o BSP. A leitura passiva indicou microcódigo 0x0B000038 e o Linux informou 0x0B000040, coerente com o [log do primeiro boot](boot1/kernel.txt). Os ambientes diferem em mais de uma variável. A tabela de turbo, `0x194=0` e `0x64B=1` persistiram.

O PL1/PL2 efetivo em `0x610` foi 120/144 W com bit 63 em 1 no segundo boot e em 0 no terceiro. O terceiro tinha limites salvos de 160/180 W, nível cTDP 2 salvo, `0x64B` ainda em 1 e máximo de uncore 26× em vez de 27×. A opção IOTG também mudou. Não houve ganho de ratio. O bit de trava de potência e a permissão de overclock são controles diferentes.

### Dois caminhos de inicialização

1. No [OcInit da XD4](../xd4-20261221/FIRMWARE.md), `IntelSetup[0x163F]` habilita o caminho principal. O código ainda consulta a capacidade no bit 8. No segundo boot o [OC Mailbox](boot2/pedido-oc.jsonl) do domínio de core retornou `0x221` para GET 01 e zero para GET 10. O único pedido SET 11 de 30× terminou com código 5. Duas leituras deram zero, com a tabela intacta. [GET 01 no terceiro boot](boot3/mailbox.txt) reproduziu `0x221`. O bit 8 está limpo. O teste de Linux ocorreu em outra fase da inicialização e não observa diretamente a resposta recebida pelo PEI.
2. Em PpmInitialize, SHA-256 `8e1a6826c5460af43dd29281d6ef2e61583dad265c43942c6ab114c80f3a2af9`, a rota em `0x2318` copia 24 razões. Em `0x243E–0x2454` sai quando `(MSR_194 >> 17) & 7` é zero. A rota de trava em `0x2290–0x22AB` também testa essa máscara. As referências a `0x1AD/AE/AF` estão em `0x2B23/2B3C/2B9A` e a `0x1AC[63]` em `0x2C5C–0x2C8F` para o modelo 4F. São posições das rotinas no módulo examinado. Isso explica por que a opção de trava pode aparecer habilitada com `0x194[20]` limpo. A causa do teto efetivo continua aberta.

Em PlatformCpuPolicy, SHA-256 `15ac804573d972c21d95d558b5965b98a0aad919e6a655b24a55cdc9c24726e7`, `0xFC3–0x103C` associa I_TURBO, TURBO_DEMOTION e EET override aos bits 24, 22 e 18. A análise de PpmInitialize e CpuCsrAccess levou a `ff:1e.2 + 0x64`, referência `0x40110400`. Consultar os registros [EET](boot3/linux/160603-eet-6591.jsonl), [PCU](boot3/linux/160613-pcu-6648.jsonl), [PCU com tabela 30×](boot3/linux/160627-pcu30-6795.jsonl), [políticas de energia](boot3/linux/160711-energia-7023.jsonl) e [combinações](boot3/linux/160727-conjunto-7208.jsonl). Os pedidos de 30× permaneceram em 28×. As variações incluíram cTDP nominal, EPB 0 e `0x1FC[19]`. Alterar um bit em execução pode não reproduzir toda a política de inicialização.

## Mi899 e a experiência posterior com o Setup

O [catálogo de referência](https://github.com/miyconst/Mi899/blob/bdace87b9ac9952f2b18c05a4345d7a433215292/src/Mi899.Data/Model.json) restringe as imagens 002 à primeira revisão sem ventoinha no dissipador dos VRMs, com W25Q128FV. O FPT 9.1.10.1000 identificou **FM25W128, ID 0xA12818**, nesta unidade. Duas leituras de 16 MiB coincidiram. A região BIOS ocupa os 8 MiB superiores. O tamanho do arquivo por si só não determina compatibilidade.

| Imagem do catálogo, após descompactar | SHA-256 |
|---|---|
| 002 original | `4551553214fc6ff8c7f29a87c4afa3cac5d21b4cb83dfb9ab557caf18a989405` |
| Mi8 | `99c2fd5dddf13b51417c3b54cc60a691c2b4f9b3eb39d50830d7b3c4dbb33845` |
| Mi8 O.C. | `63d4f5ad70ca94927d9d92e8fbb06d7b14bcf7f2dd6e27e167e2f919f59b694f` |

A imagem obtida separadamente como `x99-xd4_mod.rom` coincide com a Mi8 O.C. [Comparando o backup completo desta placa com a imagem baixada](Comparacao-FPT-Mod.csv), 311 de 315 arquivos FFS coincidem. Diferem dois NVAR, NVRAM external defaults e AMITSESetupData. As posições do CSV são relativas à região BIOS. Descritor e ME/SPS coincidem.

Uma comparação distinta, **Mi8 contra Mi8 O.C.**, encontra uma única diferença nos 6.124 bytes do IntelSetup dos padrões externos. `0x13FD` passa de 0 para 1 (Overclocking Lock de Enable para Disable). `0x163F` permanece zero. Em relação à imagem original as duas Mi8 já alteram os padrões de potência, incluindo PL1/PL2 de 0 para 32767 e janela de 1 para 56 segundos. As cópias salvas de IntelSetup na imagem O.C. ainda trazem trava habilitada e PL1/PL2 em 0. Também há diferenças de entradas de boot, bifurcação de pistas e ventoinhas em relação à configuração local. Não inferir o estado ativo a partir dos padrões externos.

Após o uso da imagem modificada, o operador confirmou boot e acesso ao menu XE Ratio Limit. A foto mostrou Extreme Edition e Overclocking Lock habilitados, limites exibidos em zero. OverClocking Feature foi habilitado pelo operador. Falta repetir a série com a configuração efetiva pós-troca. O resultado não valida outros chips ou revisões.

**Falha anterior em outra edição local.** Realocar dois blocos IFR de 33 bytes em Platform sem atualizar AMITSESetupData deixou 104 referências divergentes. O sistema operacional iniciava e o Setup ficava azul. A restauração recuperou o menu. É uma hipótese de causa sem rastreamento da falha. A imagem O.C. passou na conferência de 5.808 referências Platform e 456 Setup. Não atribuir a falha anterior à Mi8 O.C.

## Referência de clock e memória

- Sete [janelas de 400 ms](bclk/referencia.csv) deram medianas TSC/24 de 99,768975 MHz contra ACPI PM e 99,768961 contra HPET. As referências do chipset podem ser relacionadas. A 28× isso sugere 2.793,5 MHz.
- Oito [blocos de amostras relativas](bclk/amostras.bin.gz) alternaram HPET e PM, com pausas variáveis nos últimos quatro. Cada bloco contém 65.536 trios little-endian de 32 bits (TSC relativo, contador relativo, custo em ciclos). O [espectro](bclk/espectro.csv) mostra uma componente perto de 32,142 kHz. Sob o modelo triangular, mediana de 0,456% pico a pico. Compatível com espalhamento, sem identificar chip, fonte ou pino. O [controle sintético](bclk/verificacao-ssc.txt) encontrou até 0,109% aparente sem modulação. No Linux com `libfftw3.so.3`, a partir desta pasta, `python3 -B bclk/conferir_ssc.py` refaz o cálculo e compara a tabela com arredondamento. Pequenas diferenças de FFT ou plataforma podem afetar a comparação exata.
- As [condições dos menus](bclk/menus.txt) separam seleção de saídas ICC, modulação SSC e campos numéricos associados a DMI e PCI. As fotos posteriores mostraram as duas primeiras telas. A análise de firmware encontrou conversão de Auto (5) para 4 em SSC3 e o valor agregado `0x44444444` no modo 2. Não confirmamos ajuste de BCLK em MHz. Em Linux `00:16.0` e `/dev/mei` estavam ausentes. A [consulta isolada a 0x69](bclk/smbus.txt) devolveu ENXIO no i801. Outra ligação ou outro componente permanece possível.
- O backup contém PCHSTRP17=2, SPS 3.1.3.72, SHA-256 `04b63494d57ac598c026bff9fe7bb392e5129c5800ec5779dd247e57aec8f414` em `0x1000–0x7FFFFF`. Próximos dados úteis incluem marcação física do gerador e capacidade ICC no pré-boot. Não houve aumento de BCLK demonstrado.
- Dois módulos de 16 GiB declarados DDR4-3200 foram reportados pelo SMBIOS em 2400 MT/s, inclusive após a tentativa com XMP. Os dois seletores Memory Frequency compartilham `IntelSetup[0x1248]`, valor 19 para 3200. DIMM profile fica em `0x1237` e Enforce POR em `0x1294`. A [Intel especifica até DDR4-2400](https://www.intel.com/content/www/us/en/products/sku/91754/intel-xeon-processor-e52680-v4-35m-cache-2-40-ghz/specifications.html). A decisão de treinamento do MRC não foi observada.
