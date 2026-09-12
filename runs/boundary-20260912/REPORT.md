# Ensaio de fronteira 34× / 35× / 36× — 2026-09-12

## Resultado

**Nenhuma frequência efetiva acima de 3500 MHz foi observada.** O controle positivo 30× funcionou, mas nem 34×/35× foram sustentados como alvos. Não é possível afirmar que este ensaio localizou uma fronteira exata entre 35× e 36×. Ele rejeita, nesta configuração, a hipótese de que apenas 38× fosse um candidato excessivo e 36× resolveria pelo mesmo caminho.

| Fase | Amostras válidas | Mínimo MHz | Mediana MHz | Máximo MHz |
|---|---:|---:|---:|---:|
| Stock antes | 3 | 3268 | 3298 | 3299 |
| Controle 30× | 8 | 3000 | 3000 | 3000 |
| Candidato 34× | 8 | 3204 | 3245,5 | 3276 |
| Candidato 35× | 8 | 3236 | 3266,5 | 3315 |
| Candidato 36× | 8 | 3215 | 3258,5 | 3316 |
| Stock restaurado | 4 | 3223 | 3277 | 3298 |

Fonte: [summary.json](summary.json), [journal original](experiment.jsonl) e [turbostat bruto](experiment.jsonl.turbostat.log). Unidades: MHz medidos por `turbostat Bzy_MHz` na CPU lógica 2, Busy >=80%, com descarte das janelas de transição.

## Execução reproduzível

Código usado: commit `53702ee34c8f6ec9c945c482f2fbd2ca826e675b`.

```sh
python3 scripts/controlled_turbo.py --boundary --dry-run
# Executado com autorização; altera MSRs temporariamente:
sudo python3 scripts/controlled_turbo.py --boundary --execute \
  --journal /home/lamggm/Projects/xeon-unlock-investigation/runs/boundary-20260912/experiment.jsonl
```

O journal é exclusivo: para repetir, usar NOVO nome, sem sobrescrever esta evidência. O comando concluiu com exit code 0, que indica conclusão do procedimento, **não sucesso do overclock**.

- Um worker `stress --cpu 1`, fixado com `taskset -c 2`.
- Stock 3 s → controle 30× 5 s → 34× 5 s → 35× 5 s → 36× 5 s → stock 3 s.
- Ratios iguais nos campos de 1–14 núcleos ativos de `0x1AD`/`0x1AE`, campos 15–16 preservados.
- Semáforo no bit 63 de `0x1AC`; restauração completa entre cada override.
- Software pediu predominantemente 35× em todos os candidatos e no controle.
- Não houve alteração de tensão, BCLK, EPB, governor, potência, BIOS, proteções ou CPUs online pelo controlador.
- Carga de fundo não foi eliminada; havia aproximadamente 10,7% de CPU busy na observação anterior. Nenhum `cc1`, `cc1plus`, `stress`, `stress-ng` ou `fossilize_replay` ativo naquele preflight. O antigo container `/fun04-suite-build` não existia mais; nenhum container foi pausado ou interrompido neste ensaio.

## Segurança e validação

- Pico observado: **55 °C**.
- Contadores de throttling iguais à referência em todas as amostras; nenhum status térmico ativo observado.
- [Janela do kernel](kernel-window.jsonl): aviso de escrita MSR com `CPU_OUT_OF_SPEC`; nenhum MCE ou evento térmico registrado nesse intervalo. Taint agregado observado após o ensaio: `12292`; não atribuir todos os bits a este teste nem confundir restauração de MSRs com limpeza do histórico.
- Quatro restaurações reportadas sem erro; [auditoria independente posterior](msrs-after.json) igual à [anterior](msrs-before.json) nos MSRs de capacidade, OC Lock, semáforo e tabelas.
- Nenhum processo `stress`, `stress-ng` ou `turbostat` permaneceu após a coleta.
- Saída de `stress` reportou conclusão normal nas seis fases. **Não é uma carga com verificação de resultado aritmético**; estabilidade computacional não foi comprovada.
- Testes sem acesso ao hardware: 22 testes do controlador original, 6 específicos do controlado, 2 da fronteira e 16 proteções legadas reexecutadas contra o módulo controlado atual. Logs `tests-*.txt`; evidências RED preservadas separadamente.
- Proteções continuam limitadas por sistema operacional não real-time, I/O bloqueado, SIGKILL e hard hang. Nenhuma promessa de segurança absoluta.

## Interpretação e próxima trilha

A resposta de 30× prova um limitador inferior aplicado, não uma licença para aumentar o teto. Os resultados 34×/35×/36× permaneceram próximos do stock sob este ambiente; o limite efetivo adicional ainda não foi identificado. Não culpar automaticamente fusíveis, microcódigo, AVX ou driver sem evidência específica.

Não repetir ratios aleatórios nem elevar carga multicore. Próxima trilha é validar, em fonte para `06_4F`, consultas específicas da mailbox `0x150` e sua semântica; o GET `0x1C` do Linux é uma referência de consulta, não unlock. Nenhuma consulta foi enviada nesta rodada. Antes de BCLK, identificar fisicamente PLL e domínios afetados; esta placa HM55 não herda automaticamente receitas X99/C232.
