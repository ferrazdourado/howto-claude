## Arquitetura
<!-- Preencha em poucas linhas. É o que mais reduz tokens: o Claude deixa de reexplorar o projeto a cada sessão. -->
- Propósito: <o que o sistema faz, em uma frase>
- Estrutura:
  - `src/<pacote>/domain/`: entidades e regras
  - `src/<pacote>/services/`: casos de uso
  - `src/<pacote>/infra/`: banco, HTTP, integrações
  - `tests/`: espelha `src/`
- Fluxo principal: <ex.: requisição → handler → serviço → repositório → banco>
- Decisões que não devem ser revertidas: <ex.: valores monetários em centavos; sem ORM no domínio>
- Armadilhas: <comportamentos não óbvios, dependências frágeis, arquivos gerados>

## Comandos
- Testes da tarefa: `pytest -q --tb=short <caminhos alterados>`; suíte completa: `pytest -q`
- Lint: `ruff check --output-format=concise`
- Tipos: `mypy` (mostrar só as linhas de erro)
- Formatação: `ruff format` (aplicada automaticamente por hook)
- Ao terminar cada tarefa: commite.
