#!/usr/bin/env bash
# Liga as configurações globais deste repositório em ~/.claude por links simbólicos.
# Itens já existentes que não sejam links são movidos para ~/.claude/backup-<data>/.
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
DEST="$HOME/.claude"
BACKUP="$DEST/backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$DEST"

link() {
  local src="$REPO/global/$1" dst="$DEST/$1"
  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    mkdir -p "$BACKUP"
    mv "$dst" "$BACKUP/"
    echo "backup: $dst -> $BACKUP/"
  fi
  ln -sfn "$src" "$dst"
  echo "link:   $dst -> $src"
}

link CLAUDE.md
link settings.json
link agents
link skills

command -v jq >/dev/null || echo "aviso: jq não encontrado (necessário para os hooks de formatação)"
echo "Pronto. Vale a partir da próxima sessão do Claude Code."
