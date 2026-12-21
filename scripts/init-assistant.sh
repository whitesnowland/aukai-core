#!/usr/bin/env sh
set -eu

SCRIPT_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
CORE_ROOT=$(CDPATH='' cd -- "$SCRIPT_DIR/.." && pwd)
TEMPLATE_DIR="$CORE_ROOT/assistant"

UPDATE_RULES=0
TARGET_DIR=""

usage() {
  cat >&2 <<'EOF'
Uso: ./scripts/init-assistant.sh [--update-rules] <diretorio-destino>

Inicializa uma pasta de assistente pessoal Aukai com a estrutura canonica:
  - AGENTS.md   (wrap nativo do Antigravity Desktop e Antigravity CLI)
  - soul.md     (esqueleto de persona; preservado se ja existir)
  - memory.md   (indice centralizador; preservado se ja existir)
  - memory/     (subpasta de arquivos tematicos de memoria)

Opcoes:
  --update-rules  Atualiza AGENTS.md mesmo que ja exista no destino
  -h, --help      Exibe esta ajuda
EOF
}

parse_args() {
  while [ $# -gt 0 ]; do
    case "$1" in
      --update-rules)
        UPDATE_RULES=1
        ;;
      -h|--help)
        usage
        exit 0
        ;;
      -*)
        printf 'Erro: opcao desconhecida: %s\n\n' "$1" >&2
        usage
        exit 1
        ;;
      *)
        if [ -n "$TARGET_DIR" ]; then
          printf 'Erro: informe apenas um diretorio de destino.\n\n' >&2
          usage
          exit 1
        fi
        TARGET_DIR="$1"
        ;;
    esac
    shift
  done

  if [ -z "$TARGET_DIR" ]; then
    printf 'Erro: diretorio de destino obrigatorio.\n\n' >&2
    usage
    exit 1
  fi
}

copy_template_file() {
  file_name="$1"
  allow_overwrite="$2"
  src_path="$TEMPLATE_DIR/$file_name"
  dst_path="$TARGET_DIR/$file_name"

  if [ ! -f "$src_path" ]; then
    printf 'Aviso: template %s ainda nao encontrado em %s.\n' \
      "$file_name" "$TEMPLATE_DIR"
    return 0
  fi

  if [ -f "$dst_path" ] && [ "$allow_overwrite" -ne 1 ]; then
    printf 'Preservado: %s (ja existente)\n' "$dst_path"
    return 0
  fi

  cp "$src_path" "$dst_path"
  if [ "$allow_overwrite" -eq 1 ]; then
    printf 'Atualizado: %s\n' "$dst_path"
  else
    printf 'Criado:     %s\n' "$dst_path"
  fi
}

print_next_steps() {
  cat <<EOF

Assistente Aukai pronto em: $TARGET_DIR

Proximos passos:
  - Antigravity Desktop: abra a pasta "$TARGET_DIR" como workspace.
  - Antigravity CLI:     execute "agy" dentro de "$TARGET_DIR".

Ao iniciar uma nova conversa nessa pasta, o assistente carregara soul.md e
memory.md automaticamente (ou iniciara o onboarding se ainda forem esqueletos).
EOF
}

main() {
  parse_args "$@"

  if [ ! -d "$TEMPLATE_DIR" ]; then
    printf 'Erro: diretorio de template nao encontrado: %s\n' "$TEMPLATE_DIR" >&2
    exit 1
  fi

  mkdir -p "$TARGET_DIR/memory"

  copy_template_file "AGENTS.md" "$UPDATE_RULES"
  copy_template_file "soul.md" 0
  copy_template_file "memory.md" 0

  print_next_steps
}

main "$@"
