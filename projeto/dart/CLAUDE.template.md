## Arquitetura
<!-- Preencha em poucas linhas. É o que mais reduz tokens: o Claude deixa de reexplorar o projeto a cada sessão. -->
- Propósito: <o que o sistema faz, em uma frase>
- Estrutura:
  - `lib/presentation/`: widgets e controllers
  - `lib/domain/`: entidades e casos de uso
  - `lib/data/`: repositórios e fontes de dados
  - `test/`: espelha `lib/`
- Fluxo principal: <ex.: requisição → handler → serviço → repositório → banco>
- Decisões que não devem ser revertidas: <ex.: valores monetários em centavos; sem ORM no domínio>
- Armadilhas: <comportamentos não óbvios, dependências frágeis, arquivos gerados>

## Comandos
- Testes da tarefa: `flutter test <arquivos de teste alterados> --reporter failures-only`; suíte completa: `flutter test --reporter failures-only`
- Análise: `flutter analyze`
- Formatação: `dart format` (aplicada automaticamente por hook)
- Não edite nem leia arquivos gerados (`*.g.dart`, `*.freezed.dart`); para regenerar: `dart run build_runner build --delete-conflicting-outputs`
- Ao terminar cada tarefa: commite.
