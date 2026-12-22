
## Arquitetura
- Propósito: Este sistema serve de base para criação de projetos em linguagens utilizando o `Claude Code`, melhorando a eficiência do modelo além de economizar tokens. O `./scripts/install.sh` serve para iniciar as configurações do `Claude Code` e adicionar `SKILLs`. Já o `./scripts/novo-projeto.sh init [diretório] [linguagem]` (comando `h2c`, criado pelo `install.sh`) serve para começar um novo projeto.
- Estrutura:
  - `global/`: o que vai para `~/.claude/` (`CLAUDE.md`, `settings.json`, `agents/`, `skills/`)
  - `global/skills/design-patterns/`: `SKILL.md` é o índice; o conteúdo específico fica numa pasta por linguagem
  - `projeto/<linguagem>/`: `settings.json` e `CLAUDE.template.md` de cada modelo; `default/` é o modelo sem linguagem
  - `projeto/comum/`: `.mcp.json` e `rules/` copiados para todo projeto com linguagem
  - `local/`: exemplo de `.claude/settings.local.json`
  - `scripts/`: `install.sh` e `novo-projeto.sh`
- Fluxo principal:
  - `install.sh`: `global/` → `~/.claude/` (links simbólicos; `settings.json` é mesclado com `jq`)
  - `novo-projeto.sh`: `projeto/<linguagem>/` + `projeto/comum/` → cópia no projeto de destino
- Decisões que não devem ser revertidas:
  - Os scripts não sobrescrevem sem backup o que já existe no destino; item diferente é pulado com aviso.
  - Os modelos se chamam `CLAUDE.template.md`: com o nome `CLAUDE.md`, o Claude Code os carregaria como instrução de subpasta.
  - O Context7 só é ligado em projetos com linguagem, nunca em `global/` nem em `default/`.
- Armadilhas:
  - `CLAUDE.md`, agentes e skills de `global/` são links em `~/.claude/`: editá-los aqui vale para todos os projetos. Já `global/settings.json` só vale depois de rodar `install.sh`.
  - O merge do `settings.json` une listas: remover um item em `global/settings.json` não o remove de `~/.claude/settings.json`.
  - `novo-projeto.sh` detecta modelo já aplicado pelo título `## Arquitetura`; todo template precisa começar por ele.
  - Linguagem nova: criar `projeto/<linguagem>/`, incluir em `LINGUAGENS` e em `avisar_lsp` (se houver plugin de LSP) no `novo-projeto.sh` e atualizar o README.
  - Mudou estrutura ou uso dos scripts: atualize o README, que descreve ambos.

## Salvando contexto
- Caso exista MCPs conectados utilizando contexto sem necessidade, me avise e me oriente como desabilitar, adicionando a configuração local `.claude/settings.json` ou via aba de configuração. Faça o mesmo para `Tools`.

## Comandos
- Ao terminar cada tarefa: commite.
