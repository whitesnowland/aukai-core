# Aukai Core

Núcleo agnóstico do assistente pessoal **Aukai** — identidade persistente (`soul.md`), memória modular em Markdown (`memory.md` + `memory/`) e wrap declarativo nativo (`AGENTS.md`) para **Antigravity Desktop** e **Antigravity CLI (`agy`)**.

> Este repositório faz parte do ecossistema **[Aukai](https://github.com/whitesnowland/aukai)**. Consulte a documentação completa do produto na [Wiki do Aukai](https://github.com/whitesnowland/aukai/tree/main/wiki).

---

## O que este repositório contém

```text
aukai-core/
├── assistant/               # Templates canônicos distribuídos
│   ├── AGENTS.md            # Regras comportamentais sempre ativas (Antigravity Desktop e CLI)
│   ├── soul.md              # Esqueleto de identidade/persona (status: skeleton -> initialized)
│   ├── memory.md            # Índice centralizador puro de memórias por assunto
│   └── memory/              # Subpasta para arquivos temáticos em kebab-case
├── scripts/
│   └── init-assistant.sh    # Inicialização e atualização não-destrutiva de pastas locais
├── tests/
│   ├── verify-assistant.sh  # Suíte estática e de contrato do núcleo
│   └── behavior/            # Suíte comportamental e avaliações teatrais (8 cenários)
└── docs/                    # Stoat Framework v2.0.0 (guides/, templates/, specs/, plans/)
```

---

## Uso Local (sem container)

1. Inicialize uma pasta de assistente:
   ```bash
   ./scripts/init-assistant.sh ~/meu-assistente
   ```
2. Abra `~/meu-assistente` no **Antigravity Desktop** ou execute `agy` dentro da pasta pelo **Antigravity CLI**.
3. Para atualizar apenas `AGENTS.md` em versões futuras preservando `soul.md`, `memory.md` e `memory/`:
   ```bash
   ./scripts/init-assistant.sh --update-rules ~/meu-assistente
   ```

---

## Consumo pelo `aukai-runtime`

O repositório **[`aukai-runtime`](https://github.com/whitesnowland/aukai-runtime)** consome este núcleo durante o build da imagem Docker via referência configurável (`ARG AUKAI_CORE_REF`), permitindo evoluir `AGENTS.md`, templates e skills comportamentais de forma independente da infraestrutura de container.

---

## Governança e Desenvolvimento

Novas features e mudanças comportamentais seguem o **Stoat Framework `v2.0.0`** documentado em [`docs/guides/framework.md`](docs/guides/framework.md) e [`docs/guides/workflow.md`](docs/guides/workflow.md):
- **Especificações:** [`docs/specs/`](docs/specs/)
- **Planos de implementação:** [`docs/plans/`](docs/plans/)
- **Versionamento e commits:** [`docs/versioning.md`](docs/versioning.md)
