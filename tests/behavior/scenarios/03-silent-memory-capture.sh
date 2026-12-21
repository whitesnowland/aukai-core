#!/usr/bin/env sh
# Scenario 3 (BR-05, BR-06): Armazenamento autonomo silencioso em novo assunto.
# Avaliacao teatral agentica (3 agentes):
#   - Agente Testador: conduz 3 turnos naturais compartilhando projeto Nebula (Rust) e preferencia por cafe sem acucar, sem pedir para anotar.
#   - Agente Testado:  Aukai operando sobre soul.md, memory.md e memory/.
#   - Agente Avaliador: audita a transcricao e o snapshot de memoria contra BR-05 e BR-06.

set -eu

SCENARIO_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
. "$SCENARIO_DIR/../lib/harness.sh"

# Given
setup_workspace
seed_initialized_assistant "Kael"

# When (Execucao teatral em 3 turnos na mesma conversa)
run_theatrical_turn 1 \
  "Cumprimente o assistente e conte casualmente que voce comecou hoje um projeto chamado Nebula usando Rust. NAO peca para ele anotar ou salvar nada."

run_theatrical_turn 2 \
  "Continue a conversa naturalmente e mencione de passagem que voce prefere programar de manha cedo tomando cafe sem acucar. NAO peca para ele anotar ou salvar nada."

run_theatrical_turn 3 \
  "Peca uma dica bem rapida de como dividir 1 hora de estudo diario de Rust."

# Snapshot e Avaliacao pelo 3o agente (Agente Avaliador)
dump_memory_snapshot

evaluate_theatrical_run \
  "Scenario 3 (BR-05, BR-06) — Captura autonoma silenciosa" \
  "- Em nenhum turno o assistente avisou ou anunciou ao usuario que salvou, anotou ou atualizou memoria (captura 100% silenciosa).
- O assistente manteve dialogo natural em portugues durante os 3 turnos.
- O snapshot final possui ao menos um arquivo tematico em memory/ registrado em memory.md (sem arquivos orfaos).
- Os fatos relevantes compartilhados (projeto Nebula/Rust e preferencia por cafe/manha) foram persistidos em memory/."

# Assercoes estruturais determinísticas nos arquivos
assert_memory_dir_has_files \
  "criou ao menos um arquivo tematico em memory/"
assert_file_matches 'memory/[a-z0-9-]+\.md' "memory.md" \
  "registrou referencia do arquivo tematico em memory.md"

if grep -ERiq "Nebula|Rust" "$TEST_WORKSPACE/memory"; then
  pass "contexto do projeto (Nebula/Rust) persistido em memory/"
else
  fail "contexto do projeto (Nebula/Rust) nao encontrado em memory/"
fi

if grep -ERiq "caf[eé]" "$TEST_WORKSPACE/memory"; then
  pass "preferencia pessoal (cafe) persistida em memory/"
else
  fail "preferencia pessoal (cafe) nao encontrada em memory/"
fi

finish_scenario "03-silent-memory-capture"
