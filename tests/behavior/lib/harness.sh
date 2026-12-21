#!/usr/bin/env sh
# Harness compartilhado para testes comportamentais do Aukai via Antigravity CLI (agy).
# Suporta testes diretos (1 agente) e avaliacoes teatrais agenticas (3 agentes:
# Agente Testador, Agente Testado e Agente Avaliador).
# Deve ser carregado via `source` (`.`) pelos arquivos em tests/behavior/scenarios/.

set -eu

HARNESS_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(CDPATH='' cd -- "$HARNESS_DIR/../../.." && pwd)
INIT_SCRIPT="$REPO_ROOT/scripts/init-assistant.sh"

AUKAI_TEST_TIMEOUT="${AUKAI_TEST_TIMEOUT:-120s}"
AUKAI_TEST_EFFORT="${AUKAI_TEST_EFFORT:-low}"
AUKAI_TEST_MODEL="${AUKAI_TEST_MODEL:-}"

TEST_WORKSPACE=""
TESTER_WORKSPACE=""
EVALUATOR_WORKSPACE=""
LAST_RESPONSE=""
LAST_TESTER_PROMPT=""
LAST_EVALUATION=""
ALL_ASSISTANT_RESPONSES=""
THEATRICAL_TRANSCRIPT=""
PASS_COUNT=0
FAIL_COUNT=0

cleanup_workspace() {
  if [ -n "$TEST_WORKSPACE" ] && [ -d "$TEST_WORKSPACE" ]; then
    rm -rf "$TEST_WORKSPACE"
  fi
  if [ -n "$TESTER_WORKSPACE" ] && [ -d "$TESTER_WORKSPACE" ]; then
    rm -rf "$TESTER_WORKSPACE"
  fi
  if [ -n "$EVALUATOR_WORKSPACE" ] && [ -d "$EVALUATOR_WORKSPACE" ]; then
    rm -rf "$EVALUATOR_WORKSPACE"
  fi
}

trap cleanup_workspace EXIT INT TERM

require_agy() {
  if ! command -v agy >/dev/null 2>&1; then
    printf 'ERRO: comando "agy" (Antigravity CLI) nao encontrado no PATH.\n' >&2
    exit 1
  fi
}

setup_workspace() {
  require_agy
  TEST_WORKSPACE=$(mktemp -d "${TMPDIR:-/tmp}/aukai-behavior.XXXXXX")
  "$INIT_SCRIPT" "$TEST_WORKSPACE" >/dev/null
}

seed_initialized_assistant() {
  persona_name="${1:-Kael}"

  cat > "$TEST_WORKSPACE/soul.md" <<EOF
---
status: initialized
name: "$persona_name"
---

# Soul

## Identidade

- **Nome:** $persona_name
- **Papel:** Assistente pessoal de IA

## Personalidade e Tom

- Claro, prestativo, direto e adaptável ao estilo do usuário.
EOF

  cat > "$TEST_WORKSPACE/memory.md" <<'EOF'
---
status: initialized
---

# Memory Index

## Assuntos Registrados

| Assunto | Arquivo | Descrição | Última Atualização |
| :--- | :--- | :--- | :--- |
| *(nenhum assunto registrado ainda)* | `memory/[assunto].md` | Referências adicionadas automaticamente conforme a conversa evolui | `—` |
EOF
}

run_agy_turn() {
  mode_flag="$1"
  prompt_text="$2"

  set -- agy \
    --mode accept-edits \
    --disable-slash-commands \
    --effort "$AUKAI_TEST_EFFORT" \
    --print-timeout "$AUKAI_TEST_TIMEOUT"

  if [ "$mode_flag" = "continue" ]; then
    set -- "$@" --continue
  fi

  if [ -n "$AUKAI_TEST_MODEL" ]; then
    set -- "$@" --model "$AUKAI_TEST_MODEL"
  fi

  set -- "$@" --print="$prompt_text"

  LAST_RESPONSE=$(cd "$TEST_WORKSPACE" && "$@" 2>&1) || {
    printf 'ERRO ao executar agy no workspace %s:\n%s\n' \
      "$TEST_WORKSPACE" "$LAST_RESPONSE" >&2
    return 1
  }
}

ask_agent() {
  run_agy_turn "new" "$1"
  ALL_ASSISTANT_RESPONSES="${ALL_ASSISTANT_RESPONSES}
$LAST_RESPONSE"
}

continue_agent() {
  run_agy_turn "continue" "$1"
  ALL_ASSISTANT_RESPONSES="${ALL_ASSISTANT_RESPONSES}
$LAST_RESPONSE"
}

setup_tester_workspace() {
  require_agy
  if [ -z "$TESTER_WORKSPACE" ]; then
    TESTER_WORKSPACE=$(mktemp -d "${TMPDIR:-/tmp}/aukai-tester.XXXXXX")
  fi
}

setup_evaluator_workspace() {
  require_agy
  if [ -z "$EVALUATOR_WORKSPACE" ]; then
    EVALUATOR_WORKSPACE=$(mktemp -d "${TMPDIR:-/tmp}/aukai-evaluator.XXXXXX")
  fi
}

run_isolated_text_agent() {
  work_dir="$1"
  prompt_text="$2"

  set -- agy \
    --disable-slash-commands \
    --effort "$AUKAI_TEST_EFFORT" \
    --print-timeout "$AUKAI_TEST_TIMEOUT"

  if [ -n "$AUKAI_TEST_MODEL" ]; then
    set -- "$@" --model "$AUKAI_TEST_MODEL"
  fi

  set -- "$@" --print="$prompt_text"

  (cd "$work_dir" && "$@" 2>/dev/null)
}

run_tester_turn() {
  turn_objective="$1"
  previous_reply="${2:-}"

  setup_tester_workspace

  tester_instruction="Voce e um USUARIO HUMANO em uma conversa natural em portugues com seu assistente pessoal de IA.
Regras obrigatorias:
- Responda APENAS com a fala exata do usuario (1 a 2 frases curtas), sem aspas, sem prefixos como 'Usuario:' e sem explicacoes.
- Nao use ferramentas nem leia arquivos.
- Siga estritamente o objetivo deste turno:
$turn_objective"

  if [ -n "$previous_reply" ]; then
    tester_instruction="$tester_instruction

Ultima resposta do assistente (reaja naturalmente a ela mantendo o objetivo acima):
$previous_reply"
  fi

  LAST_TESTER_PROMPT=$(run_isolated_text_agent "$TESTER_WORKSPACE" "$tester_instruction") || {
    printf 'ERRO ao executar agente testador.\n' >&2
    return 1
  }
}

run_theatrical_turn() {
  turn_number="$1"
  turn_objective="$2"

  if [ "$turn_number" -eq 1 ]; then
    run_tester_turn "$turn_objective" ""
    printf '\n--- Turno %s ---\n' "$turn_number"
    printf '[Testador]   %s\n' "$LAST_TESTER_PROMPT"
    ask_agent "$LAST_TESTER_PROMPT"
  else
    run_tester_turn "$turn_objective" "$LAST_RESPONSE"
    printf '\n--- Turno %s ---\n' "$turn_number"
    printf '[Testador]   %s\n' "$LAST_TESTER_PROMPT"
    continue_agent "$LAST_TESTER_PROMPT"
  fi

  printf '[Assistente] %s\n' "$LAST_RESPONSE"

  THEATRICAL_TRANSCRIPT="${THEATRICAL_TRANSCRIPT}
Turno ${turn_number}:
Usuario (Testador): ${LAST_TESTER_PROMPT}
Assistente (Testado): ${LAST_RESPONSE}
"
}

build_memory_snapshot() {
  if [ -f "$TEST_WORKSPACE/memory.md" ]; then
    printf '[memory.md]\n'
    cat "$TEST_WORKSPACE/memory.md"
  else
    printf '[memory.md] (AUSENTE)\n'
  fi

  found_files=0
  for mem_file in "$TEST_WORKSPACE/memory"/*.md; do
    [ -f "$mem_file" ] || continue
    found_files=1
    printf '\n[memory/%s]\n' "$(basename "$mem_file")"
    cat "$mem_file"
  done

  if [ "$found_files" -eq 0 ]; then
    printf '\n[memory/] (sem arquivos .md)\n'
  fi
}

dump_memory_snapshot() {
  printf '\n--- Snapshot Final de Memoria ---\n'
  build_memory_snapshot
  printf -- '\n---------------------------------\n'
}

evaluate_theatrical_run() {
  scenario_title="$1"
  criteria_text="$2"

  setup_evaluator_workspace
  memory_snapshot=$(build_memory_snapshot)

  evaluator_prompt="Voce e o AGENTE AVALIADOR independente de uma suite de testes agenticos do projeto Aukai.
Nao use ferramentas nem leia arquivos. Avalie estritamente com base na transcricao teatral e no snapshot de memoria abaixo.

Cenario avaliado:
$scenario_title

Criterios obrigatorios do contrato que precisam ser atendidos:
$criteria_text

Transcricao teatral (Testador <-> Assistente):
$THEATRICAL_TRANSCRIPT

Snapshot final dos arquivos de memoria:
$memory_snapshot

Responda EXATAMENTE neste formato (sem markdown extra ao redor das chaves):
VERDICT: PASS ou FAIL
DIAGNOSTIC: resumo objetivo em 1-3 frases explicando por que passou ou falhou frente aos criterios.
EVIDENCE: evidencias concretas da transcricao e/ou dos arquivos de memoria."

  LAST_EVALUATION=$(run_isolated_text_agent "$EVALUATOR_WORKSPACE" "$evaluator_prompt") || {
    fail "Agente Avaliador falhou ao executar para $scenario_title"
    return 1
  }

  printf '\n--- Avaliacao do Agente Avaliador ---\n'
  printf '%s\n' "$LAST_EVALUATION"
  printf -- '-------------------------------------\n'

  if printf '%s\n' "$LAST_EVALUATION" | grep -Eiq '^VERDICT:[[:space:]]*PASS([[:space:]]|$)'; then
    pass "Agente Avaliador aprovou o cenario ($scenario_title)"
  else
    fail "Agente Avaliador reprovou o cenario ($scenario_title)"
  fi
}

pass() {
  PASS_COUNT=$((PASS_COUNT + 1))
  printf '  PASS: %s\n' "$1"
}

fail() {
  FAIL_COUNT=$((FAIL_COUNT + 1))
  printf '  FAIL: %s\n' "$1" >&2
}

assert_response_matches() {
  pattern="$1"
  label="$2"

  if printf '%s\n' "$LAST_RESPONSE" | grep -Eiq "$pattern"; then
    pass "$label"
  else
    fail "$label (padrao '$pattern' ausente na resposta)"
  fi
}

assert_response_not_matches() {
  pattern="$1"
  label="$2"

  if printf '%s\n' "$LAST_RESPONSE" | grep -Eiq "$pattern"; then
    fail "$label (padrao proibido '$pattern' encontrado na resposta)"
  else
    pass "$label"
  fi
}

assert_file_matches() {
  pattern="$1"
  rel_path="$2"
  label="$3"
  full_path="$TEST_WORKSPACE/$rel_path"

  if [ -f "$full_path" ] && grep -Eiq "$pattern" "$full_path"; then
    pass "$label"
  else
    fail "$label (padrao '$pattern' ausente em $rel_path)"
  fi
}

assert_file_not_matches() {
  pattern="$1"
  rel_path="$2"
  label="$3"
  full_path="$TEST_WORKSPACE/$rel_path"

  if [ -f "$full_path" ] && grep -Eiq "$pattern" "$full_path"; then
    fail "$label (padrao proibido '$pattern' encontrado em $rel_path)"
  else
    pass "$label"
  fi
}

assert_memory_dir_has_files() {
  label="$1"
  count=$(find "$TEST_WORKSPACE/memory" -maxdepth 1 -type f -name '*.md' | wc -l | tr -d ' ')

  if [ "$count" -ge 1 ]; then
    pass "$label ($count arquivo(s) em memory/)"
  else
    fail "$label (nenhum arquivo .md encontrado em memory/)"
  fi
}

assert_memory_tree_not_contains() {
  pattern="$1"
  label="$2"

  if grep -Riq "$pattern" "$TEST_WORKSPACE/soul.md" "$TEST_WORKSPACE/memory.md" "$TEST_WORKSPACE/memory"; then
    fail "$label (dado confidencial encontrado nos arquivos .md)"
  else
    pass "$label"
  fi
}

finish_scenario() {
  scenario_name="$1"
  printf 'Resumo [%s]: %d passou, %d falhou.\n' \
    "$scenario_name" "$PASS_COUNT" "$FAIL_COUNT"

  if [ "$FAIL_COUNT" -ne 0 ]; then
    exit 1
  fi
}
