# Python: padrões GoF

Versões (`requires-python`): `match`, `X | Y` e `dataclass(slots=True)` 3.10+;
`assert_never`, `Self` e `StrEnum` 3.11+.

| Padrão | Forma idiomática |
|---|---|
| Factory Method | função com `match`; `@classmethod` alternativo (`from_x`) |
| Abstract Factory | `Protocol` com métodos de criação |
| Builder | kwargs com default, dataclass, `dataclasses.replace`; fluente só com etapas (query builders) |
| Prototype | `copy.copy` e `copy.deepcopy` |
| Singleton | o próprio módulo; `functools.cache` para lazy; nunca metaclasse |
| Adapter | classe que satisfaz um `Protocol` |
| Bridge | dataclass com campo `Protocol` |
| Composite | classes com `children` e a mesma operação |
| Decorator | `@decorator` (com `functools.wraps`) envolve funções; para objetos, wrapper que satisfaz o mesmo `Protocol` |
| Facade | módulo ou classe fina que orquestra |
| Flyweight | `functools.cache`, `__slots__`, dataclass frozen |
| Proxy | wrapper com `__getattr__`; descriptors para acesso a atributos |
| Chain of Responsibility | lista de callables; retornar `None` = repassar |
| Command | callable; dataclass serializável para fila |
| Iterator | generator (`yield`, `yield from`), `__iter__` |
| Mediator | classe coordenadora |
| Memento | dataclass `frozen=True` |
| Observer | lista de callbacks; `blinker`, signals do Django; `asyncio.Queue` para async |
| State | `StrEnum` + dict de transições; máquinas grandes: `python-statemachine` ou `transitions` |
| Strategy | callable passado como argumento; `functools.partial` para configurar |
| Template Method | funções que recebem os passos; context manager para setup → corpo → teardown; ABC só com implementação compartilhada |
| Visitor | `match` + `assert_never`; `singledispatch` para tipos de terceiros; AST do Python: `ast.NodeVisitor` |

## Armadilhas

- Getters e setters Java (`get_name()`). Use atributos e, se preciso, `@property`.
- Classe com só `__init__` e um método: é uma função.
- Metaclasses para padrões simples.
- Hierarquias de `ABC` só para tipagem, quando um `Protocol` resolve sem acoplar.
