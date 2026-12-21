# TypeScript / JavaScript: arquitetura

## Princípios
- `strict: true` no tsconfig; nada de `any` novo (use `unknown` e refine).
- Núcleo funcional, casca imperativa: regras em funções puras, efeitos (I/O, rede, DOM) nas bordas.

## Padrões preferidos
- **Unions discriminadas** para estados: `type Estado = { tipo: "carregando" } | { tipo: "ok"; dados: Item[] } | { tipo: "erro"; erro: string }`, com `switch` exaustivo (`never`).
- **Validação nas bordas** com um schema (zod ou o que o projeto usa) para dados externos; dentro do sistema, confie nos tipos.
- **Injeção por parâmetro**: funções e classes recebem dependências (cliente HTTP, repositório) em vez de importá-las diretamente.
- **Adapter / Repository** para APIs e banco; o domínio não conhece o fetch nem o ORM.
- **Result** para falhas esperadas quando o projeto adota; exceções para falhas inesperadas.
- **Imutabilidade**: `readonly`, `as const`, sem mutar argumentos.
- **Unions de literais** em vez de `enum`, salvo se o projeto já usa enums.

## Evitar
- `any`, `as` para forçar tipos e `!` (non-null assertion) sem justificativa.
- Barrel files (`index.ts` reexportando tudo) em projetos grandes; pioram build e ciclos de import.
- Classes onde funções resolvem.
- Lógica de negócio em componentes de UI.
- Promises sem `await` nem tratamento de erro.

## Testes
- Vitest ou o runner do projeto; testes de funções puras sem mocks.
- Mocks só nas bordas (rede, tempo, aleatoriedade).
