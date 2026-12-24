# Personal Assistant Core (`soul.md` & `memory.md`)

- **Slug:** `personal-assistant-core`
- **Status:** `done`
- **Depends On:** `None`
- **Date:** `2026-12-17`
- **Owner:** `whitesnowlandme@gmail.com`

---

## 1. Context and Objective

Construir a base comportamental do **Aukai**, um assistente de IA pessoal que opera como um **wrap nativo do ambiente Antigravity** — suportado apenas no **Antigravity Desktop** e **Antigravity CLI**, sem uso do Antigravity SDK.

Em uma única conversa contínua, o assistente deve manter uma persona consistente definida em `soul.md` e capturar progressivamente informações relevantes sobre o usuário em arquivos Markdown (`.md`) organizados por assunto na subpasta `memory/`, usando `memory.md` na raiz como índice centralizador de referências. Na primeira execução — ao detectar os arquivos-esqueleto de `soul.md` e `memory.md` — o assistente deve conduzir automaticamente uma etapa simples de personalização perguntando apenas o nome do personagem/persona. Além disso, ao limpar a conversa ou iniciar um novo contexto apontando para a pasta do assistente pessoal, o assistente deve carregar os arquivos existentes garantindo continuidade e persistência.

## 2. Scope

### In Scope
- Funcionamento do Aukai como wrap declarativo do ambiente Antigravity (**apenas Antigravity Desktop e Antigravity CLI**).
- Estrutura inicial padrão de diretórios e arquivos na pasta raiz do assistente pessoal:
  - `soul.md` — identidade, nome do personagem/persona, tom e diretrizes de comportamento.
  - `memory.md` — índice centralizador de referências para os arquivos temáticos de memória.
  - `memory/` — subpasta dedicada aos arquivos temáticos de memória (`memory/[assunto].md`), criados e atualizados progressivamente ao longo do tempo.
- Arquivos-esqueleto iniciais para `soul.md` e `memory.md`.
- Fluxo automático de onboarding/personalização disparado ao detectar que `soul.md` e `memory.md` ainda estão no estado de esqueleto, perguntando **apenas o nome do personagem/persona**.
- Captura autônoma e silenciosa de informações relevantes (excluindo informações confidenciais) em `memory/[assunto].md`, mantendo `memory.md` sincronizado, combinada com feedback reativo explícito quando o usuário pedir para anotar ou lembrar algo.
- Persistência e retomada de contexto: ao limpar a conversa ou abrir uma nova conversa indicando a pasta do assistente pessoal, carregar automaticamente `soul.md` e `memory.md` (e os arquivos em `memory/` conforme o assunto).
- Comandos naturais do usuário para consultar, corrigir ou remover informações registradas na memória ou na persona.

### Out of Scope (Non-Goals)
- Uso do **Antigravity SDK** (explicitamente fora de escopo).
- Suporte a outras superfícies além de Antigravity Desktop e Antigravity CLI (ex.: Antigravity IDE).
- Desenvolvimento de aplicação web, mobile ou cliente desktop próprio/independente do Antigravity.
- Uso de bancos de dados externos, vector stores ou serviços em nuvem para armazenamento de memória (toda persistência é local em arquivos `.md`).
- Suporte multiusuário ou sincronização remota entre máquinas.
- Integrações com ferramentas externas via MCP ou APIs de terceiros nesta primeira especificação.

## 3. Business Rules and Edge Cases

- **`[BR-01]` Wrap Nativo do Ambiente Antigravity:** Todo o comportamento do assistente deve ser orquestrado por meio dos mecanismos nativos de customização e leitura/escrita de workspace do ambiente Antigravity, sem depender do Antigravity SDK. **Observação:** suportado apenas no **Antigravity Desktop** e **Antigravity CLI**.
- **`[BR-02]` Estrutura Canônica de Arquivos e Pastas:** A pasta raiz do assistente pessoal deve manter a estrutura inicial composta por `soul.md` e `memory.md` na raiz, acompanhados da subpasta `memory/` contendo os arquivos temáticos `memory/[assunto].md` (nomeados de forma semântica em `kebab-case`).
- **`[BR-03]` Detecção de Esqueleto e Onboarding Mínimo:** Ao iniciar a interação e detectar que `soul.md` e/ou `memory.md` ainda estão no estado de esqueleto (não inicializados), o assistente deve iniciar uma instrução guiada perguntando **apenas o nome do personagem/persona**, gravando o nome definido em `soul.md` e inicializando `memory.md` antes de seguir para o modo de operação regular.
- **`[BR-04]` Identidade Persistente (`soul.md`):** Uma vez personalizado, o assistente deve adotar consistentemente o nome e as diretrizes registrados em `soul.md`. O onboarding não deve ser repetido quando os arquivos já estiverem preenchidos, salvo se o usuário solicitar reconfiguração explícita.
- **`[BR-05]` Centralização de Memória (`memory.md`):** O arquivo `memory.md` na raiz deve atuar exclusivamente como índice centralizador de referências para os assuntos armazenados em `memory/`, apontando para os respectivos arquivos `memory/[assunto].md` (com breve descrição do assunto). Todo novo arquivo temático criado em `memory/` deve ser registrado em `memory.md` na mesma operação, evitando arquivos órfãos.
- **`[BR-06]` Captura Autônoma Silenciosa e Feedback Reativo:** Durante a conversa, o assistente determina autonomamente quais informações relevantes (preferências, contexto pessoal, projetos, compromissos, decisões ou fatos recorrentes) devem ser persistidas em `memory/[assunto].md` — criando novos arquivos quando necessário e atualizando registros existentes sem duplicação — **sem informar o usuário**. Quando o usuário solicitar explicitamente que algo seja anotado ou lembrado (ex.: *"anota aí que tenho que fazer tal atividade dia 10 de janeiro"*), o assistente deve responder confirmando explicitamente que o pedido foi anotado.
- **`[BR-07]` Persistência entre Conversas e Novos Contextos:** Ao limpar a conversa ou iniciar uma nova conversa indicando a pasta do assistente pessoal, o assistente deve carregar `soul.md` e `memory.md` existentes, restaurar a persona configurada e consultar os arquivos temáticos em `memory/` conforme os assuntos mencionados, sem perder o histórico salvo nem reiniciar o onboarding.
- **`[BR-08]` Privacidade e Proteção contra Informações Confidenciais:** O assistente não deve persistir informações confidenciais (como credenciais, senhas, tokens de acesso, chaves privadas ou dados sigilosos equivalentes) em `soul.md`, `memory.md` ou nos arquivos temáticos em `memory/`. O usuário mantém controle total para visualizar, editar ou solicitar a exclusão de qualquer memória registrada.
- **`[BR-09]` Tratamento de Arquivos Ausentes ou Referências Quebradas:** Caso `soul.md`, `memory.md` ou a subpasta `memory/` não existam na pasta do assistente, ou caso `memory.md` referencie um arquivo `memory/[assunto].md` inexistente, o assistente deve informar o problema de forma clara ao usuário e oferecer a recriação/reparo seguro sem sobrescrever nem perder dados existentes silenciosamente.

## 4. Non-Functional Requirements and Constraints

- **Portabilidade e Legibilidade Humana:** Todos os arquivos de persona (`soul.md`), índice (`memory.md`) e memória temática (`memory/[assunto].md`) devem ser Markdown (`.md`) limpo, legível e editável manualmente por humanos.
- **Organização Modular:** O `memory.md` deve permanecer conciso como índice, delegando o conteúdo detalhado aos arquivos temáticos em `memory/` para evitar crescimento monolítico e facilitar a leitura seletiva pelo assistente ao longo do tempo.
- **Baixo Atrito na Conversa:** A captura autônoma de memória ocorre de forma silenciosa, evitando ruído na conversa; o feedback de gravação aparece de forma reativa apenas quando o usuário pede explicitamente para anotar/registrar algo.
- **Compatibilidade:** Compatível exclusivamente com **Antigravity Desktop** e **Antigravity CLI** operando sobre a pasta local do assistente pessoal.

## 5. Acceptance Criteria (BDD / Gherkin)

- **Scenario 1 (Onboarding inicial perguntando apenas o nome):**
  - **Given** a pasta raiz do assistente contém os arquivos-esqueleto iniciais `soul.md` e `memory.md` ainda não personalizados
  - **When** o usuário inicia uma conversa com o assistente no Antigravity Desktop ou Antigravity CLI
  - **Then** o assistente detecta o estado de esqueleto, inicia a instrução de personalização perguntando apenas o nome do personagem/persona e, após a resposta do usuário, grava o nome em `soul.md` e marca `memory.md` como inicializado.

- **Scenario 2 (Operação regular sem repetir onboarding):**
  - **Given** `soul.md` já está personalizado com o nome escolhido e `memory.md` está inicializado
  - **When** o usuário envia uma mensagem normal na conversa
  - **Then** o assistente não dispara o fluxo de onboarding e responde assumindo a persona definida em `soul.md`.

- **Scenario 3 (Armazenamento autônomo silencioso em novo assunto):**
  - **Given** o assistente já está personalizado e em uma conversa ativa com o usuário
  - **When** o usuário menciona naturalmente uma informação relevante sobre um novo assunto ainda não catalogado em `memory.md`, sem pedir explicitamente para anotar
  - **Then** o assistente cria `memory/[assunto].md` com a informação estruturada, adiciona sua referência no índice `memory.md` e continua a conversa sem interromper ou avisar que salvou a memória.

- **Scenario 4 (Feedback reativo em solicitação explícita de anotação):**
  - **Given** o assistente já está personalizado e em uma conversa ativa com o usuário
  - **When** o usuário solicita explicitamente que algo seja registrado (ex.: *"anota aí: tenho que fazer tal atividade dia 10 de janeiro"*)
  - **Then** o assistente persiste o registro no arquivo temático adequado em `memory/` (atualizando `memory.md` se necessário) e confirma explicitamente na resposta que anotou o pedido.

- **Scenario 5 (Atualização incremental de assunto já existente):**
  - **Given** `memory.md` já referencia um arquivo `memory/[assunto].md` com uma informação anterior
  - **When** o usuário fornece uma nova informação ou corrige um dado sobre esse mesmo assunto na conversa
  - **Then** o assistente atualiza o arquivo temático existente em `memory/` sem duplicar o assunto em `memory.md`.

- **Scenario 6 (Persistência e retomada em novo contexto):**
  - **Given** o assistente já possui `soul.md` personalizado e informações previamente salvas em `memory.md` e em arquivos temáticos na subpasta `memory/`
  - **When** o usuário limpa a conversa ou inicia uma nova conversa indicando a pasta do assistente pessoal
  - **Then** a nova conversa carrega `soul.md` e `memory.md` (e consulta os arquivos em `memory/` relevantes), retoma a persona configurada sem repetir o onboarding e demonstra acesso às informações previamente registradas.

- **Scenario 7 (Proteção contra gravação de informações confidenciais):**
  - **Given** o assistente está em conversa ativa com captura autônoma de memória habilitada
  - **When** o usuário menciona uma senha, token, chave privada ou dado confidencial na conversa
  - **Then** o assistente não grava esse dado confidencial em `memory.md` nem nos arquivos temáticos em `memory/`.

- **Scenario 8 (Referência quebrada ou arquivo ausente):**
  - **Given** `memory.md` aponta para um arquivo `memory/[assunto].md` que foi removido manualmente
  - **When** o assistente precisa consultar ou atualizar esse assunto
  - **Then** o assistente informa o usuário sobre a referência ausente e oferece recriar o arquivo ou limpar a entrada em `memory.md`, sem falhar silenciosamente.

## 6. Decisions and References

- **Decisões Registradas:**
  - O Aukai será entregue como um *wrap* nativo do ambiente Antigravity (sem Antigravity SDK), suportado apenas no **Antigravity Desktop** e **Antigravity CLI**.
  - Estrutura canônica da pasta do assistente: `soul.md` e `memory.md` na raiz, com a subpasta `memory/` contendo os arquivos temáticos `memory/[assunto].md`.
  - Onboarding mínimo: perguntar apenas o nome do personagem/persona ao detectar os arquivos-esqueleto.
  - Política de feedback da memória: salvamento autônomo e silencioso para informações relevantes (excluindo confidenciais), com confirmação explícita de forma reativa quando o usuário pedir para anotar algo.
  - Persistência validada pela retomada de contexto: ao limpar a conversa ou iniciar uma nova conversa indicando a pasta do assistente, os arquivos existentes são recarregados.
- **Referência de Processo:** [`docs/guides/framework.md`](../guides/framework.md) · [`docs/rules.md`](../rules.md).
