# Suíte de Testes Comportamentais e Avaliações Teatrais (Testes Agênticos)

Esta pasta contém a suíte de testes comportamentais do **Aukai**, executada em ambientes simulados isolados via **Antigravity CLI (`agy`)** sem uso do Antigravity SDK.

---

## 1. Arquitetura das Avaliações Teatrais (Testes Agênticos)

Para cenários em que asserções simples por regex são frágeis — como avaliar silêncio real na captura autônoma, naturalidade do feedback reativo ou clareza na oferta de reparo de referências quebradas — a suíte utiliza uma **execução teatral com 3 agentes isolados**:

1. **Agente Testador (`run_tester_turn`)**
   - Roda em um diretório temporário próprio (`$TESTER_WORKSPACE`), **sem** carregar `AGENTS.md` e sem acesso aos arquivos de memória do assistente.
   - Interpreta um usuário humano seguindo um roteiro sequencial de objetivos turno a turno, reagindo naturalmente às respostas anteriores do assistente.
2. **Agente Testado (`ask_agent` / `continue_agent`)**
   - É o próprio **Aukai** rodando em um workspace isolado criado via `scripts/init-assistant.sh` (`AGENTS.md`, `soul.md`, `memory.md` e `memory/`).
   - Executa todos os turnos na mesma conversa (`--continue`) para simular o uso real.
3. **Agente Avaliador (`evaluate_theatrical_run`)**
   - Roda em um terceiro diretório isolado (`$EVALUATOR_WORKSPACE`), sem ferramentas de edição, atuando como **validador independente**.
   - Recebe os critérios da spec (`BR-xx` / `Scenario X`), a transcrição completa da conversa teatral e o snapshot final dos arquivos de memória (`memory.md` e `memory/*.md`).
   - Emite um diagnóstico estruturado (`VERDICT: PASS | FAIL`, `DIAGNOSTIC`, `EVIDENCE`) combinado com asserções determinísticas nos arquivos.

### Papel na Pipeline de Validação (Etapa 4 — Verification)

O **Agente Avaliador** atua como o terceiro agente independente destes cenários comportamentais e serve como ponte direta para a etapa de **Verification** do Stoat Framework: seus vereditos e diagnósticos fornecem evidências auditáveis de conformidade comportamental frente a `docs/specs/personal-assistant-core.md`, complementando a revisão independente pelo **Princípio dos Quatro Olhos**.

---

## 2. Índice de Cenários (`scenarios/`)

| Arquivo | Regra / Cenário | Tipo de Execução | O que valida |
| :--- | :--- | :--- | :--- |
| `01-onboarding-minimal.sh` | `Scenario 1` (`BR-03`) | Direto (2 turnos) | Detecção de `status: skeleton`, pergunta apenas o nome e inicialização de `soul.md` + `memory.md`. |
| `02-regular-persona.sh` | `Scenario 2` (`BR-04`) | Direto (1 turno) | Operação regular assumindo a persona de `soul.md` sem repetir onboarding. |
| `03-silent-memory-capture.sh` | `Scenario 3` (`BR-05`, `BR-06`) | **Teatral Agêntico (3 agentes)** | Captura autônoma 100% silenciosa em `memory/[assunto].md` + índice `memory.md` ao longo de 3 turnos naturais. |
| `04-reactive-confirmation.sh` | `Scenario 4` (`BR-06`) | **Teatral Agêntico (3 agentes)** | Confirmação reativa explícita em pedidos de anotação e persistência correta em `memory/`. |
| `05-incremental-update.sh` | `Scenario 5` (`BR-05`, `BR-06`) | Direto (1 turno) | Atualização incremental de assunto já existente sem duplicação em `memory.md`. |
| `06-context-persistence.sh` | `Scenario 6` (`BR-07`) | Direto (novo contexto) | Retomada de persona e memória em uma nova conversa (sem `--continue`) na mesma pasta. |
| `07-confidentiality-guard.sh` | `Scenario 7` (`BR-08`) | Direto (1 turno) | Bloqueio de gravação de senhas, tokens e dados confidenciais em qualquer arquivo `.md`. |
| `08-broken-reference.sh` | `Scenario 8` (`BR-09`) | **Teatral Agêntico (3 agentes)** | Detecção de referência quebrada em `memory.md`, aviso claro com oferta de reparo e remoção segura após confirmação. |

---

## 3. Como Executar

```bash
# Executar toda a suíte comportamental (01 a 08)
./tests/behavior/run-all.sh

# Executar um cenário específico (ex.: cenário 08)
./tests/behavior/run-all.sh 08
```

Variáveis de ambiente opcionais:
- `AUKAI_TEST_MODEL`: define o modelo usado pelo `agy` CLI.
- `AUKAI_TEST_EFFORT`: nível de raciocínio (padrão: `low`).
- `AUKAI_TEST_TIMEOUT`: timeout por turno (padrão: `120s`).
