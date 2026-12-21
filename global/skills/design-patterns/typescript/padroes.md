# TypeScript / JavaScript: padrões GoF

Versões (`tsconfig.json` e runtime): decorators TC39 no TS 5.0+ (sem
`experimentalDecorators`); `structuredClone` no Node 17+; sem `strict: true` a checagem de
exaustividade perde força.

| Padrão | Forma idiomática |
|---|---|
| Factory Method | função que recebe config (union) e retorna a interface |
| Abstract Factory | interface de fábrica implementada por objeto literal |
| Builder | objeto de opções com destructuring e defaults; fluente só com etapas |
| Prototype | `structuredClone` (não copia funções nem o protótipo) e spread; `clone()` explícito em classes |
| Singleton | export do módulo |
| Adapter | função ou objeto literal que satisfaz a interface (tipagem estrutural; o fake de teste também) |
| Bridge | composição pelo construtor |
| Composite | union recursiva ou interface |
| Decorator | função de ordem superior; decorators TS 5 (`@log`) em frameworks (NestJS, Angular) |
| Facade | módulo com poucas funções exportadas |
| Flyweight | `Map` de valores congelados (`Object.freeze`) |
| Proxy | wrapper explícito com a mesma interface (mais legível e tipável); `Proxy` nativo só para casos dinâmicos |
| Chain of Responsibility | array de handlers percorrido em ordem |
| Command | objeto `{ execute, undo }` |
| Iterator | `function*` / `async function*`, `[Symbol.iterator]` |
| Mediator | classe coordenadora que assina os eventos dos colegas |
| Memento | estado `Readonly` imutável guardado por referência |
| Observer | `Set` de listeners e `subscribe` que retorna o unsubscribe (chame no cleanup); `EventTarget`/`EventEmitter`, signals, stores, RxJS |
| State | union discriminada; estados inválidos irrepresentáveis |
| Strategy | parâmetro do tipo função |
| Template Method | função com hooks; classe abstrata só se o framework usa classes |
| Visitor | union + `switch` exaustivo com atribuição a `never` |

## Armadilhas

- Hierarquias de classes abstratas onde uma union resolveria.
- Singletons duplicados por bundles ou HMR (o mesmo módulo carregado duas vezes).
- Spread achando que é cópia profunda: `{ ...obj }` compartilha os objetos aninhados.
