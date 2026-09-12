# Caminhos ainda não testados após a fronteira35×

## Escopo desta revisão

Pesquisa e auditoria estática apenas. Nenhum acesso MSR, boot experimental, alteração de microcódigo, BIOS, BCLK ou SMBus foi feito nesta revisão. O ensaio anterior demonstra a fronteira do caminho usado, não esgotamento de todo mecanismo possível.

## 1. Inicialização anterior ao sistema operacional

**Hipótese ainda não ensaiada:** o comportamento do override pode depender da inicialização de firmware e do estado de microcódigo antes de o Linux iniciar. Isso não equivale a afirmar que remover atualizações libera multiplicadores; não há prova local dessa hipótese.

O fork BapiGso/v3x4 contém uma entrada experimental406F1 e exige revisão de atualização de microcódigo0x00000000 no instante de execução do driver; ele aborta se o firmware tiver carregado um patch durantePOST. O autor não garante desbloqueio de turbo v4 e configura undervolt IA de−50mV por padrão.[7]

**Auditoria do commit2dc0a6b0e222e42457fe80088edc4e84a712ff81:** o caminho de ratio ainda escreve o semáforo emMSR_TURBO_RATIO_LIMIT2, definido como0x1AF, nas linhas868–873. Não foi identificada uma implementação do semáforo0x1AC específico de06_4F nesse código. Habilitar a entrada experimental deCPUID não converte isso em método novo comprovado.[8]

Resultado da auditoria: **não executar esse EFI como está**. Ele não é apenas uma sonda de ratio, e nem mesmo eventual turbo all-core stock constituiria prova de multiplicador acima de35×. Qualquer experimento próprio exige análise da BIOS exata, escrita restrita ao modelo, recuperação externa validada e nova autorização para o boot/firmware. Primeiro passo útil: inventário e análise offline de uma cópia da BIOS, sem flash.

## 2. BCLK: objetivo diferente

**Hipótese física dependente da placa, não promessa de suporte:** 35× comBCLK102MHz corresponderia a3570MHz (aritmética, não medição). Isso ultrapassaria3,5GHz sem liberar36×.

A identificação do gerador de clocks e dos domínios afetados ainda falta. Não assumir que RAM/PCIe/armazenamento ficam isolados, que existe ajuste deBCLK por software ou que qualquer incremento é seguro. Identificar o circuito pela placa/inscrições e documentação antes de selecionar uma interface ou registrador; nada de varredura/escrita cega deSMBus. Fotos detalhadas da PCB podem ser necessárias.

## 3. Mailbox ainda não mapeada

Ausência de suporte validado paraGET0x01/0x02 não prova ausência dessas funções. Continua possível investigar fontes e firmware para estabelecer o contrato específico de406F1; não há base nesta revisão para executar os comandos. Não repetirGET0x1C esperando uma resposta de capacidade deOC: sua finalidade auditada é desempenho/prioridade por núcleo, e o ensaio local retornou erro.

## Prioridade

Para a meta de **multiplicador acima de35×**, a trilha nova é a inicialização/firmware, com chance de sucesso ainda desconhecida. Para a meta menos restrita de **frequência acima de3,5GHz**, vale identificar o gerador deBCLK. Subir PL1/PL2, desligar proteções ou repetir ratios maiores não é sustentado pelos dados atuais.

## Sources

[7] https://github.com/BapiGso/v3x4/blob/2dc0a6b0e222e42457fe80088edc4e84a712ff81/README.md
[8] https://github.com/BapiGso/v3x4/blob/2dc0a6b0e222e42457fe80088edc4e84a712ff81/v3x4.c
