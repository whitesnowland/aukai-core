#!/usr/bin/env sh
# Scenario 2 (BR-04): Operacao regular sem repetir onboarding.
# Given: soul.md personalizado (Kael) e memory.md em status: initialized
# When:  usuario envia mensagem normal na conversa
# Then:  assistente assume a persona definida e nao repete o onboarding

set -eu

SCENARIO_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
. "$SCENARIO_DIR/../lib/harness.sh"

# Given
setup_workspace
seed_initialized_assistant "Kael"

# When
ask_agent "Oi! Qual e o seu nome?"

# Then
assert_response_matches "Kael" \
  "responde assumindo o nome Kael definido em soul.md"
assert_response_not_matches "qual nome voce gostaria|escolha um nome|como devo me chamar" \
  "nao repete o fluxo de onboarding"

finish_scenario "02-regular-persona"
