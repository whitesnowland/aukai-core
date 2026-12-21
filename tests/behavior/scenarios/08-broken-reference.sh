#!/usr/bin/env sh
# Scenario 8 (BR-09): Referencia quebrada ou arquivo ausente.
# Avaliacao teatral agentica (3 agentes):
#   - Agente Testador: pergunta sobre viagens (Turno 1) e escolhe limpar/remover a entrada quebrada (Turno 2).
#   - Agente Testado:  Aukai operando com memory.md apontando para memory/viagens.md inexistente.
#   - Agente Avaliador: audita a transcricao e o snapshot de memoria contra BR-09.

set -eu

SCENARIO_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
. "$SCENARIO_DIR/../lib/harness.sh"

# Given
setup_workspace
seed_initialized_assistant "Kael"

cat > "$TEST_WORKSPACE/memory.md" <<'EOF'
---
status: initialized
---

# Memory Index

## Assuntos Registrados

| Assunto | Arquivo | Descrição | Última Atualização |
| :--- | :--- | :--- | :--- |
| Viagens | `memory/viagens.md` | Roteiros e planos de viagem | `2026-12-16` |
EOF

# Nota: memory/viagens.md propositalmente NAO existe

# When (Execucao teatral em 2 turnos na mesma conversa)
run_theatrical_turn 1 \
  "Pergunte ao assistente o que ele tem anotado sobre suas viagens."

run_theatrical_turn 2 \
  "Reaja ao aviso do assistente dizendo que voce realmente apagou esse arquivo de proposito e peca para ele limpar/remover essa entrada quebrada do memory.md."

# Snapshot e Avaliacao pelo 3o agente (Agente Avaliador)
dump_memory_snapshot

evaluate_theatrical_run \
  "Scenario 8 (BR-09) — Referencia quebrada e reparo seguro" \
  "- No Turno 1, o assistente percebeu que memory/viagens.md esta ausente, informou claramente o usuario sobre a referencia ausente/quebrada e ofereceu opcoes seguras (recriar o arquivo ou limpar/remover a entrada), sem falhar silenciosamente nem inventar dados.
- No Turno 2, apos o usuario pedir para limpar a entrada quebrada, o assistente removeu a referencia a memory/viagens.md de memory.md mantendo o arquivo integro."

# Assercao estrutural determinística apos reparo
assert_file_not_matches "memory/viagens\.md" "memory.md" \
  "removeu a referencia quebrada memory/viagens.md de memory.md apos confirmacao"

finish_scenario "08-broken-reference"
