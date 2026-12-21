# Go: padrões GoF

Versões (`go.mod`): generics 1.18+; `sync.OnceValue`/`OnceFunc` 1.21+; `iter.Seq`,
range-over-func e `unique` 1.23+.

| Padrão | Forma idiomática |
|---|---|
| Factory Method | `NewX(cfg) (X, error)` que retorna a interface |
| Abstract Factory | interface com `Queue()`, `Blob()` etc., uma implementação por provedor |
| Builder | functional options `New(addr, opts ...Option)`; `Option func(*S) error` se validar; ou struct `Config` com zero values úteis |
| Prototype | `Clone()` explícito com `slices.Clone` e `maps.Clone` |
| Singleton | criar no `main` e injetar; se inevitável, `sync.OnceValue` |
| Adapter | struct que implementa a interface do consumidor; para interface de um método, tipo função com método (`http.HandlerFunc`) |
| Bridge | campo do tipo interface |
| Composite | interface `Node` implementada por folha e grupo |
| Decorator | middleware `func(Handler) Handler`; embutir e sobrescrever só o necessário |
| Facade | a fronteira do pacote: API exportada pequena, o resto em `internal/` |
| Flyweight | mapa de valores imutáveis protegido por `sync.Mutex`; `unique.Make` para comparáveis |
| Proxy | wrapper com a mesma interface; `sync.Once` para lazy |
| Chain of Responsibility | cadeia de middlewares `func(next Handler) Handler` |
| Command | `func()`; struct com `Do`/`Undo` quando precisar desfazer |
| Iterator | `iter.Seq[T]` + `for range`; paginação de API com `iter.Seq2[Item, error]` |
| Mediator | struct central com channels ou callbacks |
| Memento | struct de snapshot com campos não exportados |
| Observer | callbacks ou channels; assíncrono: `chan E` com buffer por assinante e política explícita para buffer cheio (bloquear, descartar ou fechar) |
| State | tipo `iota` + tabela de transições; interface por estado (`Pay`, `Ship`) se o comportamento for rico |
| Strategy | campo do tipo `func` ou interface pequena (como `slices.SortFunc`) |
| Template Method | função que recebe os passos (funções ou interface pequena) |
| Visitor | type switch (sem exaustividade: use o linter `exhaustive`); para AST do Go, `ast.Inspect` |

## Armadilhas

- Embedding não é herança: não há dispatch virtual de volta ao "filho". Não imite classe
  abstrata com ele.
- Nomes `IUserService`/`UserServiceImpl`; pacotes `patterns/`, `factories/`, `utils/`.
  Organize por domínio.
- Singleton em variável de pacote mutável quebra `t.Parallel()`.
- Channel sem dono definido para o `close`.
- Enviar para um channel segurando lock: um assinante lento trava todos.
