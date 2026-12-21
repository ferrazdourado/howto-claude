---
name: security-review
description: Revisão de segurança antes de concluir mudanças em autenticação, autorização, sessões, dados pessoais (LGPD), dinheiro ou pagamentos, criptografia, certificados, uploads ou consultas a banco montadas com entrada do usuário.
---
Aplique este checklist ao diff da tarefa antes de reportar como concluída. Reporte só os itens com problema, com arquivo e linha; se nada falhar, diga "security-review: sem achados".

## Diff
- Toda linha alterada tem motivo claro; nada fora do escopo pedido.
- Nenhuma dependência nova sem pedido explícito; se houver, nome, versão e motivo.
- Os testes da área foram de fato executados (cite o comando e o resultado), não apenas escritos.

## Entrada e saída
- Toda entrada externa é validada no ponto de entrada (tipo, tamanho, formato).
- Consultas a banco parametrizadas; nada de SQL, comando de shell ou caminho de arquivo montado com string do usuário.
- Saída para HTML/UI escapada; mensagens de erro não expõem stack trace, SQL ou dados internos.

## Autenticação e autorização
- Toda rota ou ação nova verifica autorização no servidor, não só na interface.
- Tokens e sessões: expiração, revogação e validação de assinatura/emissor/audiência (OIDC/Keycloak).
- Nenhuma credencial, chave ou token no código, em logs ou em mensagens de commit.

## Dados pessoais (LGPD)
- Só os campos necessários são coletados, retornados e registrados em log.
- CPF, nomes de partes, endereços e dados de processos não aparecem em logs, fixtures ou mensagens de erro.

## Dinheiro e valores
- Valores monetários em tipo decimal/inteiro de centavos, nunca ponto flutuante.
- Operações que movimentam valores são idempotentes e registradas.

## Criptografia e transporte
- Algoritmos e bibliotecas padrão; nada de criptografia própria.
- Verificação de certificado TLS nunca desativada fora de teste.
- Chaves e certificados lidos de local seguro, não versionados.

## Casos de borda e falhas
- Erros tratados explicitamente; nenhum `catch`/`except` que engula a falha em silêncio.
- Comportamento definido para entrada vazia, nula, duplicada, muito grande e concorrente.

Itens de segurança, dinheiro e autenticação exigem conferência manual do usuário: liste-os em "Decisões para vetar" no relatório.
