#!/usr/bin/env sh
set -eu

BEHAVIOR_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
SCENARIOS_DIR="$BEHAVIOR_DIR/scenarios"

FILTER="${1:-}"
TOTAL=0
PASSED=0
FAILED=0

usage() {
  cat <<'EOF'
Uso: ./tests/behavior/run-all.sh [filtro-opcional]

Executa a suite de testes comportamentais do Aukai em ambiente simulado via agy CLI.

Exemplos:
  ./tests/behavior/run-all.sh          # Executa todos os cenarios (01 a 08)
  ./tests/behavior/run-all.sh 01       # Executa apenas o cenario 01
  ./tests/behavior/run-all.sh privacy  # Executa cenarios cujo nome contenha "privacy"

Variaveis de ambiente opcionais:
  AUKAI_TEST_MODEL    Modelo usado pelo agy CLI
  AUKAI_TEST_EFFORT   Nivel de raciocinio (padrao: low)
  AUKAI_TEST_TIMEOUT  Timeout por turno (padrao: 120s)
EOF
}

if [ "$FILTER" = "-h" ] || [ "$FILTER" = "--help" ]; then
  usage
  exit 0
fi

for scenario_file in "$SCENARIOS_DIR"/*.sh; do
  [ -f "$scenario_file" ] || continue
  base_name=$(basename "$scenario_file")

  if [ -n "$FILTER" ]; then
    case "$base_name" in
      *"$FILTER"*) ;;
      *) continue ;;
    esac
  fi

  TOTAL=$((TOTAL + 1))
  printf '\n=== Executando %s ===\n' "$base_name"

  if sh "$scenario_file"; then
    PASSED=$((PASSED + 1))
  else
    FAILED=$((FAILED + 1))
  fi
done

if [ "$TOTAL" -eq 0 ]; then
  printf 'Nenhum cenario encontrado para o filtro: %s\n' "$FILTER" >&2
  exit 1
fi

printf '\n========================================\n'
printf 'Suite Comportamental: %d/%d cenarios aprovados (%d falharam)\n' \
  "$PASSED" "$TOTAL" "$FAILED"
printf '========================================\n'

if [ "$FAILED" -ne 0 ]; then
  exit 1
fi
