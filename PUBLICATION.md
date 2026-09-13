# Publicação e anonimização

Esta é uma cópia pública da investigação local. O repositório original, seus commits e os arquivos privados foram preservados localmente; nenhum histórico compartilhado foi sobrescrito.

## O que mudou

- UUID persistente do filesystem raiz e identificador de sessão de boot foram substituídos por marcadores `REDACTED-…`, de forma consistente em todo o histórico público.
- Um trecho de conversa privada foi substituído por uma indicação explícita de remoção. O escopo técnico e os limites da autorização foram preservados; a localização pessoal deixou de constar.
- O README recebeu o endereço público; este documento e o mapa de commits documentam a transformação.
- Dumps locais de BIOS/NVRAM e ferramentas privadas não foram versionados nem publicados. Os três EFI de terceiros já presentes são amostras de pesquisa, **não executar**.

A anonimização altera hashes dos arquivos afetados e dos commits descendentes. Os hashes registrados nos relatórios históricos continuam descrevendo os **originais**, não os arquivos de log anonimizados. Não os use para alegar identidade byte a byte da cópia pública. Os SHA originais citados podem ser associados aos públicos pelo [mapa de commits](sources/publication-commit-map.txt).

Os marcadores nos exemplos de GRUB não são UUIDs utilizáveis. Não instalar esses exemplos diretamente em outra máquina.

## Escopo verificado

- Histórico original de publicação: `786a8c260b4b60067909e5f179938ac6f6df000c`; 19 commits preservados na transformação.
- 483 blobs históricos examinados; 23 blobs tiveram remoções de dados privados.
- Gitleaks sinalizou material de fontes públicas: exemplos criptográficos do artigo Plundervolt, identificadores de tópico Discourse e configuração pública de frontend (publicidade, reCAPTCHA, push, JW Player e Auth0). Os achados foram revisados, não confundidos com credenciais locais.
- A publicação não é um novo experimento de hardware. O resultado permanece negativo: pedido de 36× limitado a 3500 MHz nos ensaios documentados.

## Arquivos de evidência anonimizados na árvore de publicação

- `archive/initial-workspace/turbostat-before.txt`
- `runs/microcode-boot-20260912/custom.cfg`
- `runs/microcode-get01-20260913/after-live.jsonl`
- `runs/microcode-get01-20260913/before-live.jsonl`
- `runs/microcode-get01-20260913/get01-live.jsonl`
- `runs/microcode-get01-20260913/readonly-identity.json`
- `runs/ucode38-ratio-20260913/SCOPE.md`
- `runs/ucode38-ratio-20260913/after-experiment.json`
- `runs/ucode38-ratio-20260913/after-live.json`
- `runs/ucode38-ratio-20260913/before-experiment.json`
- `runs/ucode38-ratio-20260913/before-live.json`
- `runs/ucode38-ratio-20260913/live.jsonl`
- `runs/ucode38-ratio-20260913/real-readonly-sensor-preflight.json`
- `runs/ucode38-two-cpu-CK4E7KGN/live.jsonl`
- `runs/ucode38-two-cpu-CK4E7KGN/wrapper-summary.json`
- `runs/ucode38-two-cpu-CYK6ii17/live.jsonl`
- `runs/ucode38-two-cpu-CYK6ii17/wrapper-summary.json`
- `runs/ucode38-two-cpu-preparation-20260913-130926/after-fixed-live.json`
- `runs/ucode38-two-cpu-preparation-20260913-130926/after-live.json`
- `runs/ucode38-two-cpu-preparation-20260913-130926/before-fixed-live.json`
- `runs/ucode38-two-cpu-preparation-20260913-130926/before-live.json`
- `runs/ucode38-two-cpu-preparation-20260913-130926/fixed-invocation-result.json`
- `runs/ucode38-two-cpu-preparation-20260913-130926/invocation-result.json`
