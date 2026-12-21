# Swift: arquitetura

## Princípios
- `struct` por padrão; `class` só quando precisar de identidade ou referência compartilhada.
- Orientação a protocolos: dependa de protocolos, não de tipos concretos.
- Concorrência estruturada com `async/await`; trate avisos de `Sendable` como erros.

## Padrões preferidos
- **MVVM**: View (SwiftUI) sem lógica; ViewModel `@Observable` (iOS 17+) ou `ObservableObject` em versões anteriores.
- **Injeção pelo `init`**: serviços passados como protocolo (`init(api: APIClient)`).
- **Enums com valores associados** para estados: `enum Estado { case carregando, pronto([Item]), erro(Error) }`.
- **Actors** para estado mutável compartilhado entre tarefas; `@MainActor` para o que atualiza a UI.
- **Erros**: tipos próprios conformes a `Error`; `throws` para falhas esperadas, `Result` em APIs de callback.
- **Repository / Service** atrás de protocolos, com implementações reais e fakes.
- **Extensions** para organizar conformidades a protocolos.

## Evitar
- Force unwrap (`!`) e `try!` fora de testes.
- Singletons acessados diretamente (`Servico.shared`) dentro de lógica testável; injete.
- ViewControllers ou Views "massivas".
- Herança de classes onde um protocolo resolve.
- Callbacks aninhados quando `async/await` está disponível.

## Testes
- XCTest ou Swift Testing (`@Test`); fakes conformes aos protocolos.
- Testar ViewModels isoladamente, sem UI.
