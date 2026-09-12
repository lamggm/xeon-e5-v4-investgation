# Xeon E5 v4 — evidências de unlock e auditoria RC9

## Conclusão

Não apareceu, nas fontes efetivamente lidas, demonstração reproduzível de um E5-2690 v4 de produção rodando acima dos seus bins de turbo por desbloqueio de multiplicador, nem 35x sustentado em todos os 14 núcleos por TBU. Isso é uma conclusão sobre esta pesquisa, não uma prova de impossibilidade física.

O resultado novo mais importante é a auditoria **dos três binários reais** da release RC9 Broadwell, não apenas do código-fonte da tag: todos comparam CPUID com **0x406F1** e todos conservam o caminho de semáforo **0x1AF (bit 63)**, não o 0x1AC (bit 63) usado no ensaio informado pelo usuário. Um arquivo ainda é nomeado i306f2, mas seu código compara 406f1 e também ativa OC Lock ao terminar.[22][23][24]

## Binários publicados: análise estática, nunca executados

Download por HTTPS da release oficial; análise com `objdump -d -Mintel`; SHA-256 calculado sobre os bytes efetivamente baixados. Arquivos e disassemblies permanecem neste diretório de cache.

| Asset | Bytes | SHA-256 | Resultado estático |
|---|---:|---|---|
| v3x4-0.10b-i406f1-rc9.efi | 11616 | c9d3c0c3edb7e9123ae22b09f62feb299b25a29d9770429946de39bec0c98875 | Compara 406F1; testa 194[20]; verifica byte baixo da revisão de microcode; escreve 1AD, 1AE e semáforo em 1AF |
| v3x4-0.10b-i406f1-rc9_no_ucode_check.efi | 11168 | e1126e9e5f4663b7e58d8a19a93d9d7f6b3620016e8ace4d4771f6973f16556a | Compara 406F1; testa 194[20]; lê revisão, mas sem rejeição por microcode; mantém 1AF |
| v3x4-0.10b-i306f2-rc9_no_ucode_lock_oc.efi | 11424 | 7ca355824f4d945b63666d1b3c0e522b3362b926d5c21294f1d38fbf051f1869 | Apesar do nome, compara 406F1; ignora teste de revisão; mantém 1AF; depois `bts rax,0x14` e WRMSR para 194, isto é, **fecha** OC Lock |

Os três assets estão vinculados diretamente nas fontes.[22][23][24]

Endereços mostrados pelo objdump no asset normal:
- `0xa1d: mov r8d,0x406f1`; comparação em `0xa27`.
- `0x9df: mov ecx,0x194`; `rdmsr`; `0x9f4: bt rax,0x14`.
- `0xa73: test al,al` após deslocar a revisão para baixo; não é teste dos 32 bits completos.
- `0xaf6: mov ecx,0x1ad` / `0xafb: wrmsr`.
- `0xb00: mov ecx,0x1ae` / `0xb09: wrmsr`.
- `0xb0b: movabs rax,0x8000000000000000`; `0xb15: mov ecx,0x1af`; OR com o padrão de ratios; `0xb27: wrmsr`.

Limitação: demonstra o conteúdo dos assets atuais associados às URLs/hashes, não que todos os autores de relatos tenham executado exatamente esses bytes. Não houve execução UEFI, flash, MSR ou teste de hardware.

## Fonte RC9 e forks

A fonte da tag anunciada como Broadwell ainda declara 306F2 e 1AF. Agora a análise binária resolve parte da divergência: o alvo **foi** alterado no executável para 406F1; o endereço do semáforo não foi alterado.[4][23]

No código RC9, OC mailbox 0x150 é usado para `GET_CPU_CAPS` (comando 0x01), extrair o byte baixo como `MaxRatio`, e `SET_FVIDS_RATIOS` (0x11) para offsets/ratio nos domínios. O macro `GET_TURBO_RATIOS` 0x02 é declarado, mas não é chamado. `0x194[20]` é tratado como condição para abortar; opcionalmente é **setado** no final, não é um mecanismo de limpar limites de fábrica. O objetivo normal do projeto é replicar o maior bin stock em toda a tabela, não fabricar um multiplicador ilimitado.[4]

Cautela para reutilização: `OC_MAILBOX_DISPATCH` faz WRMSR seguido de uma única leitura imediata; não há polling de busy/timeout. A rotina CLEANUP analisa status, mas várias escritas de tensão não chamam CLEANUP imediatamente. A lógica de clamp de `CPU_SET_MAX_TURBO_RATIO` também é sobrescrita pelo `else` final se o valor não for zero; comentários de 'not to exceed fused limit' não são uma garantia do software. Não inferir sucesso elétrico ou de clock de log de programação/readback.[4]

A API retornou **27 forks diretos**. A busca do arquivo raiz v3x4.c teve **26 respostas 200 e uma 404** (`5l1v3r1/v3x4`; árvore também 404). Agrupamento por SHA-256 dos 26 arquivos produziu **5 conteúdos distintos**. Apenas BapiGso tinha menção explícita a 406F1/Broadwell entre esses arquivos; nenhum continha `0x1ac`. Isso é cobertura dos arquivos raiz/default branch retornados, não auditoria de todo histórico, branches, forks indiretos ou binários de terceiros.[25]

BapiGso no commit `2dc0a6b0e222e42457fe80088edc4e84a712ff81` acrescenta whitelist experimental 406F1 sob `ENABLE_BROADWELL_EP_EXPERIMENTAL`, **desativada por padrão**, mas mantém 1AF. README nega garantia de TBU v4, sugere apenas possibilidade de experimentos de tensão; exige microcode zero e OC Lock limpo. Seu padrão já aplica offset IA Core -50mV; portanto não é um coletor read-only. Endpoint de issues retornou lista vazia, não evidência de validação bem-sucedida.[5][10][20]

## Relatos concretos e classificação

1. **RC9 v4 dual — tentativa negativa primária.** Autor upstream escreveu “I have personally verified this does not work for v4 Xeon in dual configuration”. Modelo, placa, microcode e logs completos não acompanham o comentário. Em issue21 ele delimita a negativa a “under this method” e admite que undervolt v4 não recebeu teste extenso. Não generalizar isto para prova física de impossibilidade.[1][2]
   - https://github.com/freecableguy/v3x4/issues/6#issuecomment-649622854
   - https://github.com/freecableguy/v3x4/issues/21#issuecomment-3954246789
   - https://github.com/freecableguy/v3x4/issues/21#issuecomment-3954413656

2. **2696v4 + X99 — sucesso BCLK, não multiplier unlock.** The Veterant relata Cinebench R15 ~3045 pontos a BCLK 103, RealBench a 102, máximo alcançado 103.50 e falha em 104. Posts 12–15. A thread começa com ASUS X99 Deluxe, mas depois ele explicita CPU em placa MSI; não atribuir o resultado a ASUS com certeza. Sem controle stock e logs de estabilidade prolongada publicados no texto lido.[9]

3. **E5-2620v4 dual em Supermicro SYS-6018R-MT/X10DRL-i — turbo stock após reduzir núcleos.** Relato russo de Oleg: BIOS/IPMI atualizados, HT desligado e apenas **dois núcleos por socket**; CPU-Z em stress mostra 3000MHz. O artigo chama isso de overclock e compara com 1200MHz anterior, mas admite alvo turbo stock 3GHz. Não prova TBU dos oito núcleos originais nem multiplicador acima de stock.[11]

4. **2680v4 + mod BIOS B2 — falha concreta de boot.** WinRaid post74 relata acesso ao Setup, travamento/desligamento ao iniciar o SO após B2; post75 explica que B2 se destina a TBU v3 e que v4 deveria usar B1. Isso demonstra risco real de aplicar firmware inadequado, não mecanismo de unlock.[26][27]

5. **Pista chinesa ainda NÃO validada.** Busca retornou Tieba `10508828495` com título de suposto método por reutilizar inicialização de BIOS/trocar CPU e descrições que falam em aumento de **外频 (BCLK)**. Outra página, `8388629360`, afirma genericamente que alguns ES seriam ajustáveis; `8513439406` discute 2690v4 a 2.9GHz all-core. Os três corpos ficaram atrás de verificação Baidu (HTTP403), inclusive no navegador. **Não usar snippets como prova de procedimento, sucesso ou multiplicador unlock; não testar troca de CPU com standby energizado.** São candidatos a obter o texto original, somente.[6][7][8]

## Candidatos justificáveis para novos testes (não executados)

- **Mais forte e sem alterar hardware: concluir instrumentação/revisão estática do caminho de mailbox**, incluindo semântica model-specific e polling/status corretos, antes de qualquer comando. Comparar as capacidades com limites e frequência efetiva; uma operação GET de mailbox ainda demanda WRMSR para submeter pedido, portanto não é read-only literal e precisa autorização. Comando 0x01 existe no código auditado; não inventar opcodes de desbloqueio.[4]
- **Port correto Broadwell pré-OS em ambiente recuperável**, sem remover proteções de FIVR, mudar tensão ou fechar 194[20]: candidato de engenharia para separar ordem de inicialização/microcode de erro 1AF/1AC. Porém o ensaio fornecido pelo usuário já usou 1AC e controle baixo obedecido; logo apenas corrigir 1AF não oferece nova hipótese suficiente. Só vale com questão nova explícita sobre estado pré-OS/microcode, instrumentação e rollback/recovery. Esta é hipótese, não método demonstrado.
- **35x em todos os bins é pergunta diferente de >35x**, se o usuário quiser pesquisar especificamente all-core stock: exige teste multi-core separado e autorização, não se deduz do ensaio de um worker a 38x. Sem fonte de sucesso localizada, prioridade menor que diagnóstico.
- **BCLK é a única classe com relato primário positivo encontrado nesta pesquisa.** Justifica descobrir o clock generator/PLL real e a topologia da placa, primeiro por documentação/foto, sem varredura/escrita SMBus cega. O 2696v4 em outra placa não prediz o teto do 2690v4 nesta plataforma.[9]
- **ES/QS: procurar Q-spec e CPUID exatos**, distinguir bin diferente de fábrica de unlock. Nenhum sucesso ES v4 específico e verificável foi confirmado nas páginas lidas; não recomendar compra ou extrapolação para CPU retail.

## Escopo e bloqueios

Somente pesquisas HTTP/browser, leitura de fontes e disassembly de arquivos baixados. Nenhum hardware, BIOS, MSR ou arquivo principal foi alterado. Artefatos novos apenas em `/home/lamggm/.cache/xeon-v4-research/`, além do cache normal de ferramentas/browser. Falhas frequentes no backend de busca, Baidu403, Overclockers.ua403, uma thread OCN406 e páginas200 com challenge vazio limitaram a cobertura. A recuperação via browser foi usada quando útil; ausência de corpo não foi tratada como leitura bem-sucedida.

## Sources

[1] https://github.com/freecableguy/v3x4/issues/21
[2] https://github.com/freecableguy/v3x4/issues/6
[4] https://github.com/freecableguy/v3x4/blob/v3x4-0.10b-i406f1-rc9/v3x4.c
[5] https://github.com/BapiGso/v3x4/blob/2dc0a6b0e222e42457fe80088edc4e84a712ff81/v3x4.c
[6] https://tieba.baidu.com/p/10508828495
[7] https://tieba.baidu.com/p/8388629360
[8] https://tieba.baidu.com/p/8513439406
[9] https://www.overclock.net/threads/support-question-on-a-xeon-e5-2696-v4.1595804
[10] https://raw.githubusercontent.com/BapiGso/v3x4/2dc0a6b0e222e42457fe80088edc4e84a712ff81/README.md
[11] https://internet-lab.ru/supermicro_SYS-6018R-MT_cpu
[20] https://api.github.com/repos/BapiGso/v3x4/issues?state=all&per_page=100
[22] https://github.com/freecableguy/v3x4/releases/download/v3x4-0.10b-i406f1-rc9/v3x4-0.10b-i306f2-rc9_no_ucode_lock_oc.efi
[23] https://github.com/freecableguy/v3x4/releases/download/v3x4-0.10b-i406f1-rc9/v3x4-0.10b-i406f1-rc9.efi
[24] https://github.com/freecableguy/v3x4/releases/download/v3x4-0.10b-i406f1-rc9/v3x4-0.10b-i406f1-rc9_no_ucode_check.efi
[25] https://github.com/freecableguy/v3x4/forks
[26] https://winraid.level1techs.com/t/guide-overclock-bios-mods-for-chinese-x99-mbs/104683/74
[27] https://winraid.level1techs.com/t/guide-overclock-bios-mods-for-chinese-x99-mbs/104683/75
