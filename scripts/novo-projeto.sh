#!/usr/bin/env bash
# Uso: scripts/novo-projeto.sh <python|go|dart|swift|typescript> [diretório do projeto]
# Copia o settings.json da linguagem e as regras comuns para .claude/, o .mcp.json comum para a raiz
# e acrescenta os comandos ao CLAUDE.md do projeto. Não sobrescreve arquivos existentes.
set -euo pipefail

LANG_DIR="${1:?informe a linguagem: python, go, dart, swift ou typescript}"
TARGET="${2:-.}"
REPO="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$REPO/projeto/$LANG_DIR"
COMUM="$REPO/projeto/comum"

[ -d "$SRC" ] || { echo "linguagem desconhecida: $LANG_DIR"; exit 1; }
mkdir -p "$TARGET/.claude"

if [ -e "$TARGET/.claude/settings.json" ]; then
  echo "já existe $TARGET/.claude/settings.json; não sobrescrevi. Compare com $SRC/settings.json"
else
  cp "$SRC/settings.json" "$TARGET/.claude/settings.json"
  echo "criado: $TARGET/.claude/settings.json"
fi

copiar_se_ausente() {
  if [ -e "$2" ]; then
    echo "já existe $2; não sobrescrevi. Compare com $1"
  else
    cp "$1" "$2"
    echo "criado: $2"
  fi
}

mkdir -p "$TARGET/.claude/rules"
for rule in "$COMUM"/rules/*.md; do
  copiar_se_ausente "$rule" "$TARGET/.claude/rules/$(basename "$rule")"
done
copiar_se_ausente "$COMUM/.mcp.json" "$TARGET/.mcp.json"

printf '\n' >> "$TARGET/CLAUDE.md"
cat "$SRC/CLAUDE.template.md" >> "$TARGET/CLAUDE.md"
echo "atualizado: $TARGET/CLAUDE.md"

grep -qxF '.claude/settings.local.json' "$TARGET/.gitignore" 2>/dev/null \
  || echo '.claude/settings.local.json' >> "$TARGET/.gitignore"
echo "Revise os caminhos de deny em .claude/settings.json antes de commitar."
echo "O Context7 lê a chave de CONTEXT7_API_KEY; exporte-a no shell antes de abrir o Claude Code."
