# Changelog

Todas as mudanças relevantes deste repositório serão documentadas neste arquivo.

O formato segue [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e este projeto adota [Semantic Versioning](https://semver.org/lang/pt-BR/).

## [Unreleased]

### Added
- Extração inicial do módulo `core/` a partir do monorepo [`whitesnowland/aukai`](https://github.com/whitesnowland/aukai) (`personal-assistant-core`, `v0.1.0`).
- Estrutura canônica do assistente (`assistant/AGENTS.md`, `assistant/soul.md`, `assistant/memory.md`, `assistant/memory/`), script não-destrutivo `scripts/init-assistant.sh`, suíte estática `tests/verify-assistant.sh` e suíte comportamental `tests/behavior/`.
- Base de governança do Stoat Framework `v2.0.0` em `docs/` (`docs/guides/`, `docs/templates/` e `docs/examples/`).
