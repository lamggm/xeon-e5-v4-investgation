# X99-XD4 V2.0 • BIOS X9XD4002

Análise offline dos arquivos da própria placa salvos no trabalho de 15/12/2026. O estado armazenado naquele dia pode divergir do boot atual. Nenhum arquivo de firmware ou de NVRAM foi colocado neste pendrive.

## Fontes conferidas

- Região BIOS de 8 MiB, SHA-256 5c663bfd5669190960b6c5996a01c2572ba4c74e6659db00f4ae14685af4d1c2.
- SPI original de 16 MiB, SHA-256 581cf387e30b77ee49c5bb7fd9a78712d649255fb33bd7e4a3eb6459e058d013. A região BIOS coincide com a ROM a partir de 512 KiB até o fim. PCHSTRP17 em 0x144 contém 0x2.
- Exportação IntelSetup.nv com CRC32 conferido. Os 6.124 bytes do conteúdo coincidem com os dois backups, nas posições decimais 363996 da ROM e 8752604 da SPI. As posições da tabela são relativas a esse conteúdo.
- OcInit PE32 extraído da ROM, GUID 6540F933-425F-464B-B4AD-B93A6ED0A8F5, 9.824 bytes, SHA-256 fe142b302812a60830c3e059933547641c534c8ca27113a2a8637e77862c7dde. Leitura estática com Capstone e comparação com IFR do Platform.

## Campos do IntelSetup na XD4

| Campo | Posição | Valor no backup |
|---|---|---|
| OverClocking Feature | 0x163F | 0, desativado |
| Core Max OC Ratio | 0x1661 | 0 |
| XE Ratio Limit | 0x16E7–0x1716 | 24 palavras de 16 bits zeradas |
| Ajuste PLL | 0x17C1 | desativado |
| DMI/PEG Ratio | 0x1301 | 5:5 |
| Config TDP e nível | 0x1630, 0x1631 | desativado, nominal |
| Energy Efficient Turbo | 0x13CA | habilitado |
| Memória | 0x1248 | opção 3200, Windows informa 2400 MT/s |
| Limite longo, curto e trava | 0x13D6, 0x13DD, 0x13E0 | 120 W, 150 W e trava habilitada |

O menu depende de condições IFR relacionadas às perguntas 0x13FC e 0x13FB. Um menu visível não demonstra que o processador aceite o ajuste.

No OcInit as instruções em 0x376–0x3A5 usam tamanho 0x17EC e base EBP−0x1894. Em 0x3AA o teste de EBP−0x255 corresponde a 0x163F. O zero desvia para a saída em 0x6EF. Em 0x3D0 a função 0xF70 consulta capacidades. Em 0xFB7–0xFE1 verifica o retorno e separa o bit 8. Em 0x3D8–0x3DC, se esse indicador estiver zerado, a execução deixa a rota principal. No carregador em 0xBD1–0xC10, a diferença entre 0x17F4 e 0x193 identifica 0x1661. Os endereços de instruções são relativos ao PE32, sem relação direta com posições de gravação na SPI.

O [estudo da X99-P4](https://github.com/lamggm/xeon-e5-v4-investgation/blob/main/sources/ocinit-static-audit.md) usa 0x161E e 0x1640. A XD4 difere em 0x21 nos dois campos. Não extrapolar a diferença para outras variáveis. A [H9S](https://github.com/gotardokaique/xeon-v4-clock-research) reportou 0x221, bit 8 limpo, com o mesmo modelo de CPU. Esta coleta inicial excluiu o transporte do mailbox. A [série posterior](../xd4-linux-20261221/PLATAFORMA.md) confirmou 0x221 na XD4.

O Windows registrou 0x64B=1 e PL1/PL2 de 120/144 W. A configuração de TDP desativada na imagem impede concluir que houve escolha manual do nível 1. O ajuste 5:5 não prova o caminho físico dos clocks. Os SSDs podem ser afetados por instabilidade de E/S. A ROM experimental anterior impediu o acesso normal ao Setup até a restauração. Não gravar firmware.
