#!/usr/bin/env sh
set -eu

SCRIPT_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(CDPATH='' cd -- "$SCRIPT_DIR/.." && pwd)
ASSISTANT_DIR="$REPO_ROOT/assistant"
INIT_SCRIPT="$REPO_ROOT/scripts/init-assistant.sh"
MAX_RULES_BYTES=24000

TMP_DIR=""
PASS_COUNT=0
FAIL_COUNT=0

cleanup() {
  if [ -n "$TMP_DIR" ] && [ -d "$TMP_DIR" ]; then
    rm -rf "$TMP_DIR"
  fi
}

trap cleanup EXIT INT TERM

pass() {
  PASS_COUNT=$((PASS_COUNT + 1))
  printf 'PASS: %s\n' "$1"
}

fail() {
  FAIL_COUNT=$((FAIL_COUNT + 1))
  printf 'FAIL: %s\n' "$1" >&2
}

assert_file() {
  if [ -f "$1" ]; then
    pass "$2"
  else
    fail "$2 (arquivo ausente: $1)"
  fi
}

assert_dir() {
  if [ -d "$1" ]; then
    pass "$2"
  else
    fail "$2 (diretorio ausente: $1)"
  fi
}

assert_grep() {
  pattern="$1"
  file_path="$2"
  label="$3"

  if grep -Eq "$pattern" "$file_path"; then
    pass "$label"
  else
    fail "$label (padrao '$pattern' nao encontrado em $file_path)"
  fi
}

test_canonical_structure() {
  assert_dir "$ASSISTANT_DIR" "diretorio assistant/ existe"
  assert_dir "$ASSISTANT_DIR/memory" "subpasta assistant/memory/ existe"
  assert_file "$ASSISTANT_DIR/AGENTS.md" "assistant/AGENTS.md existe"
  assert_file "$ASSISTANT_DIR/soul.md" "assistant/soul.md existe"
  assert_file "$ASSISTANT_DIR/memory.md" "assistant/memory.md existe"
  assert_file "$INIT_SCRIPT" "scripts/init-assistant.sh existe"

  if [ -x "$INIT_SCRIPT" ]; then
    pass "scripts/init-assistant.sh possui permissao de execucao"
  else
    fail "scripts/init-assistant.sh nao possui permissao de execucao"
  fi
}

test_agents_rules_contract() {
  agents_file="$ASSISTANT_DIR/AGENTS.md"
  byte_count=$(wc -c < "$agents_file" | tr -d ' ')

  if [ "$byte_count" -le "$MAX_RULES_BYTES" ]; then
    pass "assistant/AGENTS.md respeita limite de $MAX_RULES_BYTES bytes ($byte_count bytes)"
  else
    fail "assistant/AGENTS.md excede $MAX_RULES_BYTES bytes ($byte_count bytes)"
  fi

  assert_grep "Antigravity Desktop" "$agents_file" "AGENTS.md referencia Antigravity Desktop"
  assert_grep "Antigravity CLI" "$agents_file" "AGENTS.md referencia Antigravity CLI"
  assert_grep "status: skeleton" "$agents_file" "AGENTS.md verifica estado skeleton"
  assert_grep "apenas o nome" "$agents_file" "AGENTS.md define onboarding minimo (apenas nome)"
  assert_grep "silenciosamente" "$agents_file" "AGENTS.md define captura autonoma silenciosa"
  assert_grep "confirme explicitamente" "$agents_file" "AGENTS.md define feedback reativo explicito"
  assert_grep "confidenciais" "$agents_file" "AGENTS.md protege contra dados confidenciais"
  assert_grep "referência" "$agents_file" "AGENTS.md trata referencias quebradas"
}

test_skeleton_markers() {
  assert_grep "^status: skeleton$" "$ASSISTANT_DIR/soul.md" "soul.md inicia com status: skeleton"
  assert_grep '^name: ""$' "$ASSISTANT_DIR/soul.md" "soul.md inicia com name vazio"
  assert_grep "^status: skeleton$" "$ASSISTANT_DIR/memory.md" "memory.md inicia com status: skeleton"
  assert_grep 'memory/\[assunto\]\.md' "$ASSISTANT_DIR/memory.md" "memory.md referencia memory/[assunto].md"
}

test_init_script_errors() {
  if "$INIT_SCRIPT" >/dev/null 2>&1; then
    fail "init-assistant.sh deveria falhar sem argumentos"
  else
    pass "init-assistant.sh falha corretamente sem argumentos"
  fi

  if "$INIT_SCRIPT" --opcao-invalida /tmp/nao-usado >/dev/null 2>&1; then
    fail "init-assistant.sh deveria falhar com opcao invalida"
  else
    pass "init-assistant.sh falha corretamente com opcao invalida"
  fi
}

test_init_and_persistence() {
  TMP_DIR=$(mktemp -d "${TMPDIR:-/tmp}/aukai-verify.XXXXXX")
  target="$TMP_DIR/meu-assistente"

  "$INIT_SCRIPT" "$target" >/dev/null

  assert_file "$target/AGENTS.md" "init cria AGENTS.md no destino"
  assert_file "$target/soul.md" "init cria soul.md no destino"
  assert_file "$target/memory.md" "init cria memory.md no destino"
  assert_dir "$target/memory" "init cria subpasta memory/ no destino"

  if [ ! -e "$target/.agents/skills/tailscale-setup" ]; then
    pass "init local nao injeta skill de runtime tailscale-setup no core"
  else
    fail "init local nao deveria criar .agents/skills/tailscale-setup"
  fi

  # Simula assistente ja personalizado e com memoria acumulada
  printf '%s\n' "---" "status: initialized" 'name: "Aukai"' "---" > "$target/soul.md"
  printf '%s\n' "---" "status: initialized" "---" "| Projetos | memory/projetos.md |" > "$target/memory.md"
  printf '%s\n' "# Projetos" "- Aukai" > "$target/memory/projetos.md"
  printf '%s\n' "# custom-agents-marker" > "$target/AGENTS.md"

  # Reexecucao padrao deve preservar todos os arquivos
  "$INIT_SCRIPT" "$target" >/dev/null

  assert_grep 'name: "Aukai"' "$target/soul.md" "reexecucao preserva soul.md personalizado"
  assert_grep "memory/projetos.md" "$target/memory.md" "reexecucao preserva memory.md personalizado"
  assert_grep "^- Aukai$" "$target/memory/projetos.md" "reexecucao preserva arquivos em memory/"
  assert_grep "custom-agents-marker" "$target/AGENTS.md" "reexecucao padrao preserva AGENTS.md"

  # Reexecucao com --update-rules atualiza AGENTS.md e preserva persona/memoria
  "$INIT_SCRIPT" --update-rules "$target" >/dev/null

  if grep -q "custom-agents-marker" "$target/AGENTS.md"; then
    fail "--update-rules deveria atualizar AGENTS.md"
  else
    pass "--update-rules atualiza AGENTS.md com a versao mais recente"
  fi

  assert_grep 'name: "Aukai"' "$target/soul.md" "--update-rules preserva soul.md"
  assert_grep "memory/projetos.md" "$target/memory.md" "--update-rules preserva memory.md"
  assert_grep "^- Aukai$" "$target/memory/projetos.md" "--update-rules preserva memory/projetos.md"
}

main() {
  test_canonical_structure
  test_agents_rules_contract
  test_skeleton_markers
  test_init_script_errors
  test_init_and_persistence

  printf '\nResultado: %d passou, %d falhou.\n' "$PASS_COUNT" "$FAIL_COUNT"
  if [ "$FAIL_COUNT" -ne 0 ]; then
    exit 1
  fi
}

main "$@"
