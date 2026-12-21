## Arquitetura
<!-- Preencha em poucas linhas. É o que mais reduz tokens: o Claude deixa de reexplorar o projeto a cada sessão. -->
- Propósito: <o que o sistema faz, em uma frase>
- Estrutura:
  - `src/domain/`: tipos e regras puras
  - `src/services/`: casos de uso
  - `src/adapters/`: API, banco, UI
  - `tests/` ou `*.test.ts` ao lado do código
- Fluxo principal: <ex.: requisição → handler → serviço → repositório → banco>
- Decisões que não devem ser revertidas: <ex.: valores monetários em centavos; sem ORM no domínio>
- Armadilhas: <comportamentos não óbvios, dependências frágeis, arquivos gerados>

## Comandos
- Testes da tarefa: `npx vitest run <arquivos alterados> --reporter=dot`; suíte completa: `npx vitest run --reporter=dot`
- Tipos: `npx tsc --noEmit`
- Lint: `npx eslint <arquivos alterados>`
- Formatação: `prettier` (aplicada automaticamente por hook)
- Não leia `node_modules/`, `dist/` nem arquivos `*.min.js`.
- Ao terminar cada tarefa: commite.
