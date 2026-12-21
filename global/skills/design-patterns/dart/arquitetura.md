# Dart / Flutter: arquitetura

## Princípios
- Widgets só desenham; regra de negócio fica fora da UI.
- Estado imutável; a UI reage a mudanças de estado.
- Siga a solução de gerência de estado já adotada no projeto (Riverpod, Bloc ou outra); não misture.

## Padrões preferidos
- **Camadas**: `presentation` (widgets, controllers) → `domain` (entidades, casos de uso) → `data` (repositórios, fontes de dados).
- **Repository**: a UI e os casos de uso dependem de uma classe abstrata; a implementação concreta fica em `data`.
- **Sealed classes (Dart 3)** para estados e resultados: `sealed class ConexaoState` com `Conectado`, `Desconectado`, `Erro`; use `switch` exaustivo.
- **Result** em vez de exceções para falhas esperadas: `sealed class Result<T>` com `Ok` e `Falha`.
- **Imutabilidade**: classes com campos `final` e `copyWith`; `freezed` se o projeto já usa.
- **Injeção de dependência** pelo provider/locator do projeto, nunca instanciando serviços dentro de widgets.
- **Widgets pequenos** e `const` sempre que possível.

## Evitar
- Lógica de negócio, chamadas HTTP ou acesso a banco dentro de `build()`.
- `setState` para estado compartilhado entre telas.
- Esquecer `dispose()` de controllers, streams e timers.
- Editar arquivos gerados (`*.g.dart`, `*.freezed.dart`).
- `dynamic` sem necessidade.

## Testes
- Testes unitários para casos de uso e repositórios com fakes.
- Widget tests para fluxos de tela; golden tests só para componentes estáveis.
