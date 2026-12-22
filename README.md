# HowTo Claude

Minhas configurações do Claude Code, versionadas num só lugar: instruções e regras globais, agentes, skill de design patterns, avaliação de MCPs, settings global e modelos de settings por linguagem. Aplico em qualquer máquina com um script.

> Objetivo principal: **reduzir consumo de tokens sem perder qualidade**. A maior parte do gasto excessivo vem de subagentes desnecessários (cada um começa do zero e relê o contexto), de `max effort` usado como padrão e de trocas de modelo no meio da sessão (cada modelo tem cache próprio).

---

## Estrutura

```
howto-claude/
├── README.md
├── global/                              → ligado em ~/.claude/
│   ├── CLAUDE.md                        instruções para todos os projetos
│   ├── settings.json                    settings de usuário
│   ├── agents/
│   │   ├── Explore.md                   busca no código (Haiku)
│   │   ├── test-runner.md               suíte completa de testes (Haiku)
│   │   └── reviewer.md                  revisão sob demanda (Opus, xhigh)
│   └── skills/
│       ├── design-patterns/
│       │   ├── SKILL.md                 índice e regras gerais
│       │   └── <linguagem>/             dart, go, python, swift, typescript
│       │       ├── arquitetura.md
│       │       └── padroes.md
│       └── security-review/
│           └── SKILL.md                 checklist de segurança do diff
├── projeto/                             → modelos para cada repositório
│   ├── comum/
│   │   ├── .mcp.json                    Context7 do projeto
│   │   └── rules/
│   │       └── context7.md              uma consulta por conceito
│   ├── default/     settings.json  CLAUDE.template.md
│   ├── python/      settings.json  CLAUDE.template.md
│   ├── go/          settings.json  CLAUDE.template.md
│   ├── dart/        settings.json  CLAUDE.template.md
│   ├── swift/       settings.json  CLAUDE.template.md
│   └── typescript/  settings.json  CLAUDE.template.md
├── local/
│   └── settings.local.json.example      modelo de .claude/settings.local.json
└── scripts/
    ├── install.sh                       liga global/ em ~/.claude e cria o comando h2c
    └── novo-projeto.sh                  aplica um modelo de projeto (comando h2c)
```

## Instalação

```bash
git clone <url> ~/howto-claude
~/howto-claude/scripts/install.sh
```

Funciona em macOS e Linux e exige o `jq` (`brew install jq`, `sudo apt install jq`); sem ele, o script para antes de alterar qualquer coisa.

O script instala em `~/.claude/`:

- `CLAUDE.md`: vira link simbólico; o arquivo que já existir lá (e não for link) vai para `~/.claude/backup-<data>/`.
- `settings.json`: **não** é link. As chaves de `global/settings.json` são mescladas no arquivo existente com `jq`: atualiza as que já existem, acrescenta as que faltam e mantém as demais. Objetos aninhados são mesclados chave a chave e listas (ex.: `permissions.allow`) são unidas, sem repetir itens. Antes de alterar, copia o original para o backup.
- `rules/`, `agents/` e `skills/`: liga **item por item** e só acrescenta o que falta. Skills, agentes e regras de outras origens (plugins, claude.ai, Orca) ficam intactos. Um item com o mesmo nome que difere do repositório é pulado com aviso; uma cópia idêntica vai para o backup e vira link.
- `h2c`: link em `~/.local/bin/` para `scripts/novo-projeto.sh`, para usá-lo de qualquer pasta. Se essa pasta não estiver no PATH, o script avisa; um `h2c` de outra origem não é sobrescrito.
- Pode rodar de novo a qualquer momento para ligar itens novos do repositório.

Em um projeto novo, dentro da pasta dele:

```bash
h2c init . python
```

O uso é `h2c init [diretório] [linguagem]` (`h2c` é o `scripts/novo-projeto.sh`; sem parâmetros, mostra a ajuda), com `python`, `go`, `dart`, `swift` ou `typescript`. O exemplo copia `projeto/python/settings.json` para `.claude/settings.json`, copia `projeto/comum/rules/` para `.claude/rules/` e `projeto/comum/.mcp.json` para a raiz, acrescenta `projeto/python/CLAUDE.template.md` ao `CLAUDE.md` do projeto e coloca `.claude/settings.local.json` no `.gitignore`. Não sobrescreve `settings.json`, regras nem `.mcp.json` existentes, nem acrescenta o template se o `CLAUDE.md` já tiver a seção `## Arquitetura`. Com `.` ou sem o diretório, aplica na pasta atual. Sem a linguagem (`h2c init .`), aplica `projeto/default/` e não copia o Context7 (regra e `.mcp.json`). Os modelos não se chamam `CLAUDE.md` porque o Claude Code carregaria cada um como instrução de subpasta ao editar este repositório.

> O Claude Code grava no `~/.claude/settings.json` (por exemplo, ao salvar modelo/esforço pelo `/model`). Essas mudanças ficam só lá; rodar o script de novo volta as chaves que estão no repositório para o valor do repositório.

Mudanças em `CLAUDE.md` e `settings.json` valem a partir da próxima sessão (ou após `/clear`). Os hooks de formatação precisam do `jq`.

---

## 1. Instruções globais

Arquivo: [`global/CLAUDE.md`](global/CLAUDE.md)

| Seção | O que define |
|---|---|
| Comunicação | Respostas curtas. |
| Execução e escopo | Implementação, documentação e testes na sessão principal; subagentes só para buscas amplas e suíte completa; nada de Opus/max em subagente sem autorização. |
| Regras de saída | Resumo quando passa, erro completo quando falha; nunca esconder código de saída; não reler o que está no contexto; testes da tarefa a cada tarefa, suíte completa no fim da fase. |
| Skills | Consultar `design-patterns` ao mexer em arquitetura; aplicar `security-review` antes de concluir mudanças em autenticação, dados pessoais, dinheiro ou criptografia. |
| Relatório de fim de tarefa | Até ~10 linhas: Resultado (incluindo o que **não** foi verificado), Decisões para vetar, Pendências. |

**Por que assim:**

- **Modelo e esforço não ficam no CLAUDE.md.** O Claude não troca o próprio modelo por instrução em texto; para obedecer, cria subagentes, que começam sem contexto e custam caro. Modelo e esforço são configuração.
- **Nada de `/clear` entre etapas da mesma funcionalidade.** Limparia o contexto que deixa documentação e testes baratos. Use `/clear` entre funcionalidades diferentes.
- **Pipes que escondem código de saída** (`pytest | tail -20`) fazem um teste que falhou parecer aprovado: o código de saída é o do `tail`.
- **Comandos de linguagem** (pytest, go test…) ficam no `CLAUDE.md` de cada projeto, não aqui.

**Regras** (`global/rules/`, se existir): arquivos `.md` carregados junto com o `CLAUDE.md` global. A do Context7 fica em [`projeto/comum/rules/`](projeto/comum/rules/), para valer só em projetos de código (ver seção 7).

---

## 2. Settings global

Arquivo: [`global/settings.json`](global/settings.json)

| Chave | O que faz | Observação |
|---|---|---|
| `model` | Modelo padrão das sessões. | Escolha no início; trocar no meio invalida o cache e a próxima requisição relê toda a conversa a preço cheio. |
| `language` | Idioma das respostas. | — |
| `disableClaudeAiConnectors` | Impede o Claude Code de carregar os conectores da conta claude.ai (Gmail, Drive, Calendar…). | Não afeta os conectores no claude.ai nem o Claude Duet. Pode ser religado por projeto com `false`. |
| `env.CLAUDE_CODE_SUBAGENT_MODEL` | Modelo dos subagentes **que não definem modelo próprio** (ex.: general-purpose). | Prioridade: parâmetro da chamada → campo `model` do agente → esta variável → modelo da sessão. |
| `enabledPlugins` | Liga/desliga plugins por escopo. | Plugins de LSP dão diagnóstico após cada edição e navegação por símbolo. |
| `modelSettings.<modelo>.effortLevel` | Esforço padrão por modelo. | No arquivo **de usuário**, o `effortLevel` de nível superior é **ignorado** para Opus 5.5, Sonnet 5.5, Haiku 5.5 e Fable 5.2; por isso ele fica aqui dentro. `max` não é aceito como padrão; use `/effort max` quando precisar. |
| `autoCompactWindow` | Janela que dispara a compactação automática, em todos os modelos (200000 aqui). | Mínimo 100000. Janela menor = requisições menores, compactações mais frequentes. Numa tarefa grande: `claude --autocompact 400k`. `modelSettings.<modelo>.autoCompactWindow` (gravado pelo `/autocompact`) tem prioridade para aquele modelo. |

**Fora do arquivo:**

- `/chrome` → desligar **Enabled by default** (as ferramentas do navegador ficam carregadas em toda sessão). Quando precisar: `claude --chrome`.
- Validar o JSON depois de editar: `jq . ~/.claude/settings.json`.

### Variáveis de ambiente úteis

| Variável | Efeito |
|---|---|
| `ENABLE_CLAUDEAI_MCP_SERVERS=false` | Desliga os conectores do claude.ai só na sessão do shell atual. |
| `CLAUDE_CODE_EFFORT_LEVEL` | Trava o esforço; tem prioridade sobre tudo, inclusive o `effort` dos agentes. Útil se o Claude insistir em subir o esforço, mas anula o `xhigh` do reviewer. |
| `CLAUDE_CODE_SUBAGENT_MODEL_FORCE=1` | Força o mesmo modelo em **todos** os subagentes, inclusive Explore e web-fetch. **Evitar**: tiraria esses dois do Haiku. |

---

## 3. Agentes

Pasta: [`global/agents/`](global/agents/)

| Agente | Arquivo | Modelo | Quando roda | Por que existe |
|---|---|---|---|---|
| Explore | [`Explore.md`](global/agents/Explore.md) | Haiku | Buscas amplas no código | Substitui o Explore interno por um mais barato e somente leitura. |
| test-runner | [`test-runner.md`](global/agents/test-runner.md) | Haiku | Suíte completa no fim da fase | A saída longa dos testes fica no contexto dele; volta só o resumo. |
| reviewer | [`reviewer.md`](global/agents/reviewer.md) | Opus, xhigh | **Só quando eu pedir** | Revisor sem viés de quem escreveu, sem permissão de edição. Confere escopo do diff, dependências não pedidas, testes não executados e casos de borda; aciona o `security-review` quando o diff toca em áreas sensíveis. |

- O campo `description` decide **quando** o Claude delega; importa tanto quanto o modelo.
- Campos com nome errado são ignorados sem aviso.
- **Não há agente de documentação** de propósito: documentação sai mais barata e mais correta na sessão principal, onde o código acabou de ser escrito e está no cache.
- **Agente interno `web-fetch`:** roda por padrão no modelo do alias `haiku` e começa **sem** os CLAUDE.md. Para limitar sites, use regras `WebFetch(domain:...)` em `permissions`.

### Campos de frontmatter mais usados

| Campo | Valores |
|---|---|
| `name`, `description` | Obrigatórios. |
| `tools` / `disallowedTools` | Ferramentas permitidas / removidas. Restrição garantida pelo Claude Code, não pelo modelo. |
| `model` | `haiku`, `sonnet`, `opus`, `fable`, ID completo ou `inherit`. |
| `effort` | `low`, `medium`, `high`, `xhigh`, `max`. |
| `maxTurns` | Limite de turnos; resultado marcado como parcial ao atingir. |
| `skills` | Skills pré-carregadas no início (custa tokens em toda execução). |
| `omitClaudeMd` | `true` pula os CLAUDE.md. |
| `isolation` | `worktree` roda numa worktree temporária do git. |

---

## 4. Skills

Skills são carregadas só quando usadas: o `description` no frontmatter decide quando. Dê a cada skill um gatilho próprio; skills com gatilhos sobrepostos competem entre si.

### `design-patterns`

Pasta: [`global/skills/design-patterns/`](global/skills/design-patterns/)

| Arquivo | Conteúdo |
|---|---|
| [`SKILL.md`](global/skills/design-patterns/SKILL.md) | Índice das linguagens e regras gerais. |
| [`dart/`](global/skills/design-patterns/dart/) | Camadas, Repository, sealed classes, Result, imutabilidade. |
| [`go/`](global/skills/design-patterns/go/) | Interfaces pequenas, construtores, functional options, erros com `%w`, context, errgroup. |
| [`python/`](global/skills/design-patterns/python/) | Value objects, Protocol, Repository, service layer, exceções de domínio. |
| [`swift/`](global/skills/design-patterns/swift/) | Structs, protocolos, MVVM, enums com valores associados, actors. |
| [`typescript/`](global/skills/design-patterns/typescript/) | Unions discriminadas, validação nas bordas, injeção por parâmetro, imutabilidade. |

- Um arquivo por linguagem: só a linguagem da tarefa entra no contexto.
- **Não** importe a skill no `CLAUDE.md` com `@...`: isso a carregaria em toda sessão.
- Os arquivos de linguagem são um ponto de partida; ajuste aos padrões que você já usa.

### `security-review`

Arquivo: [`global/skills/security-review/SKILL.md`](global/skills/security-review/SKILL.md)

Checklist aplicado ao diff antes de concluir mudanças em autenticação, autorização, dados pessoais (LGPD), dinheiro, criptografia, uploads ou consultas montadas com entrada do usuário.

| Bloco | O que confere |
|---|---|
| Diff | Escopo, dependências não pedidas, testes de fato executados. |
| Entrada e saída | Validação na entrada, consultas parametrizadas, erros sem vazar dados internos. |
| Autenticação e autorização | Autorização no servidor, validação de tokens (OIDC/Keycloak), nenhuma credencial em código ou log. |
| Dados pessoais | Mínimo necessário; CPF, partes e dados de processos fora de logs e fixtures. |
| Dinheiro | Decimal ou centavos inteiros, operações idempotentes. |
| Criptografia | Bibliotecas padrão, TLS sempre verificado, chaves fora do repositório. |
| Casos de borda | Erros tratados, entradas vazias, duplicadas, grandes e concorrentes. |

A skill não substitui a sua revisão: itens de segurança, dinheiro e autenticação vão para "Decisões para vetar" no relatório, para conferência manual.

---

## 5. Settings por projeto

Pasta: [`projeto/`](projeto/)

### Como as camadas funcionam

| Arquivo | Escopo | Vai para o git? |
|---|---|---|
| `~/.claude/settings.json` | Todos os projetos (padrão) | Sim, neste repositório |
| `.claude/settings.json` | O projeto | Sim, no projeto |
| `.claude/settings.local.json` | Você, naquele projeto | **Não** |

Em conflito, vence o mais específico: **local → projeto → usuário**. O arquivo do projeto deve conter **só o que difere** do global.

### `CLAUDE.md` do projeto: arquitetura primeiro

Cada modelo traz uma seção **Arquitetura** para preencher (propósito, estrutura de pastas, fluxo principal, decisões que não devem ser revertidas, armadilhas) antes da seção de comandos. É o que mais reduz tokens: sem ela, o Claude gasta boa parte de cada sessão reexplorando o projeto. Mantenha em poucas linhas; detalhe longo vai para documentação ou skill do projeto.

### Blocos usados nos modelos

| Bloco | Para quê |
|---|---|
| `enabledPlugins` com LSP | Diagnóstico de tipos e imports logo após cada edição e navegação por símbolo: menos leituras de arquivo e menos ciclos de build. |
| `permissions.allow` | Comandos de rotina sem pedir aprovação. Casam pelo começo: `Bash(go test *)` libera qualquer argumento. `Bash(x:*)` equivale a `Bash(x *)`. |
| `permissions.ask` | Pede confirmação; usado para instalar dependências. |
| `permissions.deny` | Bloqueia. `git push` fica com você; `Read(...)` impede o envio de segredos e dados reais à API. `.claudeignore` **não tem efeito**. `Artifact`, `ScheduleWakeup` e `ListAgents` saem do contexto (~11k tokens fixos por sessão; zero uso no histórico). |
| `hooks.PostToolUse` | Formatação automática após cada edição: determinística, e o Claude não gasta turnos com estilo. Requer `jq`. |
| `effortLevel` | No arquivo de projeto **vale** (diferente do de usuário). Use se um projeto precisar de outro esforço fixo. |

> Ajuste os caminhos de `deny` para os reais do projeto. Dados de produção, dumps e fixtures com dados pessoais não deveriam estar no repositório; se estiverem, bloqueie a leitura (LGPD).

> Para usar uma ferramenta negada (página publicada no claude.ai, `/loop` sem intervalo, mensagem para outra sessão), tire-a do `deny` do `.claude/settings.json` do projeto. Não dá para reativar pelo `settings.local.json`: `deny` vence em qualquer nível.

### Por linguagem

| Linguagem | Modelos | LSP | Formatação (hook) | Bloqueios de leitura | Observações |
|---|---|---|---|---|---|
| Default | [`settings.json`](projeto/default/settings.json) · [`CLAUDE.template.md`](projeto/default/CLAUDE.template.md) | — | — | `.env`, `.env.*`, `secrets/`, `dados/` | Sem Context7. Libera só `git status/diff/add/commit`; nega `git push`, `Artifact`, `ScheduleWakeup` e `ListAgents`. |
| Python | [`settings.json`](projeto/python/settings.json) · [`CLAUDE.template.md`](projeto/python/CLAUDE.template.md) | `pyright-lsp` (binário: `pyright`) | `ruff format` | `.env`, `secrets/`, `dados/` | `pytest -q --tb=short` nos testes da tarefa. |
| Go | [`settings.json`](projeto/go/settings.json) · [`CLAUDE.template.md`](projeto/go/CLAUDE.template.md) | `gopls-lsp` (desligado no global, ligado pelo modelo; binário: `gopls`) | `gofmt -w` | `.env`, `secrets/`, `*.pem`, `*.key` | Troque por `goimports -w` se usar. `go test -race` em código concorrente. |
| Dart/Flutter | [`settings.json`](projeto/dart/settings.json) · [`CLAUDE.template.md`](projeto/dart/CLAUDE.template.md) | **Sem plugin oficial** | `dart format` | `.env`, `key.properties`, `*.jks`, `*.keystore` | Sem LSP, `flutter analyze` faz a verificação. Dá para criar um plugin próprio com `.lsp.json` apontando para `dart language-server`. Confira se seu Flutter aceita `--reporter failures-only`. |
| Swift | [`settings.json`](projeto/swift/settings.json) · [`CLAUDE.template.md`](projeto/swift/CLAUDE.template.md) | `swift-lsp` (`sourcekit-lsp` vem com a toolchain) | `swift format --in-place` | `.env`, `*.p12`, `*.p8`, `*.mobileprovision` | `xcodebuild` sempre com `-quiet`. Em `.xcodeproj`, o `sourcekit-lsp` pode exigir um build server (ex.: `xcode-build-server`). `swift format` só a partir da toolchain Swift 6. |
| TypeScript/JS | [`settings.json`](projeto/typescript/settings.json) · [`CLAUDE.template.md`](projeto/typescript/CLAUDE.template.md) | `typescript-lsp` (binário: `typescript-language-server`) | `prettier --write` | `.env`, `.env.*` | `npx` liberado só para ferramentas específicas: `Bash(npx *)` permitiria baixar e executar qualquer pacote. `npm publish` bloqueado. |

Sem modelo próprio, mas com plugin oficial: Java (`jdtls-lsp`, binário `jdtls`) e C/C++ (`clangd-lsp`, binário `clangd`, que vem com o Xcode Command Line Tools). Úteis ao navegar em repositórios grandes nessas linguagens; ligue com `enabledPlugins` no `.claude/settings.local.json` do repositório.

O `settings.json` do modelo só **liga** o plugin de LSP. Sem instalá-lo, o Claude Code avisa que o plugin "is on in project settings but isn't installed here". O `novo-projeto.sh` mostra os comandos da linguagem no fim; em Python, na pasta do projeto:

```bash
uv tool install 'pyright[nodejs]'   # binário com Node próprio, uma vez por máquina
claude plugin install pyright-lsp@claude-plugins-official --scope project
```

`--scope project` evita ligar o plugin nos outros projetos. Reinicie o Claude Code depois de instalar.

Para conferir se o servidor subiu: peça uma edição com erro de tipo; deve aparecer `Found N new diagnostic issues`. Se não aparecer, veja a aba **Errors** em `/plugin`.

---

## 6. Settings local

Arquivo: [`local/settings.local.json.example`](local/settings.local.json.example)

Ajustes pessoais num projeto, fora do git: permissões para um banco local, diretórios extras, experimentos. Copie para `.claude/settings.local.json` no projeto e confira que ele está no `.gitignore` (o `novo-projeto.sh` já faz isso).

---

## 7. MCP por projeto

O global desliga os conectores do claude.ai. Para usar num projeto específico:

1. **Religar conectores do claude.ai só ali:** `"disableClaudeAiConnectors": false` no `.claude/settings.json` do projeto; depois `/mcp` para desativar os que não interessam (a escolha fica salva por projeto).
2. **MCP exclusivo do projeto** (ex.: banco de dados): declare em `.mcp.json` na raiz e aprove só o necessário com `"enabledMcpjsonServers": ["nome-do-servidor"]`. Para rejeitar servidores de um `.mcp.json` de terceiros: `"disabledMcpjsonServers": [...]`.

Um projeto **não consegue** ligar o Claude in Chrome pelo `settings.json` (proteção contra repositórios que tentem acessar seu navegador). Use `claude --chrome`.

### Context7 (por projeto)

Ligado só nos projetos de código: o `novo-projeto.sh` copia [`projeto/comum/.mcp.json`](projeto/comum/.mcp.json) para a raiz e [`context7.md`](projeto/comum/rules/context7.md) para `.claude/rules/`, e os modelos de `settings.json` já aprovam o servidor (`"enabledMcpjsonServers": ["context7"]`). Fora deles, nem o servidor nem a regra entram no contexto. A regra traz só o que o servidor não envia: quando usar e como escolher a biblioteca já vêm nas instruções dele.

A chave vem da variável `CONTEXT7_API_KEY` e **não** vai para o git. Exporte-a no `~/.zshrc` (zsh) ou `~/.bashrc` (bash):

```bash
export CONTEXT7_API_KEY="<sua-chave>"
```

Num projeto criado antes disso, copie os dois arquivos à mão ou rode o script de novo (ele não sobrescreve o que já existe, mas acrescenta o modelo ao `CLAUDE.md` outra vez).

### MCPs avaliados (dez/2026)

Regra: se existe uma ferramenta de linha de comando boa (`gh`, `sqlite3`, `curl`), ela custa menos que um MCP.

| MCP | Veredito | Motivo |
|---|---|---|
| context7 | Usar | Evita API desatualizada. |
| playwright-mcp | Não | Claude in Chrome cobre o uso interativo. Para testes sem janela, o próprio projeto recomenda `playwright-cli` + skills, que gastam menos tokens. |
| fetch (modelcontextprotocol) | Não | O `web-fetch` roda em Haiku e devolve só a resposta. O fetch MCP põe markdown bruto (5000 caracteres por chamada) no contexto principal. |
| Serena | Não, por ora | Os plugins de LSP (seção 5) cobrem navegação e diagnóstico. O Serena acrescenta edição por símbolo e Dart, mas custa ~29 ferramentas, uma pasta `.serena/` por projeto e licença GPL. Reavaliar se faltar edição por símbolo. |
| GitHub, SQLite, Filesystem, Git, Memory | Não | `gh`, `sqlite3`, ferramentas nativas e memória em arquivo já fazem isso. |

---

## 8. Manutenção do CLAUDE.md

Para cada linha, global ou de projeto, pergunte: **"se eu remover esta linha, o Claude vai errar?"** Se a resposta for não, corte.

| Mantém | Corta |
|---|---|
| Comandos que o Claude não adivinha | O que o modelo já sabe |
| Regras de estilo fora do padrão da linguagem | Convenções padrão da linguagem |
| Como rodar os testes | Tutoriais e explicações |
| Decisões de arquitetura do projeto | "Escreva código limpo" e afins |
| Armadilhas não óbvias | Regras repetidas em outro arquivo |

Arquivos longos fazem o modelo ignorar regras enterradas no meio. Fluxos repetidos vão para skills; padrões de código, para a skill `design-patterns`.

---

## 9. Verificação

| Comando | Para quê |
|---|---|
| `jq . <arquivo>.json` | Validar o JSON após editar. |
| `/permissions` | Ver regras em vigor e de qual arquivo vieram. |
| `/hooks` | Confirmar que os hooks foram registrados. |
| `/context` | Ver o que ocupa o contexto (CLAUDE.md, MCP, ferramentas). |
| `/mcp` | Ver e desativar servidores MCP por projeto. |
| `/usage` | Consumo por subagente, skill e MCP; taxa de acerto do cache (`Prompt cache (main)`). Se aparecer `f to fix`, a tecla `f` aplica parte das recomendações. |
| `/tasks` | Ver em qual modelo cada subagente está rodando. |

Rotina sugerida: `/usage` uma vez por semana; remover o que consome mais do que entrega.

---

## 10. Armadilhas conhecidas

- **`effortLevel` no `~/.claude/settings.json` é ignorado** para Opus 5.5 e modelos novos. Use `modelSettings` (usuário) ou `effortLevel` no arquivo do projeto.
- **Trocar modelo no meio da sessão** invalida o cache. `opusplan` faz isso a cada entrada e saída do plan mode; evite.
- **Editar `CLAUDE.md` com a sessão aberta** não tem efeito até `/clear`, `/compact` ou reiniciar.
- **`CLAUDE.md` do projeto e o global são carregados juntos.** Regras duplicadas ou contraditórias geram comportamento imprevisível; cada regra num só lugar.
- **Subagentes têm cache de 5 minutos**, mesmo na assinatura (a sessão principal tem 1 hora).
- **Vírgula faltando** entre blocos do JSON invalida o arquivo inteiro.
- **`.claudeignore` não existe** para o Claude Code; use `Read(...)` em `deny`.
- **Binário do LSP fora do PATH** faz o plugin falhar (`Executable not found in $PATH`, na aba Errors de `/plugin`). Ex.: `gopls` fica em `$(go env GOPATH)/bin` (padrão `~/go/bin`), que o instalador do Go não põe no PATH. Acrescente-o no perfil do shell e reinicie o Claude Code.

---

## Referências

- [Prompt caching](https://code.claude.com/docs/en/prompt-caching.md): o que invalida o cache
- [Subagents](https://code.claude.com/docs/en/sub-agents.md): arquivos, frontmatter, modelo e esforço
- [Manage costs](https://code.claude.com/docs/en/costs.md): `/usage`, hooks de filtragem, redução de tokens
- [Best practices](https://code.claude.com/docs/en/best-practices.md): custo dos subagentes
- [Model configuration](https://code.claude.com/docs/en/model-config.md): `model`, `effortLevel`, variáveis
- [Settings reference](https://code.claude.com/docs/en/settings-reference.md): todas as chaves e escopos
- [Permissions](https://code.claude.com/docs/en/permissions.md): sintaxe das regras
- [MCP](https://code.claude.com/docs/en/mcp.md): conectores do claude.ai e `.mcp.json`
- [Code intelligence plugins](https://code.claude.com/docs/en/plugins/code-intelligence.md): LSP por linguagem
- [Chrome](https://code.claude.com/docs/en/chrome.md): Claude in Chrome
- [Tools reference](https://code.claude.com/docs/en/tools-reference.md): WebFetch e subagente web-fetch

## Créditos

- [Refactoring.Guru: Design Patterns](https://refactoring.guru/design-patterns): base da skill `design-patterns` (catálogo dos padrões e exemplos por linguagem).
- [I spent 6 months tuning Claude Code: here's the exact setup that finally worked](https://medium.com/@bozhidarkamenski/i-spent-6-months-tuning-claude-code-heres-the-exact-setup-that-finally-worked-6a2d143fa213), de Bozhidar Kamenski: ponto de partida da configuração.
- [Claude](https://claude.ai) (Anthropic), via Claude Code: coautor da configuração, das skills e deste guia.
