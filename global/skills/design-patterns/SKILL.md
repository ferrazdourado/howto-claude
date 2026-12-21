---
name: design-patterns
description: Arquitetura e padrões de projeto (os 22 do GoF) aplicados de forma idiomática em Dart/Flutter, Go, Python, Swift e TypeScript/JavaScript. Use ao propor arquitetura, refatorar, revisar estrutura de código, ou escolher, aplicar, explicar ou comparar um design pattern. Use também, mesmo sem a palavra "padrão", diante de switch/if por tipo que cresce a cada variante, construtor com muitos parâmetros, acoplamento a SDK externo, herança que explode, middleware, undo/redo, eventos e máquinas de estado, e para apontar overengineering.
---

# Arquitetura e padrões de projeto

Conceito, estrutura e "pares que confundem" dos padrões GoF não estão aqui: use o que você
já sabe ou https://refactoring.guru/design-patterns/catalog. Estes arquivos guardam só as
preferências e as formas idiomáticas que mudam o resultado.

## O que ler, e só isso

Abra apenas a pasta da linguagem do código em questão (num monorepo, a do trecho).

| Linguagem | Detecção | Pasta |
|---|---|---|
| Dart / Flutter | `pubspec.yaml` | `dart/` |
| Go | `go.mod` | `go/` |
| Python | `pyproject.toml`, `requirements.txt` | `python/` |
| Swift | `Package.swift`, `.xcodeproj` | `swift/` |
| TypeScript / JavaScript | `package.json`, `tsconfig.json` | `typescript/` (em JS, ignore os tipos) |

| Tarefa | Arquivo da pasta |
|---|---|
| Propor arquitetura, estruturar módulo ou feature | `arquitetura.md` |
| Escolher, aplicar ou explicar um padrão GoF | `padroes.md` |
| Refatorar ou revisar estrutura | os dois |
| Comparar linguagens, a pedido | `padroes.md` de cada linguagem pedida |

Outra linguagem: só este arquivo.

## Regras gerais

- Siga primeiro os padrões que o projeto já usa; só proponha mudança com justificativa.
- Prefira a solução mais simples que resolve o problema atual. Não crie abstração para um
  único uso.
- Separe regra de negócio de infraestrutura (banco, rede, UI, frameworks).
- Dependências entram pelo construtor ou por parâmetro, nunca por estado global.

## Fluxo ao aplicar um padrão

1. Veja se o projeto já resolve o mesmo problema. A convenção local vence a versão de livro.
2. Nomeie a dor concreta, presente ou claramente a caminho: o segundo provedor em
   andamento, o teste que precisa de fake, o `switch` com cinco casos. Sem dor, sem padrão.
3. Use a forma idiomática de `padroes.md`. Se o recurso nativo resolve, use-o e diga que
   ele *é* o padrão: o leitor ganha o vocabulário sem a cerimônia.
4. Implemente a menor versão. Nada de pontos de extensão que ninguém pediu.
5. Diga em uma frase o custo: o que o leitor ganha e a indireção que passa a seguir.

## Forma simples antes da forma de livro

- **Strategy, Command, Decorator, Chain, Factory Method:** comece com função ou closure.
  Promova a tipo quando houver vários métodos, estado, `undo`, serialização ou metadados.
- **Template Method:** função que recebe os passos. Herança só quando o framework impõe.
- **State, Visitor, Composite simples:** enum/union com `switch` exaustivo. Um tipo por
  estado só com muito comportamento por estado. Visitor clássico (`accept`) só com
  hierarquia aberta a terceiros ou framework que o exige.
- **Builder:** o recurso nativo de opções da linguagem. Builder de verdade só com etapas
  ou validação no fim.
- **Singleton:** criar na raiz da aplicação (composition root) e injetar.
- **Observer:** o mecanismo da plataforma. Cuide do unsubscribe, do erro de um assinante
  e da escolha entre entrega síncrona e assíncrona.
- **Adapter:** interface definida no consumidor, só com o que ele usa. É o padrão de maior
  retorno em testabilidade.
- **Abstract Factory e Bridge:** só com duas ou mais famílias ou dimensões reais.
- **Flyweight:** só depois de medir a memória.
- **Facade e Mediator:** coordenam e delegam, sem regra de negócio, ou viram god object.

## Sinais de overengineering

Aponte-os em revisões com o mesmo empenho com que aponta a falta de um padrão:

- Interface com uma implementação, sem fake em teste nem segunda implementação à vista.
- Factory que só repassa ao construtor.
- Singleton para estado mutável global: esconde dependências e quebra testes paralelos.
- Classe de um método só (Strategy, Command) numa linguagem com funções.
- Qualquer item da lista anterior na forma de livro sem motivo.
- Padrão no nome (`UserManagerFactoryProvider`). O nome diz o que o código faz no domínio.

A régua: se apagar a abstração e embutir o código deixa tudo mais claro e não dói em lugar
nenhum, ela não pagava o próprio custo.

## Como responder

- **Propor ou aplicar:** o sintoma com `arquivo:linha`; o padrão e por que não o vizinho;
  o código idiomático; o custo em uma frase; o link do refactoring.guru.
- **Revisar:** padrões mal aplicados, com a versão simplificada, e dores que um padrão
  resolveria. Nada para código que funciona e não muda.
- **Explicar:** intenção, problema, exemplo na linguagem do usuário, quando evitar e
  padrões relacionados.

Link: `https://refactoring.guru/design-patterns/<slug>/<lang>/example`, com `<lang>` em
`go`, `typescript`, `python` ou `swift` e `<slug>` o nome em kebab-case
(`chain-of-responsibility`). Dart não tem exemplo: use
`https://refactoring.guru/design-patterns/<slug>`.
