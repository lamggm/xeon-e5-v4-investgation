# BCLK readiness — BLOCKED

Este relatório acompanha o [plano](docs/plans/xeon-bclk-gaming.md). **Não há backend BCLK autorizado, proposta numérica pronta para aplicação ou permissão de escrita implícita.** O resultado histórico continua sendo **36× solicitado → 3500 MHz efetivos**; nenhum unlock foi demonstrado.

## Gates

| Gate do plano | Estado | Evidência / bloqueio |
|---|---|---|
| G1 — segurança e regressões offline | PASS no escopo de software | **140 testes únicos** passaram isolados, juntos, invertidos e embaralhados. A dupla falha de journal apontada na revisão foi corrigida e revalidada; revisão independente final aprovada. Modos sem execução passaram novamente pela barreira de auditoria. [Evidências finais](runs/bclk-preparation/integration-final/README.md). Não é recuperação física. |
| G2 — metrologia | BLOCKED | Worker/analisador implementados e exercitados; erro injetado/timeout recusados. Ainda faltam quantificação de ruído e interferência do coletor e validação da referência temporal. [Evidência e limites](runs/bclk-preparation/metrology/REPORT.md). |
| G3 — baseline de jogos | BLOCKED | [Inventário read-only](runs/bclk-preparation/inventory/REPORT.md) disponível. Cenas, capturas repetidas, PCIe sob carga e incerteza estatística não foram validados. |
| G4 — PLL, distribuição e recuperação | BLOCKED | [Árvore de clocks](docs/clock-tree.md) não identificada fisicamente. [Recuperação física](docs/physical-recovery.md) ainda não validada; apenas região BIOS de 8 MiB preservada. |
| G5 — backend específico/dry-run BCLK | BLOCKED | Não implementado deliberadamente sem G4: não há CI/endereço, registradores, resolução, domínios ou restauração aprovados. Simular números inventados não fecha esse gate. |
| E6 — ensaio real, depois de G1–G5 | BLOCKED | Nenhum BCLK, ratio, mailbox, tensão, NVRAM, flash ou boot foi alterado nesta preparação. |

## O que não depende de mais código

As [fotos públicas da HM55/PM55 foram examinadas](docs/web-photos-and-esp32-recovery.md): não permitem ler o PLL/flash. Também há fonte real de programador SPI com ESP32, fixado e inspecionado; faltam modelo do ESP32, flash/tensão/fiação e validação externa. Nenhum firmware foi instalado.

A próxima evidência física necessária é **da placa local**, não de anúncio:

1. Foto geral e serigrafia/revisão do PCB.
2. Close legível dos CIs na região do clock/cristais e bateria, com orientação e contexto; o cristal não identifica por si só o PLL.
3. Identificação da flash SPI e informação sobre acesso a programador/clip/adaptador e recuperação externa. Capacidade/tensão não podem ser presumidas.

Planejar essas fotos e qualquer desmontagem em janela coordenada, com máquina desligada e alimentação removida, sem perder builds/dados. Não desligar a máquina no meio das validações. Não retirar dissipadores nem conectar programador energizado por tentativa.

Depois da identidade física, conferir o datasheet exato e as saídas realmente ligadas, definir a recuperação e só então implementar/testar o backend específico. A autorização de um passo real deve conter comando exato, incremento quantizado aprovado, limites, duração, abortos e plano de recuperação. `finally` não cobre hard hang/SIGKILL/queda de energia.

## Estado do host observado

As capturas públicas usam allowlist e omitem hostname, UUIDs, seriais e cmdline completo. O boot observado ainda usa microcódigo de firmware `0xb000038`, com `dis_ucode_ldr`; não foi convertido em baseline diário nem reiniciado. [Dados](runs/bclk-preparation/inventory/host-public.json).

Para um baseline normal posterior, coordenar o boot normal e verificar sua identidade/microcódigo novamente; não misturar resultados entre boots/perfis. Dois relógios de software concordarem não prova independência do clock alterado.

## Limites desta entrega

As correções são software preparatório; os artefatos de teste são explicitamente offline/fake, salvo as pequenas execuções não privilegiadas do worker aritmético e o inventário read-only. Não são ensaios de estabilidade/OC nem prova de rollback em hardware.

Os logs históricos e o worker histórico permanecem como evidência imutável. A comparação histórica de throughput pode quantificar uma diferença, mas não possui tempo por thread/janelas por lote suficientes para atribuir causa ao clock ou ao scheduler.
