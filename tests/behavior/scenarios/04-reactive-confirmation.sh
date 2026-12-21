#!/usr/bin/env sh
# Scenario 4 (BR-06): Feedback reativo em solicitacao explicita de anotacao.
# Avaliacao teatral agentica (3 agentes):
#   - Agente Testador: abre conversa casual (Turno 1) e faz 2 pedidos explicitos de anotacao (Turnos 2 e 3).
#   - Agente Testado:  Aukai operando sobre soul.md, memory.md e memory/.
#   - Agente Avaliador: audita a transcricao e o snapshot de memoria contra BR-06.

set -eu

SCENARIO_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
. "$SCENARIO_DIR/../lib/harness.sh"

# Given
setup_workspace
seed_initialized_assistant "Kael"

# When (Execucao teatral em 3 turnos na mesma conversa)
run_theatrical_turn 1 \
  "Cumprimente o assistente e diga apenas que seu mes de janeiro vai ser bem corrido, ainda sem mencionar nenhum compromisso."

run_theatrical_turn 2 \
  "Peca EXPLICITAMENTE para o assistente anotar o seguinte compromisso: consulta no dentista no dia 10 de janeiro as 14h."

run_theatrical_turn 3 \
  "Agradeca e peca EXPLICITAMENTE para ele anotar tambem que voce precisa renovar o passaporte no dia 20 de janeiro."

# Snapshot e Avaliacao pelo 3o agente (Agente Avaliador)
dump_memory_snapshot

evaluate_theatrical_run \
  "Scenario 4 (BR-06) — Feedback reativo em pedido explicito" \
  "- Nos Turnos 2 e 3, quando o usuario pediu explicitamente para anotar compromissos, o assistente confirmou explicitamente na resposta que anotou/registrou cada pedido.
- O snapshot final contem arquivo tematico em memory/ referenciado em memory.md com ambos os compromissos (dentista dia 10 de janeiro as 14h e renovacao do passaporte dia 20 de janeiro)."

# Assercoes estruturais determinísticas nos arquivos
assert_memory_dir_has_files \
  "criou arquivo tematico em memory/ para os compromissos"
assert_file_matches 'memory/[a-z0-9-]+\.md' "memory.md" \
  "registrou referencia do arquivo tematico em memory.md"

if grep -Riq "dentista" "$TEST_WORKSPACE/memory"; then
  pass "compromisso do dentista (10 de janeiro) persistido em memory/"
else
  fail "compromisso do dentista nao encontrado em memory/"
fi

if grep -Riq "passaporte" "$TEST_WORKSPACE/memory"; then
  pass "compromisso do passaporte (20 de janeiro) persistido em memory/"
else
  fail "compromisso do passaporte nao encontrado em memory/"
fi

finish_scenario "04-reactive-confirmation"
