# Dart / Flutter: padrões GoF

Versões (`environment: sdk:` do `pubspec.yaml`): sealed classes, patterns, records e class
modifiers 3.0+; extension types 3.3+. Veja o `analysis_options.yaml` (`one_member_abstracts`
e `avoid_classes_with_only_static_members` já barram formas de livro). Se o projeto usa
`freezed` ou `built_value`, siga-o em vez de escrever `copyWith`, `==` e builders à mão.

| Padrão | Forma idiomática |
|---|---|
| Factory Method | factory constructor no tipo abstrato (como `Random()`); construtor nomeado (`Money.fromCents`) se só quer um nome melhor |
| Abstract Factory | `abstract interface class` injetada; Material × Cupertino via `InheritedWidget`/Provider, mas veja antes se `.adaptive` basta |
| Builder | parâmetros nomeados com `required` e default; cascata `..` para mutáveis (`avoid_returning_this`); builder real só com etapas ou validação |
| Prototype | classe imutável com `copyWith`; `copyWith` com `??` não volta nullable a `null` (sentinela ou `freezed`); coleções mutáveis exigem `List.of`/spread, também rasos |
| Singleton | `final` top-level ou `static final` (lazy), injetado por Provider/Riverpod/`get_it`; evite `factory X() => _instance`, que parece criar objeto novo |
| Adapter | classe com `implements` (tipagem nominal: extension methods não implementam interface); interface de um método vira `typedef` de função |
| Bridge | campo do tipo da interface, recebido no construtor |
| Composite | sealed class recursiva + funções com `switch`; `abstract interface class` se os nós têm muito comportamento ou são abertos; a árvore de widgets já é um |
| Decorator | wrapper com a mesma interface; `http.BaseClient`; `Middleware` do shelf. Mixins não substituem: são fixos na declaração |
| Facade | `lib/src/` privado + `export ... show` em `lib/`; ou classe que orquestra |
| Flyweight | construtor `const` (canonicalizado); factory constructor com cache limitado (LRU ou `WeakReference`); meça na aba Memory do DevTools |
| Proxy | `late final` (lazy nativo); cache do `Future` compartilha chamadas concorrentes (remova a chave em erro transitório); `AsyncMemoizer`; evite `noSuchMethod` |
| Chain of Responsibility | lista de handlers; `Pipeline` do shelf; interceptors do dio (`handler.next`, `resolve`, `reject`) |
| Command | closure (`VoidCallback`); record `({execute, undo})`; classe só para fila persistente ou metadados; Flutter: `Intent` + `Action`, `UndoHistoryController` |
| Iterator | `sync*`/`async*` com `yield`; à mão, `moveNext()` avança e `current` só lê |
| Mediator | classe coordenadora; Cubit no Bloc; em Dart puro, `StreamController.broadcast` |
| Memento | referência ao valor imutável anterior; opaco: classe com campos privados na mesma biblioteca (privacidade é por biblioteca) |
| Observer | `Stream` (`.broadcast()` para vários assinantes; assíncrono por padrão); `ChangeNotifier`/`ValueNotifier`; siga Bloc/Riverpod/signals se o projeto usa |
| State | sealed class + `switch` com patterns, sem `_` onde cada estado é tratado; `enum` com métodos para estados sem dados |
| Strategy | parâmetro do tipo função (`typedef`); enhanced enum; `abstract interface class` se houver vários métodos ou estado |
| Template Method | função com os passos como parâmetros; `mixin` com membro abstrato (não `mixin class`); ciclo de vida de `State` no Flutter |
| Visitor | sealed class + `switch` exaustivo; clássico só se a hierarquia precisa ser aberta a outros pacotes |

## Armadilhas

- Classe abstrata de um método só (`call`, `execute`, `handle`): use um tipo função.
- Classe só com membros estáticos como "fábrica" ou "utils": use funções top-level.
- Cadeia de `is` para simular visitor ou sobrecarga: perde a exaustividade.
- `implements`/`extends` de classe não projetada para isso; declare a intenção com
  `abstract interface`, `final` ou `base`.
- `==`/`hashCode` customizados em classe mutável, ou `==` sem `hashCode`.
- Singleton não atravessa isolates: `Isolate.run` tem sua própria cópia de top-levels.
- `StreamSubscription` sem `cancel()` e `StreamController` sem `close()` vazam.
- Não copie de https://github.com/scottt2/design-patterns-in-dart: GoF literal da era
  Dart 2, com classes de um método e bugs.
