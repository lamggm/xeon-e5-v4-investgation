# Integração da preparação BCLK

## Resultado executado no checkout integrado

- **139 testes únicos**, sem IDs duplicados.
- Suítes isoladas: soma 139; descoberta conjunta, ordem invertida e ordem embaralhada: 139 em cada execução. Todos os processos retornaram zero.
- [Manifesto](acceptance.json) registra comandos, resultados, tempos, hashes e seed. Saídas `acceptance-*.log` são capturas reais com prefixos locais anonimizados.
- [Modos sem execução](dry-runs.json): quatro entrypoints passaram sob audit hook que rejeita abertura de dispositivos, escrita sys/proc e eventos de criação/mutação de processos/afinidade. O `two_core_probe.py` antigo usa o **modo padrão sem argumentos**, não aceita a opção literal `--dry-run`. A tentativa inicial com opção não suportada está preservada no inventário; não foi tratada como aprovação.
- [Smoke CLI](parent-smoke.json): runner integrado compilou e executou sete blocos verificáveis em batches de três. Artefatos completos da repetição do integrador ficam em área privada local; os smokes públicos do implementador estão em `../metrology/`. Isso valida o caminho do CLI, não desempenho/estabilidade.
- [Contagem e histórico](count-and-history.json): worker fonte/binário e log do experimento histórico não mudaram.

A integração reutilizou o verificador E1, alterando **somente o destino de evidência em memória** para esta pasta. Não sobrescreveu os resultados anteriores de 121 testes do worktree de recuperação. O escopo do manifesto integrado explicita que também foram executados os novos testes aritméticos/timing muito curtos e não privilegiados, além dos adaptadores fake e subprocessos benignos.

Para repetir descoberta sem sobrescrever estes artefatos:

```sh
python3 -B -m unittest discover -s scripts -p 'checks_*.py' -v
```

Não adicionar `sudo`, flags de execução de controladores ou programas de clock a essa linha. Não há ensaio BCLK/ratio/hotplug real, flash, reboot ou política alterada nesta validação. Estado online lido depois: `0-27`.

## Redação adicional de publicação

Somente texto identificável de novas evidências foi ajustado; valores medidos/asserções não foram sintetizados ou alterados:

| Artefato | Transformação | SHA-256 anterior | SHA-256 público |
|---|---|---|---|
| `inventory/tests-red-timebase.log` | Prefixo absoluto do checkout → `<WORKTREE>` | `91de4ca0ebe79db1b33000bc506d96ea837d6280958f6e4e1f983d8939fad682` | `ced52adca2d9d939b0072a51e71968737a92bf8e2d06bc451544fb2e02cffcd3` |
| `metrology/sanitization.json` | Descrição da transformação sem repetir o prefixo local removido | `34c29c3fd0f464fb94fb6eb34b1230358b2cabf09e11139b6113596325eeafc6` | `5800c9a9b6bbfeb8fec06a986e38688dbf1607c3f2652d5ac3ea2038e09e34a5` |
| `metrology/evidence-manifest.json` | Atualização explícita de tamanho/hash do derivado acima | `1e92c2d9b12af0f1bd0edde11eec9e3b06a0f9c46d2dc256b0f4899e709934be` | `e7cd270b07c5b9c3e009ab729f18ac0250a6c9bd381c35107e465eca5c9acd18` |

Todos os arquivos declarados publicáveis no manifesto da metrologia foram conferidos contra tamanho e hash atuais. Atributos Git preservam whitespace de logs reais, stderr/stdout e desassemblagem; não foi feita limpeza cosmética nesses bytes para esconder falhas.

**G2–G5 permanecem bloqueados** conforme [`BCLK_READINESS.md`](../../../BCLK_READINESS.md); passar esses testes não aprova uma operação de hardware.
