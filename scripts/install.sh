#!/usr/bin/env bash
# Liga as configurações globais deste repositório em ~/.claude por links simbólicos.
#
# CLAUDE.md: se já existir um arquivo que não seja link, ele vai para
# ~/.claude/backup-<data>/ e o link toma o lugar.
#
# settings.json: não é link. As chaves do repositório são mescladas no arquivo
# existente (atualiza as que já existem, acrescenta as que faltam, mantém o resto),
# com backup antes de alterar.
#
# rules/, agents/ e skills/: liga item por item e só acrescenta o que falta.
# Itens que já estão em ~/.claude (de outros plugins, do claude.ai ou feitos à mão)
# nunca são movidos nem sobrescritos. A única exceção é uma cópia idêntica à do
# repositório: ela vai para o backup e vira link, sem perda de conteúdo.
#
# h2c: link em ~/.local/bin para scripts/novo-projeto.sh, para rodá-lo de qualquer pasta.
# Um h2c que já exista e não seja deste repositório é pulado com aviso.
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
DEST="$HOME/.claude"
BACKUP="$DEST/backup-$(date +%Y%m%d-%H%M%S)"

# Antes de qualquer alteração, para não deixar a instalação pela metade.
command -v jq >/dev/null || {
  echo "erro: jq não encontrado; é usado para mesclar o settings.json e nos hooks de formatação." >&2
  echo "Instale-o (ex.: brew install jq, sudo apt install jq) e rode de novo. Nada foi alterado." >&2
  exit 1
}
mkdir -p "$DEST"

to_backup() {
  mkdir -p "$BACKUP"
  mv "$1" "$BACKUP/"
  echo "backup:  $1 -> $BACKUP/"
}

# Arquivo único: substitui (com backup) o que existir.
link_file() {
  local src="$REPO/global/$1" dst="$DEST/$1"
  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    to_backup "$dst"
  fi
  ln -sfn "$src" "$dst"
  echo "link:    $dst -> $src"
}

# settings.json: mescla as chaves do repositório no arquivo do destino.
# Chaves do repositório sobrescrevem as existentes; objetos aninhados são
# mesclados chave a chave e listas são unidas (itens do destino primeiro, sem
# repetir). As demais ficam intactas.
merge_settings() {
  local src="$REPO/global/settings.json" dst="$DEST/settings.json"
  jq empty "$src" || { echo "erro:    $src não é JSON válido" >&2; return 1; }

  # Versões antigas deste script ligavam o arquivo; troca por um arquivo real.
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    rm "$dst"
  fi

  if [ ! -e "$dst" ]; then
    cp "$src" "$dst"
    echo "copiado: $src -> $dst"
    return 0
  fi

  jq empty "$dst" || { echo "erro:    $dst não é JSON válido; nada foi alterado" >&2; return 1; }
  local tmp
  tmp="$(mktemp)"
  jq -s '
    def merge($a; $b):
      if ($a|type) == "object" and ($b|type) == "object" then
        reduce ($b|keys_unsorted[]) as $k ($a; .[$k] = merge(.[$k]; $b[$k]))
      elif ($a|type) == "array" and ($b|type) == "array" then
        $a + ($b - $a)
      else $b end;
    merge(.[0]; .[1])' "$dst" "$src" >"$tmp"
  if cmp -s "$tmp" "$dst"; then
    rm "$tmp"
    echo "ok:      $dst"
    return 0
  fi
  mkdir -p "$BACKUP"
  cp -p "$dst" "$BACKUP/"
  echo "backup:  $dst -> $BACKUP/"
  cat "$tmp" >"$dst"   # escreve no lugar: preserva link para outro local e permissões
  rm "$tmp"
  echo "mesclado: $src -> $dst"
}

# Pasta: liga cada item do repositório que ainda não existe no destino.
link_items() {
  local src_dir="$REPO/global/$1" dst_dir="$DEST/$1"
  [ -d "$src_dir" ] || return 0

  # Versões antigas deste script ligavam a pasta inteira; troca por uma pasta real.
  if [ -L "$dst_dir" ]; then
    if [ "$(readlink "$dst_dir")" = "$src_dir" ]; then
      rm "$dst_dir"
    else
      echo "pulado:  $dst_dir é link para $(readlink "$dst_dir")"
      return 0
    fi
  fi
  mkdir -p "$dst_dir"

  local src name dst
  for src in "$src_dir"/*; do
    [ -e "$src" ] || continue
    name="$(basename "$src")"
    dst="$dst_dir/$name"
    if [ -L "$dst" ]; then
      if [ "$(readlink "$dst")" = "$src" ]; then
        echo "ok:      $dst"
      else
        echo "pulado:  $dst (link para $(readlink "$dst"))"
      fi
    elif [ -e "$dst" ]; then
      if diff -rq "$src" "$dst" >/dev/null 2>&1; then
        to_backup "$dst"
        ln -s "$src" "$dst"
        echo "link:    $dst -> $src (cópia idêntica)"
      else
        echo "pulado:  $dst já existe e difere do repositório; compare com: diff -r \"$src\" \"$dst\""
      fi
    else
      ln -s "$src" "$dst"
      echo "link:    $dst -> $src"
    fi
  done
}

link_h2c() {
  local src="$REPO/scripts/novo-projeto.sh" bin="$HOME/.local/bin"
  local dst="$bin/h2c" rc
  mkdir -p "$bin"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    echo "ok:      $dst"
  elif [ -e "$dst" ] || [ -L "$dst" ]; then
    echo "pulado:  $dst já existe e não aponta para $src"
    return 0
  else
    ln -s "$src" "$dst"
    echo "link:    $dst -> $src"
  fi
  case ":$PATH:" in
    *":$bin:"*) ;;
    *)
      case "${SHELL:-}" in
        */zsh) rc="~/.zshrc" ;;
        */bash) rc="~/.bashrc" ;;
        *) rc="arquivo de configuração do seu shell" ;;
      esac
      echo "aviso: $bin não está no PATH; para usar o h2c, acrescente ao $rc: export PATH=\"\$HOME/.local/bin:\$PATH\""
      ;;
  esac
}

link_file CLAUDE.md
merge_settings
link_items rules
link_items agents
link_items skills
link_h2c

echo "Pronto. Vale a partir da próxima sessão do Claude Code."
