# Go: arquitetura

## Princípios
- Simplicidade e legibilidade acima de abstração. Código idiomático vence padrão de outra linguagem.
- Organize por funcionalidade (`internal/sessao`, `internal/tunel`), não por camada técnica.

## Padrões preferidos
- **Aceite interfaces, retorne structs**: interfaces pequenas, definidas no pacote que as consome.
- **Construtores** `NewX(deps...) *X`; dependências explícitas, sem estado global.
- **Functional options** (`WithTimeout(d)`) quando o construtor tiver muitos parâmetros opcionais.
- **Erros**: envolva com `fmt.Errorf("abrindo túnel: %w", err)`; use erros sentinela ou tipados e compare com `errors.Is` / `errors.As`.
- **Context**: `ctx context.Context` como primeiro parâmetro em tudo que faz I/O ou pode ser cancelado.
- **Concorrência**: `errgroup` para grupos de goroutines; quem cria a goroutine é responsável por encerrá-la; canais para comunicar, mutex para proteger estado.
- **Adapter**: isole bibliotecas externas (OpenVPN, WireGuard, Keycloak) atrás de uma interface do seu pacote.

## Evitar
- `panic` em código de biblioteca; retorne erro.
- Interfaces "grandes" criadas antes de existir um segundo uso.
- Getters/setters desnecessários; campos exportados quando fizer sentido.
- `init()` com efeitos colaterais.
- Goroutines sem caminho de encerramento (vazamento).

## Testes
- Table-driven tests com `t.Run`.
- Fakes simples implementando as interfaces; `httptest` para HTTP.
- `go test -race` em código concorrente.
