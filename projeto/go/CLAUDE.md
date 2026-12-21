## Arquitetura
<!-- Preencha em poucas linhas. É o que mais reduz tokens: o Claude deixa de reexplorar o projeto a cada sessão. -->
- Propósito: <o que o sistema faz, em uma frase>
- Estrutura:
  - `cmd/<app>/`: ponto de entrada
  - `internal/<funcionalidade>/`: código por funcionalidade
  - `pkg/`: só o que for reutilizado fora do módulo
- Fluxo principal: <ex.: requisição → handler → serviço → repositório → banco>
- Decisões que não devem ser revertidas: <ex.: valores monetários em centavos; sem ORM no domínio>
- Armadilhas: <comportamentos não óbvios, dependências frágeis, arquivos gerados>

## Comandos
- Testes da tarefa: `go test ./<pacote alterado>/... -run <Teste>`; suíte completa: `go test ./...`
- Código concorrente: `go test -race ./<pacote>/...`
- Verificação: `go vet ./...` e `golangci-lint run`
- Formatação: `gofmt` (aplicada automaticamente por hook)
- Ao terminar cada tarefa: commite.
