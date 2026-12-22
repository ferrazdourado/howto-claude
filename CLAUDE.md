
## Arquitetura
<!-- Preencha em poucas linhas. É o que mais reduz tokens: o Claude deixa de reexplorar o projeto a cada sessão. -->
- Propósito: Este sistema serve de base para criação de projetos em liguagens utilizando o `Claude Code`, melhorando a eficiência do modelo além de economizar tokens. O `./scripts/install.sh` serve para iniciar as configurações do `Claude Code` e adicionar `SKILLs`. Já o `./scripts/novo-projeto.sh init [diretório] [linguagem]` serve para começar um novo projeto.
- Estrutura:
  - `src/<pacote>/domain/`: entidades e regras
  - `src/<pacote>/services/`: casos de uso
  - `src/<pacote>/infra/`: banco, HTTP, integrações
  - `tests/`: espelha `src/`
- Fluxo principal: <ex.: requisição → handler → serviço → repositório → banco>
- Decisões que não devem ser revertidas: <ex.: valores monetários em centavos; sem ORM no domínio>
- Armadilhas: <comportamentos não óbvios, dependências frágeis, arquivos gerados>

## Salvando contexto
- Caso exista MCPs conectados utilizando contexto sem necessidade, me avise e me oriente como desabilitar, adicionando a configuração local `.claude/settings.json` ou via aba de configuração. Faça o mesmo para `Tools`.

## Comandos
- Ao terminar cada tarefa: commite.
