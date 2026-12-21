# Swift: padrões GoF

Versões (`Package.swift` ou projeto Xcode): `async`/`await` e actors 5.5+; `if`/`switch`
como expressão 5.9+; `@Observable` iOS 17+/macOS 14+; concorrência estrita no Swift 6.

| Padrão | Forma idiomática |
|---|---|
| Factory Method | `static func make(...)` que retorna `any Protocolo` |
| Abstract Factory | protocol de fábrica; em SwiftUI, temas via `Environment` dispensam a fábrica |
| Builder | memberwise init com defaults; métodos fluentes por cópia se houver acumulação; `@resultBuilder` para DSLs |
| Prototype | structs (cópia por valor); `init(copy:)` para classes |
| Singleton | `static let shared` + `private init()`, injetado por protocol com `.shared` só como default; `actor`/`@MainActor` se mutável |
| Adapter | `extension Tipo: Protocolo`; struct wrapper se o adaptado tem estado ou delegate |
| Bridge | protocol como propriedade |
| Composite | `indirect enum` ou protocol; SwiftUI já é um (`some View`) |
| Decorator | wrapper que conforma ao mesmo protocol; property wrappers para propriedades |
| Facade | tipo que orquestra serviços |
| Flyweight | cache por chave com instâncias compartilhadas |
| Proxy | wrapper ou `actor`; `lazy var` (virtual); `@dynamicMemberLookup` (encaminhamento) |
| Chain of Responsibility | array de closures reduzido; responder chain do UIKit |
| Command | struct com closures; `UndoManager` |
| Iterator | `Sequence` + `IteratorProtocol`; `AsyncSequence` |
| Mediator | Coordinator |
| Memento | struct `Codable` guardada por valor (persiste em disco) |
| Observer | `@Observable`, Combine, `AsyncStream`; `NotificationCenter` só para eventos do sistema |
| State | enum com valores associados + `switch` |
| Strategy | closure, ou struct de closures com membros `static` (protocol witness) |
| Template Method | protocol + extension com implementação padrão; subclasse só se o framework impõe (UIKit) |
| Visitor | enum + `switch` exaustivo |

## Armadilhas

- Protocols com `associatedtype` cedo demais: trazem `any`/`some`; uma struct de closures
  costuma resolver.
- Ciclos de retenção em Observer, Command e closures: `[weak self]` e guarde os
  `AnyCancellable`.
