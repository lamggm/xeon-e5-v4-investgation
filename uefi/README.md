# Coleta passiva da X99-XD4

[Resultados e limitações](../runs/xd4-linux-20261221/REPORT.md) · [comparação do segundo boot](../runs/xd4-linux-20261221/boot2/comparacao.txt) · [terceiro boot](../runs/xd4-linux-20261221/boot3/comparacao.txt)

O código de referência `xd4.zig` foi compilado com Zig 0.13.0 para x86_64-uefi em ReleaseSmall. Foi carregado pelo GRUB antes do Linux. Lê 14 MSRs do processador de inicialização em GenuineIntel 406F1 E5-2680 v4 com suporte a MSR e sem hipervisor anunciado. A BIOS já executou sua política. A leitura de 0x8B é passiva. O registro em pré-boot não mede frequência sob carga.

A única escrita intencional é a substituição do registro reservado de 1024 bytes em `XEONLAB/PREBOOT.TXT` no próprio volume, após validar a assinatura e `XEONLAB/xd4.marker`. Uma exceção de leitura no firmware pode interromper o boot. O código não foi avaliado em outras placas.

`compare.py` é o auxiliar da mídia original. Ele valida a estrutura, a proximidade entre RTC e início do kernel e a repetição de coletas. Precisa da árvore original de resultados da mídia, com identificadores de boot que foram omitidos da publicação. Para conferir o parser sem a mídia, use `python3 -B uefi/test_compare.py` a partir da raiz.

O experimento ativo XD414 é separado. Seu [registro abreviado](../runs/xd4-linux-20261221/boot3/xd414.txt) conserva todas as linhas preenchidas. Ele parou na checagem de saúde antes de executar uma carga.
