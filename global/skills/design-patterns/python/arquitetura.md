# Python: arquitetura

## Princípios
- Tipagem completa em código novo; o projeto deve passar no mypy sem `# type: ignore` novos.
- Regra de negócio em funções e classes puras; I/O nas bordas.

## Padrões preferidos
- **Value objects**: `@dataclass(frozen=True, slots=True)` para dados de domínio; Pydantic só nas bordas (API, configuração, entrada externa).
- **Portas e adaptadores**: defina interfaces com `typing.Protocol` no domínio; implementações concretas (banco, HTTP) na infraestrutura.
- **Repository**: acesso a dados atrás de um repositório por agregado; o domínio não importa ORM.
- **Service layer**: casos de uso como funções ou classes de serviço que recebem as dependências no construtor.
- **Strategy**: para variações simples, um `dict[str, Callable]` costuma bastar; classes só quando há estado.
- **Recursos**: `with` / context managers para arquivos, conexões e transações.
- **Erros**: exceções de domínio próprias (`class ProcessoNaoEncontrado(DomainError)`), nunca `except Exception` silencioso.

## Evitar
- Singletons e variáveis globais mutáveis.
- Herança profunda; prefira composição.
- Argumentos padrão mutáveis (`def f(x=[])`).
- Lógica em `__init__.py`.

## Testes
- pytest com fixtures pequenas; fakes de repositório em vez de mocks profundos.
- `pytest.mark.parametrize` para variações de regra.
