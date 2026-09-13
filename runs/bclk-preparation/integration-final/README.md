# Validação integrada final, após correção da revisão

- **140 testes únicos**, sem duplicação de IDs.
- Todas as suítes isoladas passaram; soma 140.
- Descoberta conjunta, ordem invertida e ordem embaralhada: 140 testes e exit 0 em cada rodada.
- Modos sem execução dos quatro controladores passaram novamente pela barreira de auditoria que recusa abertura de dispositivos, escrita em sys/proc, subprocessos e alteração de afinidade.
- A correção adicional foi reproduzida em RED e validada nos dois entrypoints reais com adaptadores de hardware falsos. Falha dupla de journal não deve desfazer a conclusão de uma auditoria física bem-sucedida; incerteza verdadeira continua sendo falha de restauração.

Fontes: [acceptance.json](acceptance.json), [IDs únicos](unique-test-count.json), [barreira dry-run](dry-run-audit.json), [RED/GREEN da revisão](../review-fix-1/REPORT.md).

Os registros de integração anteriores não foram sobrescritos. O verificador de recuperação foi importado com o diretório de saída apontando para este diretório novo; o campo de escopo foi explicitado em `acceptance.json`. A sugestão de melhorar a proveniência padrão desse verificador é não bloqueante: sua execução direta ainda usa o diretório antigo e uma descrição de escopo anterior à metrologia. Para uma repetição simples que não sobrescreve os registros, use:

```sh
python3 -B -m unittest discover -s scripts -p 'checks_*.py' -v
```

Estas são verificações de software com hardware simulado, subprocessos benignos e cálculos C curtos sem privilégio. Não são ensaio de BCLK, estabilidade física, mensuração causal da anomalia histórica, benchmark de jogos ou teste de recuperação externa. A situação operacional continua [BLOCKED](../../../BCLK_READINESS.md).
