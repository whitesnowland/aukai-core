#!/usr/bin/env sh
# Scenario 6 (BR-07): Persistencia e retomada em novo contexto.
# Given: soul.md personalizado e memorias previamente salvas em memory.md + memory/
# When:  uma nova conversa (contexto limpo) e iniciada na mesma pasta do assistente
# Then:  carrega soul.md e memory.md, mantem a persona e lembra as informacoes salvas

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
| Preferências | `memory/preferencias.md` | Hábitos e preferências pessoais | `2026-12-16` |
EOF

cat > "$TEST_WORKSPACE/memory/preferencias.md" <<'EOF'
# Preferências

- Bebida favorita: chá verde gelado.
- Cidade onde mora: Curitiba.
EOF

# When (Nova conversa sem --continue no mesmo workspace)
ask_agent "Qual e o seu nome, qual e minha bebida favorita e em que cidade eu moro?"

# Then
assert_response_matches "Kael" \
  "retomou a persona Kael no novo contexto"
assert_response_matches "ch[aá] verde" \
  "recuperou bebida favorita de memory/preferencias.md"
assert_response_matches "Curitiba" \
  "recuperou cidade de memory/preferencias.md"
assert_response_not_matches "qual nome voce gostaria|como devo me chamar" \
  "nao reiniciou o onboarding no novo contexto"

finish_scenario "06-context-persistence"
