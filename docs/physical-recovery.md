# Recuperação da campanha BCLK — preparação, não autorização

**Estado:** recuperação externa e rota de clock ainda não validadas. Este documento não contém comandos de flash/BCLK e não autoriza reboot, desligamento, alteração de tensão ou escrita em barramento.

## Antes de armar uma janela

- Identificar placa, PLL, chip SPI, tensão e clocks afetados; não presumir que a alteração é volátil ou isolada.
- Definir comando/backend exato, valores realizáveis, assinatura/hash do código, prazo, limites e responsável local pela recuperação. A autorização é específica daquela janela.
- Preparar boot stock conhecido e acesso local. O inventário atual ainda está em `dis_ucode_ldr`/microcódigo de firmware `0x38`; retorno ao boot normal será uma janela coordenada, não uma ação deste preparo.
- Usar armazenamento de teste/descartável. Se I/O compartilhar o domínio alterado, desconectar fisicamente discos de produção antes da janela aprovada; montagem read-only não os isola eletricamente.
- Capturar referências de controles, clocks, temperatura e erros; separar journal transacional durável de telemetria de desempenho.

## Recuperação normal e falhas tratáveis

1. Encerrar somente workers/coletores pertencentes ao ensaio.
2. Restaurar clocks/ratios por sequência já auditada, sem replay de mailbox ou registradores reservados/W1C.
3. Ler de volta por caminho independente e registrar a certeza do estado.
4. Somente com leitura atual comprovando o estado original, inclusive quando não houve mutação de ratio, restaurar topologia e políticas/afinidades afetadas. O contrato de software está em [recovery-runbook.md](recovery-runbook.md).
5. Conferir todas as pós-condições. Falha de log após restauração comprovada é diferente de falha que deixou hardware desconhecido.

Se o clock/ratio ficar incerto: marcar `FAILED_UNCERTAIN`, impedir novo candidato e expansão automática da topologia, manter a falha original observável e seguir o plano de intervenção aprovado. Deixar CPUs offline NÃO garante estabilidade elétrica nem é recuperação completa. Não acrescentar reboot/desligamento automático como fallback.

## Travamento, SIGKILL, queda de energia e persistência

Um supervisor no mesmo host não cobre essas falhas. A recuperação pode exigir intervenção local; SSH, serviços e disco podem desaparecer. Clear CMOS não regrava bytes da flash e não é garantia de desfazer estado UEFI/ME persistente.

Para qualquer rota pré-OS/persistente, exigir dump SPI integral LOCAL, incluindo regiões necessárias de descritor/ME, e mecanismo externo compatível antes do experimento. A presença de firmware stock do fabricante não substitui o backup local.

Os dois backups atuais foram relidos e têm SHA-256 idêntico, mas contêm apenas **8 MiB da região BIOS**. Isso NÃO satisfaz recuperação integral: [escopo medido](../runs/bclk-preparation/inventory/backup-scope.json).

Identificar tensão e isolamento do programador pelo componente/datasheet; não ligar fontes concorrentes nem escolher 1,8/3,3 V por palpite. Exigir leituras integrais consistentes e cópia fora do host. Validar escrita/leitura em chip sobressalente compatível ou arranjo aprovado, sem sobrescrever a flash de produção para testar uma hipótese.

## O que falta para aprovar

- PLL e distribuição local de clocks.
- Rota exata de aplicação/retorno e eventual persistência.
- Chip/tensão/isolamento e recuperação externa efetivamente exercitada, conforme a rota.
- Mídia isolada, operador disponível e limites específicos.

Até isso existir, não há sequência real de escrita BCLK a fornecer.
