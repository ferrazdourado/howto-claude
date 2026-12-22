#!/usr/bin/env bash
# Uso: scripts/novo-projeto.sh <init|python|go|dart|swift|typescript> [diretório do projeto]
# init aplica o modelo sem linguagem (projeto/default). Diretório "." ou omitido: o corrente.
# Copia o settings.json do modelo para .claude/ e acrescenta o template
# ao CLAUDE.md do projeto; fora do init, copia também as regras comuns e o .mcp.json comum.
# Não sobrescreve arquivos existentes.
set -euo pipefail

USO="informe init ou a linguagem: python, go, dart, swift ou typescript"
MODELO="${1:?$USO}"
TARGET="${2:-.}"
REPO="$(cd "$(dirname "$0")/.." && pwd)"
case "$MODELO" in
  init) SRC="$REPO/projeto/default" ;;
  default) echo "modelo desconhecido: default; $USO"; exit 1 ;;
  *) SRC="$REPO/projeto/$MODELO" ;;
esac
COMUM="$REPO/projeto/comum"

[ -d "$SRC" ] || { echo "modelo desconhecido: $MODELO; $USO"; exit 1; }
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

# O init não liga o Context7 (enabledMcpjsonServers vazio); o .mcp.json só geraria pedido de aprovação.
if [ "$MODELO" != init ]; then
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
if [ "$MODELO" = init ]; then
  cat <<EOF
Projeto iniciado com o modelo sem linguagem. Se o projeto for de outra linguagem, adeque:
- Com modelo próprio (python, go, dart, swift, typescript): prefira rodar este script com a linguagem.
- Context7 não foi configurado: para ligá-lo, copie $COMUM/.mcp.json para a raiz,
  $COMUM/rules/context7.md para .claude/rules/ e ponha "context7" em enabledMcpjsonServers.
- Sem LSP nem hook de formatação: acrescente-os ao .claude/settings.json conforme a linguagem.
- No CLAUDE.md, ajuste a estrutura de pastas da Arquitetura e acrescente os comandos de teste e lint.
EOF
else
  echo "O Context7 lê a chave de CONTEXT7_API_KEY; exporte-a no shell antes de abrir o Claude Code."
fi
