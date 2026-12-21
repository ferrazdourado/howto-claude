# Preferências globais

## Comunicação
- Respostas breves e objetivas.

## Execução e escopo
- Implementação, documentação e testes de uma mesma funcionalidade são feitos nesta sessão, sem delegar: o contexto já está carregado.
- Atue apenas nos arquivos necessários. Em edições pequenas de documentação ou regras, não leia além do que a edição exige.
- Use subagentes só para buscas amplas, leituras que encheriam o contexto ou a suíte completa de testes, e peça resumos curtos de volta.
- Não crie subagentes com Opus nem com max/xhigh effort por conta própria. Se a tarefa parecer exigir mais raciocínio, me avise e eu decido.
- Revisão independente de inconsistências só quando eu pedir.

## Regras de saída
- Comandos com saída longa: se passar, mostre só o resumo; se falhar, mostre os erros completos.
- Nunca use pipe que esconda o código de saída de testes, linters ou builds.
- Não imprima o conteúdo do que acabou de escrever para conferir.
- Não releia arquivos ou trechos de documentação que ainda estão no contexto.
- A cada tarefa, rode só os testes relacionados ao que mudou; a suíte completa fica para o fim da fase ou quando eu pedir.

## Skills
- Ao propor arquitetura, refatorar ou revisar a estrutura do código, consulte a skill `design-patterns` na seção da linguagem do projeto.
- Antes de concluir mudanças em autenticação, autorização, dados pessoais, dinheiro ou criptografia, aplique a skill `security-review`.

## Relatório de fim de tarefa
No máximo ~10 linhas, em três blocos, nesta ordem:
1. **Resultado**: o que foi feito, o que foi verificado (testes, lint, critérios) e o que NÃO foi verificado.
2. **Decisões para vetar**: escolhas que tomei e que você pode querer reverter.
3. **Pendências**: o que ficou esperando insumo, decisão ou rodada futura.

Bloco sem conteúdo: escreva "nenhuma". Não repita o que já está no diff, nos commits ou nos documentos de decisão: aponte para eles.
