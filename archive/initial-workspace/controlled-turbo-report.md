# Xeon E5-2690 v4 — teste controlado de 30× e 38×

## Resultado

O override reduziu efetivamente a frequência para 30×, mas 38× não elevou o clock acima do teto original. Esse mecanismo, nesta configuração, não demonstrou desbloqueio de turbo. Isso não identifica uma implementação específica de fusível nem prova a impossibilidade de outros métodos.

## Medição real

Um único worker de `stress`, fixado na CPU lógica 2. Medição por `turbostat Bzy_MHz` em intervalos de 0,5 s. Foram excluídas amostras de transição, de outros CPUs e de CPU2 com Busy% inferior a 80%.

| Fase | Duração | Faixa efetiva (MHz) | Mediana (MHz) | Amostras válidas |
|---|---:|---:|---:|---:|
| Original antes | 3 s | 3216–3262 | 3259 | 3 |
| Controle 30× | 5 s | 2999–3000 | 3000 | 8 |
| Candidato 38× | 5 s | 3221–3358 | 3317 | 8 |
| Original restaurado | 3 s | 3240–3359 | 3325 | 4 |

O controle de 30× foi obedecido apesar de o sistema solicitar predominantemente 35× em IA32_PERF_CTL da CPU2. A tentativa de 38× só foi executada após esse controle passar. Os registros aceitaram 38× e o semáforo, mas a frequência efetiva permaneceu na faixa original.

## Escopo e restauração

- Limites para contagem ativa de 1–14 núcleos modificados em 0x1AD/0x1AE; campos 15–16 preservados.
- Ativação temporária por 0x1AC[63]; nenhuma escrita em 0x1AF ou PERF_CTL.
- Tensão, BCLK, limites de potência, BIOS, governor, CPUs online e proteções térmicas não foram alterados.
- Originais restaurados entre fases e ao final: `0x1AC=0`, `0x1AD=0x2020202020212323`, `0x1AE=0x2020202020202020`.
- Uma execução independente de `sudo python3 /home/lamggm/.hermes/workspaces/xeon-unlock-investigation/read_clock_msrs.py` confirmou esses três valores depois do teste.
- Nenhum PID pertencente aos processos lançados pelo controlador permanecia presente na verificação final.

## Segurança e limites da conclusão

- Pico em toda a telemetria: **54 °C**. Corte configurado em 98 °C, preflight abaixo de 90 °C.
- Nenhum incremento observado nos contadores de throttling. As quatro fases de stress terminaram com sucesso.
- Na fase candidata, os indicadores ativos registrados de 0x690 foram below_p1 e below_os_request. O registrador tem escopo de pacote; esses flags não identificam exclusivamente a causa de limitação da CPU2.
- O journal do kernel, entre epochs 1789238990 e 1789239011, mostrou aviso de escrita em MSR não reconhecido e CPU_OUT_OF_SPEC. Não mostrou MCE, hardware error, lockup ou evento térmico nesse intervalo. Restaurar os registradores não remove o taint do kernel.
- Ensaio curto, não validação prolongada de estabilidade nem teste auto-verificável de exatidão computacional. `stress` concluiu sem erro reportado.
- O pedido de 35× do driver, isoladamente, não prova um teto rígido: gerações posteriores a Sandy Bridge podem escolher turbo suportado acima do pedido de software. Não foi alterado PERF_CTL para tentar contornar o driver.

## Artefatos

Diretório: `/home/lamggm/.hermes/workspaces/xeon-unlock-investigation`

- Controlador: `controlled_turbo.py`; padrão `--dry-run`, execução explícita `--execute`.
- Checks: `checks_controlled_turbo.py` — 6 testes passaram, incluindo fixtures sintéticas e falhas de escrita/restauração.
- Regressões de segurança executadas contra o novo módulo: 9 testes passaram, incluindo subprocesso benigno real para máscara de sinais. Total: 15 testes.
- Journal: `controlled-turbo-58c0484836584996ac1be81abf530f56.jsonl`.
- Resumo: `controlled-turbo-58c0484836584996ac1be81abf530f56.summary.json`.
- Telemetria bruta: `controlled-turbo-58c0484836584996ac1be81abf530f56.jsonl.turbostat.log`.
- Saída do stress: `controlled-turbo-58c0484836584996ac1be81abf530f56.jsonl.stress.log`.

## Base documental

Intel SDM rev071: Table 2-38/06_4FH inclui as interfaces da Table 2-36. Semáforo 0x1AC[63] na Table 2-38; clipping 0x690 na Table 2-36. A nota de override garante limites inferiores; superiores dependem de CPU/plataforma.

https://kib.kiev.ua/x86docs/Intel/SDMs/335592-071.pdf

Documentação de Turbo P-states Support:

https://docs.kernel.org/admin-guide/pm/intel_pstate.html
