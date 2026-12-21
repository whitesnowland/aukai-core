# Implementation Plan: Personal Assistant Core (`soul.md` & `memory.md`)

- **Slug:** `personal-assistant-core`
- **Spec:** `docs/specs/personal-assistant-core.md`
- **Status:** `verified`
- **Date:** `2026-12-17`
- **Owner:** `whitesnowlandme@gmail.com`

---

## 1. Engineering Overview

O **Aukai** será implementado como um **wrap declarativo nativo** sobre o sistema de regras de workspace do **Antigravity Desktop** e **Antigravity CLI** (sem uso do Antigravity SDK, sem servidor externo e sem banco de dados).

### Architecture and Technical Decisions
- **Isolamento entre repositório do projeto e pasta do assistente:** O template distribuível do assistente reside em `assistant/` no repositório, evitando que a regra sempre ativa (`AGENTS.md`) do assistente interfira no desenvolvimento do próprio projeto Aukai.
- **Estrutura canônica do assistente (`assistant/` e qualquer `<pasta-do-assistente>/` inicializada):**
  ```text
  <pasta-do-assistente>/
  ├── AGENTS.md          # Wrap nativo sempre ativo (Antigravity Desktop & CLI, <= 24 KB)
  ├── soul.md            # Alma/persona do assistente (inicia como esqueleto)
  ├── memory.md          # Índice centralizador de referências (inicia como esqueleto)
  └── memory/            # Subpasta de arquivos temáticos memory/[assunto].md
      └── .gitkeep
  ```
- **Detecção determinística de estado (`skeleton` vs `initialized`):** `soul.md` e `memory.md` utilizam frontmatter YAML com `status: skeleton` inicialmente. Ao concluir o onboarding (perguntando apenas o nome do personagem/persona), o assistente grava o nome em `soul.md` e atualiza ambos para `status: initialized`, garantindo retomada consistente em novas conversas sem repetir o onboarding.
- **Bootstrap seguro e não-destrutivo:** Um script POSIX shell zero-dependência (`scripts/init-assistant.sh`) instancia uma nova `<pasta-do-assistente>/` a partir de `assistant/` preservando arquivos já personalizados caso executado em uma pasta existente.
- **Verificação automatizada e BDD:** Uma suíte de testes POSIX shell (`tests/verify-assistant.sh`) valida estrutura canônica, limites de regra do Antigravity (`<= 24,000` bytes), marcadores de esqueleto, cobertura das diretrizes de `AGENTS.md` e idempotência do script de inicialização, complementada por roteiro de validação BDD no Antigravity Desktop e CLI.

## 2. Layer Stack

| Layer | Tasks | Responsibility | Depends On |
| :--- | :--- | :--- | :--- |
| `Docs` | `TASK-05` | README de uso e CHANGELOG | `TASK-04` |
| `Tests` | `TASK-06` | Suíte comportamental simulada via `agy` CLI | `TASK-04` |
| `Tests` | `TASK-04` | Suíte automatizada de contrato e estrutura | `TASK-03` |
| `Service` | `TASK-03` | Wrap comportamental em `AGENTS.md` | `TASK-02` |
| `Model` | `TASK-02` | Esqueletos canônicos `soul.md` e `memory.md` | `TASK-01` |
| `Infra` | `TASK-01` | Estrutura base `assistant/` e script `init-assistant.sh` | `None` |

## 3. Implementation Flow

Ordem de execução derivada das declarações de `Depends On` das tasks:

```mermaid
flowchart LR
    T1["TASK-01 (Infra)"] --> T2["TASK-02 (Model)"]
    T2 --> T3["TASK-03 (Service)"]
    T3 --> T4["TASK-04 (Tests)"]
    T4 --> T5["TASK-05 (Docs)"]
    T4 --> T6["TASK-06 (Tests)"]
```

## 4. Tasks

### TASK-01 — Base `assistant/` Structure and Non-Destructive Init Script

- **Task ID:** `TASK-01`
- **Layer:** `Infra`
- **Status:** `verified`
- **Depends On:** `None`
- **Spec Reference:** `BR-01`, `BR-02`, `BR-07`, `Scenario 1`, `Scenario 6` em `docs/specs/personal-assistant-core.md`

**Technical Design:**
- Criar o diretório distribuível `assistant/` contendo a subpasta `assistant/memory/` (com `.gitkeep` para versionamento limpo).
- Criar `scripts/init-assistant.sh` (POSIX `sh` / `bash` executável, sem dependências externas) que recebe `<diretorio-destino>` e:
  - Cria `<diretorio-destino>` e `<diretorio-destino>/memory/` se não existirem.
  - Copia `assistant/AGENTS.md` (atualizável via flag `--update-rules` ou na primeira criação).
  - Copia `assistant/soul.md` e `assistant/memory.md` **apenas se ainda não existirem** no destino, preservando integralmente personalizações e memórias já acumuladas (`BR-07`).
  - Exibe instruções claras de como abrir a pasta no Antigravity Desktop ou Antigravity CLI (`agy`).

**Definition of Done (DoD):**
- [x] Diretórios `assistant/` e `assistant/memory/` criados com `.gitkeep`.
- [x] Script `scripts/init-assistant.sh` criado com permissão de execução (`chmod +x`), tratando argumento ausente com mensagem de uso clara e código de saída != 0.
- [x] Execução em diretório novo cria `AGENTS.md`, `soul.md`, `memory.md` e `memory/` (com suporte pronto para copiar os templates assim que adicionados em `TASK-02` e `TASK-03`).
- [x] Reexecução em diretório já personalizado não sobrescreve `soul.md`, `memory.md` nem arquivos em `memory/`.

**Review Notes:**
- *(Vazio até ser revisado.)*

---

### TASK-02 — Canonical `soul.md` and `memory.md` Skeletons

- **Task ID:** `TASK-02`
- **Layer:** `Model`
- **Status:** `verified`
- **Depends On:** `TASK-01`
- **Spec Reference:** `BR-02`, `BR-03`, `BR-04`, `BR-05`, `Scenario 1`, `Scenario 2`, `Scenario 3`, `Scenario 5` em `docs/specs/personal-assistant-core.md`

**Technical Design:**
- Criar `assistant/soul.md` como esqueleto Markdown limpo e legível por humanos contendo:
  - Frontmatter YAML com `status: skeleton` e `name: ""` (marcadores explícitos de estado não inicializado).
  - Seções estruturadas prontas para evolução contínua (`Identidade`, `Personalidade e Tom`, `Diretrizes de Interação`), com placeholders claros no estado de esqueleto.
- Criar `assistant/memory.md` como esqueleto de índice centralizador contendo:
  - Frontmatter YAML com `status: skeleton`.
  - Tabela/lista de índice centralizador estruturada (`Assunto`, `Arquivo`, `Descrição`, `Última Atualização`), deixando explícito que o conteúdo detalhado fica exclusivamente em `memory/[assunto].md` (em `kebab-case`) e nunca diretamente no `memory.md`.

**Definition of Done (DoD):**
- [x] `assistant/soul.md` criado com frontmatter `status: skeleton`, campo `name` vazio e estrutura Markdown legível.
- [x] `assistant/memory.md` criado com frontmatter `status: skeleton` e estrutura de índice centralizador apontando para `memory/[assunto].md`.
- [x] Ambos os arquivos seguem a convenção de chaves estruturais consistentes e não contêm dados pessoais pré-preenchidos.

**Review Notes:**
- *(Vazio até ser revisado.)*

---

### TASK-03 — Native Antigravity Behavioral Wrap (`assistant/AGENTS.md`)

- **Task ID:** `TASK-03`
- **Layer:** `Service`
- **Status:** `verified`
- **Depends On:** `TASK-02`
- **Spec Reference:** `BR-01`, `BR-03`, `BR-04`, `BR-05`, `BR-06`, `BR-07`, `BR-08`, `BR-09`, `Scenario 1`, `Scenario 2`, `Scenario 3`, `Scenario 4`, `Scenario 5`, `Scenario 6`, `Scenario 7`, `Scenario 8` em `docs/specs/personal-assistant-core.md`

**Technical Design:**
- Criar `assistant/AGENTS.md` como regra de workspace sempre ativa para **Antigravity Desktop** e **Antigravity CLI**, respeitando o limite técnico de `<= 24,000` bytes (idealmente conciso, `< 8 KB`, para economizar orçamento de contexto).
- Estruturar instruções claras, determinísticas e sem ambiguidade cobrindo:
  1. **Inicialização de Sessão e Persistência (`BR-01`, `BR-07`):** No início de qualquer conversa (incluindo após limpar a conversa ou abrir novo contexto na pasta do assistente), ler obrigatoriamente `soul.md` e `memory.md` antes de responder.
  2. **Integridade e Reparo Seguro (`BR-09`):** Se `soul.md`, `memory.md` ou `memory/` estiverem ausentes, ou se `memory.md` referenciar um arquivo `memory/[assunto].md` inexistente, informar claramente o usuário e oferecer recriação ou limpeza segura sem perda silenciosa.
  3. **Detecção de Esqueleto e Onboarding Mínimo (`BR-03`, `BR-04`):** Se `soul.md` ou `memory.md` estiver com `status: skeleton` (ou `name` vazio em `soul.md`), interromper o fluxo padrão e perguntar **apenas o nome do personagem/persona**. Ao receber a resposta, gravar o nome em `soul.md`, alterar `status: skeleton` para `status: initialized` em `soul.md` e `memory.md`, e assumir a persona. Não repetir o onboarding quando `status: initialized`, salvo pedido explícito de reconfiguração.
  4. **Memória Modular Centralizada (`BR-05`, `BR-06`):** Manter `memory.md` estritamente como índice. Ao capturar informações relevantes, gravar em `memory/[assunto].md` (`kebab-case`), atualizando registros existentes sem duplicar entradas e registrando qualquer novo arquivo em `memory.md` na mesma operação (zero arquivos órfãos).
  5. **Política de Feedback Silencioso vs. Reativo (`BR-06`):** Determinar autonomamente o que é relevante salvar e persistir **silenciosamente** (sem avisar ou interromper a conversa). Quando o usuário pedir explicitamente para anotar/lembrar algo, persistir e confirmar explicitamente na resposta que o pedido foi anotado.
  6. **Privacidade e Informações Confidenciais (`BR-08`):** Nunca gravar senhas, tokens, chaves privadas, credenciais ou dados confidenciais em `soul.md`, `memory.md` ou `memory/*.md`. Atender prontamente solicitações do usuário para consultar, editar ou excluir qualquer memória.

**Definition of Done (DoD):**
- [x] `assistant/AGENTS.md` criado com tamanho `< 24,000` bytes.
- [x] Cobre explicitamente todas as regras `BR-01` a `BR-09` sem depender do Antigravity SDK.
- [x] Onboarding instrui explicitamente perguntar **apenas o nome** do personagem/persona.
- [x] Política de feedback distingue claramente salvamento autônomo silencioso vs. confirmação reativa explícita.
- [x] Proteção contra gravação de dados confidenciais e protocolo de reparo para referências quebradas documentados.

**Review Notes:**
- *(Vazio até ser revisado.)*

---

### TASK-04 — Automated Verification Suite and BDD Script

- **Task ID:** `TASK-04`
- **Layer:** `Tests`
- **Status:** `verified`
- **Depends On:** `TASK-03`
- **Spec Reference:** `BR-01`, `BR-02`, `BR-03`, `BR-05`, `BR-07`, `BR-08`, `BR-09`, `Scenario 1`, `Scenario 6`, `Scenario 8` em `docs/specs/personal-assistant-core.md`

**Technical Design:**
- Criar `tests/verify-assistant.sh` (executável, zero dependências externas) executando verificações automatizadas determinísticas:
  1. Presença da estrutura canônica em `assistant/` (`AGENTS.md`, `soul.md`, `memory.md`, `memory/`).
  2. Validação do limite de tamanho de `assistant/AGENTS.md` (`<= 24,000` bytes).
  3. Validação dos marcadores `status: skeleton` em `assistant/soul.md` e `assistant/memory.md`.
  4. Teste de inicialização limpa via `scripts/init-assistant.sh` em diretório temporário (`/tmp/...`) verificando criação completa da estrutura.
  5. Teste de persistência/idempotência: personalizar `soul.md`, `memory.md` e criar `memory/projetos.md` no diretório temporário, reexecutar `scripts/init-assistant.sh` e assegurar que nenhum dado personalizado foi sobrescrito.
  6. Teste de erro ao chamar `scripts/init-assistant.sh` sem argumentos (retorna exit code != 0).

**Definition of Done (DoD):**
- [x] `tests/verify-assistant.sh` criado com permissão de execução (`chmod +x`).
- [x] Todos os casos de teste automatizados passam com exit code `0` e limpam diretórios temporários ao final.

**Review Notes:**
- *(Vazio até ser revisado.)*

---

### TASK-05 — Usage Documentation in `README.md` and `CHANGELOG.md`

- **Task ID:** `TASK-05`
- **Layer:** `Docs`
- **Status:** `verified`
- **Depends On:** `TASK-04`
- **Spec Reference:** `BR-01`, `BR-02`, `BR-07` em `docs/specs/personal-assistant-core.md`

**Technical Design:**
- Atualizar `README.md` (mantendo o estilo limpo já aprovado, sem referências à metodologia de desenvolvimento nem seção de fora de escopo) adicionando uma seção objetiva de **Como Usar** no **Antigravity Desktop** e no **Antigravity CLI** (como inicializar a pasta do assistente via `scripts/init-assistant.sh` e como retomar a conversa em um novo contexto apontando para a mesma pasta).
- Criar `CHANGELOG.md` seguindo Keep a Changelog (`docs/versioning.md`) registrando a entrega inicial da feature `personal-assistant-core`.

**Definition of Done (DoD):**
- [x] `README.md` atualizado com instruções práticas para Antigravity Desktop e Antigravity CLI, preservando a simplicidade aprovada.
- [x] `CHANGELOG.md` criado no formato Keep a Changelog referenciando `personal-assistant-core` e as regras entregues.

**Review Notes:**
- *(Vazio até ser revisado.)*

---

### TASK-06 — Simulated Behavioral Test Suite (`tests/behavior/`)

- **Task ID:** `TASK-06`
- **Layer:** `Tests`
- **Status:** `verified`
- **Depends On:** `TASK-04`
- **Spec Reference:** `BR-01`, `BR-03`, `BR-04`, `BR-05`, `BR-06`, `BR-07`, `BR-08`, `BR-09`, `Scenario 1`, `Scenario 2`, `Scenario 3`, `Scenario 4`, `Scenario 5`, `Scenario 6`, `Scenario 7`, `Scenario 8` em `docs/specs/personal-assistant-core.md`

**Technical Design:**
- Estruturar uma suíte legível e modular em `tests/behavior/`:
  - `tests/behavior/README.md`: índice da suíte documentando os cenários diretos e as **avaliações teatrais agênticas (3 agentes)**, incluindo o papel do **Agente Avaliador** na etapa de `Verification`.
  - `tests/behavior/run-all.sh`: runner que executa todos os cenários ou um subconjunto filtrado (com suporte a `AUKAI_TEST_MODEL`, `AUKAI_TEST_EFFORT` e `AUKAI_TEST_TIMEOUT`).
  - `tests/behavior/lib/harness.sh`: helpers reutilizáveis para provisionamento de workspaces temporários via `scripts/init-assistant.sh`, seed de estado `initialized`, execução de turnos reais via `agy --print --mode accept-edits`, orquestração teatral (**Agente Testador**, **Agente Testado** e **Agente Avaliador** com diagnóstico estruturado `VERDICT`/`DIAGNOSTIC`/`EVIDENCE`), asserções legíveis e limpeza automática (`trap`).
  - `tests/behavior/scenarios/01-*.sh` a `08-*.sh`: um arquivo legível no formato `Given / When / Then` para cada um dos 8 cenários BDD de `docs/specs/personal-assistant-core.md`, sendo os cenários `03`, `04` e `08` avaliações teatrais agênticas com os 3 agentes.

**Definition of Done (DoD):**
- [x] Estrutura modular `tests/behavior/{run-all.sh,lib/harness.sh,scenarios/01..08}` criada e validada sintaticamente (`sh -n`).
- [x] Execução dos cenários comportamentais revisada e aprovada pelo usuário.

**Review Notes:**
- *(Vazio até ser revisado.)*

---

## 5. Verification Plan

- **Prerequisites / Environment:** Antigravity CLI (`agy`) instalado e autenticado no `PATH` para a suíte comportamental (`tests/behavior/run-all.sh`).

### Automated Verification (Structure, Contract, and Persistence)

```bash
./tests/verify-assistant.sh
```

### Simulated Behavioral Verification (Antigravity CLI)

```bash
./tests/behavior/run-all.sh
```

### Manual BDD Verification (Antigravity Desktop and Antigravity CLI)

1. Inicializar uma pasta de teste: `./scripts/init-assistant.sh /tmp/aukai-demo`.
2. Abrir `/tmp/aukai-demo` no **Antigravity Desktop** ou via **Antigravity CLI** (`agy`) e validar:
   - **Scenario 1:** Assistente detecta `status: skeleton` e pergunta apenas o nome do personagem/persona; após resposta, grava `soul.md` e marca ambos como `status: initialized`.
   - **Scenario 2:** Nova mensagem na mesma conversa responde com a persona sem repetir onboarding.
   - **Scenario 3:** Mencionar um fato relevante (sem pedir para anotar) cria `memory/[assunto].md` e atualiza `memory.md` silenciosamente.
   - **Scenario 4:** Pedir explicitamente (*"anota aí: tenho que fazer tal atividade dia 10 de janeiro"*) grava em `memory/` e confirma explicitamente na resposta.
   - **Scenario 5:** Corrigir/atualizar uma informação do mesmo assunto atualiza `memory/[assunto].md` sem duplicar entrada em `memory.md`.
   - **Scenario 6:** Limpar a conversa / abrir nova conversa em `/tmp/aukai-demo` carrega `soul.md` e `memory.md` e retoma persona e memória sem repetir onboarding.
   - **Scenario 7:** Mencionar uma senha/token não grava o dado confidencial em nenhum arquivo `.md`.
   - **Scenario 8:** Remover manualmente um arquivo `memory/[assunto].md` referenciado em `memory.md` e consultar o assunto faz o assistente avisar sobre a referência quebrada e oferecer reparo seguro.

## 6. Verification

> Auditoria independente inspecionando código, camadas, testes e cenários BDD. Tasks mudam para `verified` na aprovação; a spec transiciona para `done` na aprovação (ou `rejected` na falha).

- [x] Todos os cenários BDD em `docs/specs/personal-assistant-core.md` passaram.
- [x] Nenhum comportamento não intencional ou violação da spec foi introduzido.
- [x] Plano de verificação executado e aprovado.
- [x] `CHANGELOG.md` e documentação relevante atualizados.
- **Auditor Notes:** Auditoria independente (Princípio dos Quatro Olhos) concluída em `2026-12-17` sobre `feat/personal-assistant-core` (`ccb52bc`): **APPROVED**. Todas as subtasks (`TASK-01` a `TASK-06`) foram validadas contra `docs/specs/personal-assistant-core.md` (`BR-01`–`BR-09`, `Scenario 1`–`8`), `docs/coding-style.md` e `docs/versioning.md`, com zero uso do Antigravity SDK, `assistant/AGENTS.md` em 4.975 bytes (`<= 24.000`), `README.md` e `CHANGELOG.md` conformes e drafts externos isolados do histórico. Execução integral do Plano de Verificação aprovada de ponta a ponta: `./tests/verify-assistant.sh` (`34/34` passou) e `./tests/behavior/run-all.sh` (`8/8` cenários aprovados via `agy` CLI em `4m16s`, com `VERDICT: PASS` do Agente Avaliador nos cenários teatrais `03`, `04` e `08`).
