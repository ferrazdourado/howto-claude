#!/usr/bin/env bash
# Uso: scripts/novo-projeto.sh <default|python|go|dart|swift|typescript> [diretório do projeto]
# Sem diretório, usa o atual. Copia o settings.json da linguagem para .claude/ e acrescenta o modelo
# ao CLAUDE.md do projeto; fora do default, copia também as regras comuns e o .mcp.json comum.
# Não sobrescreve arquivos existentes.
set -euo pipefail

LANG_DIR="${1:?informe a linguagem: default, python, go, dart, swift ou typescript}"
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

# O default não liga o Context7 (enabledMcpjsonServers vazio); o .mcp.json só geraria pedido de aprovação.
if [ "$LANG_DIR" != default ]; then
  mkdir -p "$TARGET/.claude/rules"
  for rule in "$COMUM"/rules/*.md; do
    copiar_se_ausente "$rule" "$TARGET/.claude/rules/$(basename "$rule")"
  done
  copiar_se_ausente "$COMUM/.mcp.json" "$TARGET/.mcp.json"
fi

printf '\n' >> "$TARGET/CLAUDE.md"
cat "$SRC/CLAUDE.template.md" >> "$TARGET/CLAUDE.md"
echo "atualizado: $TARGET/CLAUDE.md"

grep -qxF '.claude/settings.local.json' "$TARGET/.gitignore" 2>/dev/null \
  || echo '.claude/settings.local.json' >> "$TARGET/.gitignore"
echo "Revise os caminhos de deny em .claude/settings.json antes de commitar."
if [ "$LANG_DIR" = default ]; then
  cat <<EOF
Modelo default aplicado. Se o projeto for de outra linguagem, adeque:
- Com modelo próprio (python, go, dart, swift, typescript): prefira rodar este script com a linguagem.
- Context7 não foi configurado: para ligá-lo, copie $COMUM/.mcp.json para a raiz,
  $COMUM/rules/context7.md para .claude/rules/ e ponha "context7" em enabledMcpjsonServers.
- Sem LSP nem hook de formatação: acrescente-os ao .claude/settings.json conforme a linguagem.
- No CLAUDE.md, ajuste a estrutura de pastas da Arquitetura e acrescente os comandos de teste e lint.
EOF
else
  echo "O Context7 lê a chave de CONTEXT7_API_KEY; exporte-a no shell antes de abrir o Claude Code."
fi
