#!/usr/bin/env bash
# Uso: scripts/novo-projeto.sh <python|go|dart|swift|typescript> [diretório do projeto]
# Copia o settings.json da linguagem para .claude/ e acrescenta os comandos ao CLAUDE.md do projeto.
set -euo pipefail

LANG_DIR="${1:?informe a linguagem: python, go, dart, swift ou typescript}"
TARGET="${2:-.}"
REPO="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$REPO/projeto/$LANG_DIR"

[ -d "$SRC" ] || { echo "linguagem desconhecida: $LANG_DIR"; exit 1; }
mkdir -p "$TARGET/.claude"

if [ -e "$TARGET/.claude/settings.json" ]; then
  echo "já existe $TARGET/.claude/settings.json; não sobrescrevi. Compare com $SRC/settings.json"
else
  cp "$SRC/settings.json" "$TARGET/.claude/settings.json"
  echo "criado: $TARGET/.claude/settings.json"
fi

printf '\n' >> "$TARGET/CLAUDE.md"
cat "$SRC/CLAUDE.md" >> "$TARGET/CLAUDE.md"
echo "atualizado: $TARGET/CLAUDE.md"

grep -qxF '.claude/settings.local.json' "$TARGET/.gitignore" 2>/dev/null \
  || echo '.claude/settings.local.json' >> "$TARGET/.gitignore"
echo "Revise os caminhos de deny em .claude/settings.json antes de commitar."
