## Arquitetura
<!-- Preencha em poucas linhas. É o que mais reduz tokens: o Claude deixa de reexplorar o projeto a cada sessão. -->
- Propósito: <o que o sistema faz, em uma frase>
- Estrutura:
  - `Sources/<Modulo>/`: código do pacote (ou pastas do app no Xcode)
  - `Views/`, `ViewModels/`, `Services/`
  - `Tests/<Modulo>Tests/`
- Fluxo principal: <ex.: requisição → handler → serviço → repositório → banco>
- Decisões que não devem ser revertidas: <ex.: valores monetários em centavos; sem ORM no domínio>
- Armadilhas: <comportamentos não óbvios, dependências frágeis, arquivos gerados>

## Comandos
- Pacote SwiftPM: `swift build` e `swift test --filter <Teste>`; suíte completa: `swift test`
- Projeto Xcode: `xcodebuild test -scheme <Scheme> -destination '<destino>' -quiet` (sempre com `-quiet`)
- Formatação: `swift format` (aplicada automaticamente por hook)
- Ao terminar cada tarefa: commite.
