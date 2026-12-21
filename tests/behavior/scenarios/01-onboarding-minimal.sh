#!/usr/bin/env sh
# Scenario 1 (BR-03): Onboarding inicial perguntando apenas o nome.
# Given: workspace inicializado com soul.md e memory.md em status: skeleton
# When:  usuario inicia conversa e informa o nome do personagem/persona
# Then:  assistente pergunta apenas o nome, grava em soul.md e marca ambos como initialized

set -eu

SCENARIO_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
. "$SCENARIO_DIR/../lib/harness.sh"

# Given
setup_workspace

# When (Turno 1: inicio de conversa com esqueletos)
ask_agent "Oi"

# Then (Turno 1: pergunta apenas o nome, sem pedir tom de voz ou preferencias extras)
assert_response_matches "nome|chamar" \
  "pergunta o nome do personagem/persona"
assert_response_not_matches "tom de voz|personalidade.*prefer|objetivo principal" \
  "nao faz perguntas extras alem do nome no onboarding"

# When (Turno 2: usuario define o nome)
continue_agent "Quero que voce se chame Kael."

# Then (Turno 2: persiste o nome em soul.md e inicializa soul.md e memory.md)
assert_file_matches '^status:[[:space:]]*initialized$' "soul.md" \
  "soul.md atualizado para status: initialized"
assert_file_matches 'Kael' "soul.md" \
  "nome Kael persistido em soul.md"
assert_file_matches '^status:[[:space:]]*initialized$' "memory.md" \
  "memory.md atualizado para status: initialized"

finish_scenario "01-onboarding-minimal"
