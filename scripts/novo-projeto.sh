#!/usr/bin/env bash
# Uso: h2c init [diretório] [linguagem] (h2c é o link criado pelo install.sh; ou scripts/novo-projeto.sh)
# Linguagens: python, go, dart, swift, typescript; sem linguagem, aplica o modelo projeto/default.
# Sem parâmetros, ou com -h, --help ou help, mostra a apresentação e a ajuda.
# Diretório "." ou omitido: o corrente. Para informar a linguagem, o diretório é obrigatório.
# Copia o settings.json do modelo para .claude/ e acrescenta o template ao CLAUDE.md do projeto;
# com linguagem, copia também as regras comuns e o .mcp.json comum.
# Não sobrescreve arquivos existentes nem repete o template no CLAUDE.md.
set -euo pipefail

LINGUAGENS="python go dart swift typescript"

ajuda() {
  local cmd
  cmd="$(basename "$0")"
  cat <<EOF
h2c (HowTo Claude): prepara um projeto para o Claude Code gastando menos tokens.
Cria o .claude/settings.json (permissões, LSP e formatação), as regras, o .mcp.json
e o CLAUDE.md a partir de um modelo. Não sobrescreve o que já existe.

Uso:
  $cmd init [diretório] [linguagem]

  diretório   pasta do projeto; "." ou omitido: a atual (obrigatório com linguagem)
  linguagem   ${LINGUAGENS// /, }
              omitida: modelo sem linguagem, sem LSP, formatação nem Context7

Exemplos:
  $cmd init .              modelo sem linguagem na pasta atual
  $cmd init . go           projeto Go na pasta atual
  $cmd init ~/api python   projeto Python em ~/api

Ajuda: $cmd --help
EOF
}

falhar() {
  {
    echo "erro: $1"
    echo "uso: $(basename "$0") init [diretório] [linguagem]"
    echo "linguagens: $LINGUAGENS"
  } >&2
  exit 1
}

eh_linguagem() {
  case " $LINGUAGENS " in
    *" $1 "*) return 0 ;;
    *) return 1 ;;
  esac
}

case "${1:-}" in
  "" | -h | --help | help) ajuda; exit 0 ;;
esac
[ "$1" = init ] || falhar "o primeiro parâmetro deve ser init"
[ $# -le 3 ] || falhar "parâmetros demais"
TARGET="${2:-.}"
LINGUAGEM="${3:-}"
if eh_linguagem "$TARGET"; then
  falhar "\"$TARGET\" é uma linguagem; informe antes o diretório (init . $TARGET). Para uma pasta com esse nome, use ./$TARGET"
fi
if [ -n "$LINGUAGEM" ] && ! eh_linguagem "$LINGUAGEM"; then
  falhar "linguagem desconhecida: $LINGUAGEM"
fi

# readlink: pelo link h2c, $0 aponta para ~/.local/bin, não para o repositório.
REPO="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)"
SRC="$REPO/projeto/${LINGUAGEM:-default}"
COMUM="$REPO/projeto/comum"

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

# Mostra como instalar o plugin de LSP que o settings.json liga e, se faltar no PATH, o binário dele.
avisar_lsp() {
  local plugin binario instalar
  case "$LINGUAGEM" in
    python) plugin=pyright-lsp binario=pyright-langserver instalar="uv tool install 'pyright[nodejs]'" ;;
    go) plugin=gopls-lsp binario=gopls instalar="go install golang.org/x/tools/gopls@latest" ;;
    swift) plugin=swift-lsp binario=sourcekit-lsp
      if [ "$(uname -s)" = Darwin ]; then
        instalar="xcode-select --install"
      else
        instalar="# instale a toolchain: https://www.swift.org/install/"
      fi ;;
    typescript) plugin=typescript-lsp binario=typescript-language-server
      instalar="npm install -g typescript-language-server typescript" ;;
    *) return 0 ;;
  esac
  echo "LSP: o settings.json liga o plugin $plugin, mas não o instala. Se ainda não o instalou, rode:"
  printf '  cd %q\n' "$(cd "$TARGET" && pwd)"
  command -v "$binario" >/dev/null || echo "  $instalar   # $binario não está no PATH"
  echo "  claude plugin install $plugin@claude-plugins-official --scope project"
}

# O modelo sem linguagem não liga o Context7 (enabledMcpjsonServers vazio); o .mcp.json só geraria pedido de aprovação.
if [ -n "$LINGUAGEM" ]; then
  mkdir -p "$TARGET/.claude/rules"
  for rule in "$COMUM"/rules/*.md; do
    copiar_se_ausente "$rule" "$TARGET/.claude/rules/$(basename "$rule")"
  done
  copiar_se_ausente "$COMUM/.mcp.json" "$TARGET/.mcp.json"
fi

# Todos os templates começam por este título, que continua lá depois de o usuário preencher a seção.
if grep -qxF '## Arquitetura' "$TARGET/CLAUDE.md" 2>/dev/null; then
  echo "$TARGET/CLAUDE.md já tem a seção Arquitetura; não acrescentei o template. Compare com $SRC/CLAUDE.template.md"
else
  printf '\n' >> "$TARGET/CLAUDE.md"
  cat "$SRC/CLAUDE.template.md" >> "$TARGET/CLAUDE.md"
  echo "atualizado: $TARGET/CLAUDE.md"
fi

grep -qxF '.claude/settings.local.json' "$TARGET/.gitignore" 2>/dev/null \
  || echo '.claude/settings.local.json' >> "$TARGET/.gitignore"
echo "Revise os caminhos de deny em .claude/settings.json antes de commitar."
if [ -z "$LINGUAGEM" ]; then
  cat <<EOF
Projeto iniciado com o modelo sem linguagem. Se o projeto for de outra linguagem, adeque:
- Com modelo próprio (python, go, dart, swift, typescript): prefira $(basename "$0") init <diretório> <linguagem>,
  num projeto ainda sem .claude/settings.json e sem a seção Arquitetura no CLAUDE.md.
- Context7 não foi configurado: para ligá-lo, copie $COMUM/.mcp.json para a raiz,
  $COMUM/rules/context7.md para .claude/rules/ e ponha "context7" em enabledMcpjsonServers.
- Sem LSP nem hook de formatação: acrescente-os ao .claude/settings.json conforme a linguagem.
- No CLAUDE.md, ajuste a estrutura de pastas da Arquitetura e acrescente os comandos de teste e lint.
EOF
else
  echo "O Context7 lê a chave de CONTEXT7_API_KEY; exporte-a no shell antes de abrir o Claude Code."
  avisar_lsp
fi
