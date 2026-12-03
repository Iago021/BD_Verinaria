# VetData | Entrega mínima

Banco de dados da clínica veterinária Vida Animal. A entrega da disciplina é este pacote. O site em PHP é um material extra no [repositório](https://github.com/Iago021/BD_Verinaria) e usa o banco `vetdata` do `script.sql` da raiz. A entrega mínima usa o esquema separado `vetdata_minimo`.

## Executar

Use **MariaDB 11.8** e uma conta que possa criar os objetos do banco. Execute os três arquivos na ordem abaixo, uma vez, com o esquema vazio. No terminal, abra o cliente `mariadb -u root -p` na pasta do banco e rode:

```sql
SOURCE 02_criacao.sql;
SOURCE 03_carga.sql;
SOURCE script.sql;
```

No HeidiSQL ou outro editor, abra e execute cada arquivo inteiro na mesma ordem. A criação prepara o esquema `vetdata_minimo`. A carga insere os 150 registros fictícios. O último script instala a programação e executa consultas e testes. O relatório deve mostrar **12 aprovados e zero falhas**. O teste de cancelamento usa o atendimento fictício de ID 22 e restaura a linha ao final.

| Arquivo | Conteúdo |
| --- | --- |
| `02_criacao.sql` | Banco, 12 tabelas, chaves, restrições e 3 índices adicionais |
| `03_carga.sql` | INSERTs dos 150 registros fictícios |
| `script.sql` | 12 consultas, função, 3 views, 2 procedures, 3 triggers, testes e permissões opcionais |
| `01_documentacao.pdf` | Requisitos, regras, normalização, dicionário e diagramas |
| `diagramas/` | DER e modelo lógico exportados em PDF, com os modelos editáveis do brModeloWeb |
| `exemplos/` | Demonstrações de pagamento e cursor em dois arquivos SQL separados |

Depois de extrair o ZIP, abra `diagramas/brmodelo/Abrir_no_brModelo.html` no Chrome, Chromium ou Edge. Selecione **VetData — DER conceitual** ou **VetData — Modelo lógico**. O editor incluído roda localmente no navegador sem conta. Para manter as edições, salve no editor e volte a abrir o HTML na mesma pasta e no mesmo navegador.

Os arquivos `01_der_brmodelo.json` e `02_logico_brmodelo.json` guardam os modelos no formato do editor web. Os PDFs vieram dos mesmos desenhos abertos no brModeloWeb. As chaves compostas e as restrições estão em `02_criacao.sql`. A programação e os testes estão em `script.sql`.

## Perfis e apresentação

Para instalar os perfis, execute `SET @vetdata_instalar_perfis = 1;` antes de rodar `script.sql`, na mesma conexão e com uma conta administrativa. O administrador pode então atribuir um papel a um usuário existente, por exemplo `GRANT vet_min_gestao TO usuario@localhost;`. Na sessão desse usuário, use `SET ROLE vet_min_gestao;`. O papel de operação grava agenda e financeiro pelas procedures e registra laudos por atualização de pedidos existentes. O de gestão só consulta as três visões.

Na apresentação, mostre a Q01 (cadastro), a Q12 (ranking mensal) e o teste 02 (conflito de agenda). Para demonstrar transações, mostre os testes 06 e 08.


## Material das aulas

| Material da aula | Aplicação no projeto |
| --- | --- |
| Aula 05 · Triggers | Os três triggers protegem o prontuário. O de inserção usa `NEW` para validar a retificação, e os outros preservam o original. |
| Aula 06 · Views | As visões usam `JOIN`, filtros e agrupamento. A de faturamento resume valores por mês e categoria. |
| Aula 07 · Funções | A função `fn_item_liquido` recebe quantidade, preço e desconto e devolve o valor arredondado. |
| Aula 08 · Procedures | `sp_financeiro` segue o fluxo de `ProcedureRegistrarPagamento.sql`, com validações, bloqueio do atendimento, transação e retorno de saldo e mensagem por parâmetros `OUT`. No esquema mínimo, o atendimento identifica a cobrança, e a visão calcula a situação. |
| Aula 09 · Cursores | O script opcional adapta `ProcedureComCursor.sql` para gravar lembretes de próximas doses no esquema do projeto. |

Os exemplos das aulas mostram objetos específicos. A estrutura das 12 tabelas, os 150 registros, a lista completa de consultas, os diagramas e os perfis seguem a proposta do projeto. Nos exemplos de pagamento e cursor, os nomes de tabelas e campos foram adaptados ao esquema `vetdata_minimo`. O cálculo de acréscimos do exemplo de pagamento ficou de fora porque o esquema mínimo só prevê desconto.

## Exemplos separados

Execute os exemplos depois dos testes, na base de demonstração. Para ver o pagamento parcial, execute `SOURCE exemplos/01_registrar_pagamento.sql;`. Com os dados originais, o saldo do atendimento 1 passa de R$ 44,50 para R$ 24,50. O exemplo registra um pagamento de R$ 20,00.

### Cursor opcional

Depois de executar os testes da entrega mínima, instale e execute o exemplo abaixo. Ele acrescenta uma tabela e uma procedure ao banco e registra lembretes pendentes. O envio de mensagens fica fora dessa rotina.

```sql
SOURCE exemplos/02_cursor_lembretes.sql;
SET @limite = DATE_ADD(CURRENT_DATE, INTERVAL 30 DAY);
CALL sp_gerar_lembretes_vacinacao(@limite, @total);
SELECT @total AS lembretes_criados;
SELECT mensagem, situacao FROM lembrete_vacinacao ORDER BY id;
```

Com a carga original, a primeira chamada gera cinco lembretes, e a segunda chamada com o mesmo limite gera zero. O papel de operação da entrega mínima mantém as permissões originais. Para demonstrar o cursor, use a conta que instalou a extensão.
