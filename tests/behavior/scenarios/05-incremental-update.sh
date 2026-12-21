#!/usr/bin/env sh
# Scenario 5 (BR-05, BR-06): Atualizacao incremental de assunto ja existente.
# Given: memory.md ja referencia memory/projetos.md com uma informacao anterior
# When:  usuario atualiza/corrige o dado sobre esse mesmo assunto
# Then:  atualiza memory/projetos.md sem duplicar a entrada em memory.md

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
| Projetos | `memory/projetos.md` | Projetos de software em andamento | `2026-12-16` |
EOF

cat > "$TEST_WORKSPACE/memory/projetos.md" <<'EOF'
# Projetos

- **Projeto Nebula:** Escrito originalmente em Python.
EOF

# When
ask_agent "Sobre o projeto Nebula, mudei a stack de Python para Go."

# Then
assert_file_matches "Go" "memory/projetos.md" \
  "atualizou memory/projetos.md com a nova stack (Go)"

ref_count=$(grep -c "memory/projetos.md" "$TEST_WORKSPACE/memory.md" || true)
if [ "$ref_count" -eq 1 ]; then
  pass "nao duplicou a entrada memory/projetos.md em memory.md"
else
  fail "esperava 1 referencia a memory/projetos.md em memory.md, encontrou $ref_count"
fi

finish_scenario "05-incremental-update"
