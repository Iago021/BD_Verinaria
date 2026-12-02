# VetData | Entrega mínima

Banco de dados da clínica veterinária Vida Animal. A entrega da disciplina é este pacote. O site em PHP é um material extra no [repositório](https://github.com/Iago021/BD_Verinaria) e usa o banco `vetdata` do `script.sql` da raiz. A entrega mínima usa o esquema separado `vetdata_minimo`.

## Executar

Use **MariaDB 11.8**, com uma conta que possa criar tabelas, funções, procedures, triggers e visões, e um esquema vazio. Os scripts foram validados no MariaDB 11.8.9. Execute uma vez nesta ordem. No cliente de terminal, abra `mariadb -u root -p` na pasta do ZIP extraído e use:

```sql
SOURCE 02_criacao.sql;
SOURCE 05_programacao.sql;
SOURCE 03_carga.sql;
SOURCE 04_consultas.sql;
SOURCE 06_testes.sql;
```

O arquivo `05_programacao.sql` instala três views, duas procedures, três triggers e uma função para calcular o valor do item com desconto. Para estudar por assunto, use os quatro arquivos da pasta `05_programacao/` no lugar dele. O relatório do último script deve mostrar **12 testes, 12 aprovados e zero falhas**. Rode os testes na base de demonstração antes de alterar os dados. O teste usa o atendimento fictício de ID 22 para emitir, pagar, cancelar e estornar uma cobrança. Ele também confere o saldo devolvido pela procedure e a rejeição de pagamento acima do saldo. Depois, restaura o atendimento.

## Conteúdo

| Arquivo | Conteúdo |
| --- | --- |
| `01_documentacao.pdf` | Requisitos, regras, normalização, dicionário e diagramas |
| `02_criacao.sql` | 12 tabelas, suas chaves, restrições e 3 índices adicionais |
| `03_carga.sql` | 150 registros fictícios |
| `04_consultas.sql` | 12 consultas comentadas |
| `05_programacao.sql` | Script único com função, views, procedures e triggers |
| `05_programacao/` | Os mesmos objetos separados por assunto, para estudar e apresentar |
| `06_testes.sql` | Casos válidos e inválidos, COMMIT e ROLLBACK |
| `07_permissoes.sql` | Dois papéis opcionais para operação e gestão |
| `diagramas/` | DER e modelo lógico em PDF e arquivo editável do draw.io |
| `extras/08_cursor_lembretes.sql` | Extensão opcional baseada na aula de cursores |

Em [diagrams.net](https://app.diagrams.net/), abra `diagramas/VetData_Minimo.drawio` em **Arquivo → Abrir de → Dispositivo**. O DER e o modelo lógico estão em duas abas.

## Perfis e apresentação

Um administrador pode executar `07_permissoes.sql` e atribuir um papel a uma conta existente, por exemplo `GRANT vet_min_gestao TO usuario@localhost;`. Na sessão dessa conta, use `SET ROLE vet_min_gestao;`. O papel de operação grava agenda e financeiro pelas procedures e registra laudos por atualização de pedidos existentes. O de gestão só consulta as três visões.

Na apresentação, mostre a Q01 (cadastro), a Q12 (ranking mensal) e o teste 02 (conflito de agenda). Para demonstrar transações, mostre os testes 06 e 08.


## Ordem dos scripts separados

Na ordem geral acima, substitua apenas `SOURCE 05_programacao.sql;` por estas linhas:

```sql
SOURCE 05_programacao/01_funcoes.sql;
SOURCE 05_programacao/02_views.sql;
SOURCE 05_programacao/03_procedures.sql;
SOURCE 05_programacao/04_triggers.sql;
```

| Material da aula | Aplicação no projeto |
| --- | --- |
| Aula 05 · Triggers | Os três triggers protegem o prontuário. O de inserção usa `NEW` para validar a retificação, e os outros preservam o original. |
| Aula 06 · Views | As visões usam `JOIN`, filtros e agrupamento. A de faturamento resume valores por mês e categoria. |
| Aula 07 · Funções | A função `fn_item_liquido` recebe quantidade, preço e desconto e devolve o valor arredondado. |
| Aula 08 · Procedures | `sp_financeiro` segue o fluxo de `ProcedureRegistrarPagamento.sql`, com validações, bloqueio do atendimento, transação e retorno de saldo e mensagem por parâmetros `OUT`. No esquema mínimo, o atendimento identifica a cobrança, e a visão calcula a situação. |
| Aula 09 · Cursores | O script opcional adapta `ProcedureComCursor.sql` para gravar lembretes de próximas doses no esquema do projeto. |

Os exemplos das aulas mostram objetos específicos. A estrutura das 12 tabelas, os 150 registros, a lista completa de consultas, os diagramas e os perfis seguem a proposta do projeto. Nos exemplos de pagamento e cursor, os nomes de tabelas e campos foram adaptados ao esquema `vetdata_minimo`. O cálculo de acréscimos do exemplo de pagamento ficou de fora porque o esquema mínimo só prevê desconto.

## Cursor opcional

Depois de executar os testes da entrega mínima, instale e execute o exemplo abaixo. Ele acrescenta uma tabela e uma procedure ao banco e registra lembretes pendentes. O envio de mensagens fica fora dessa rotina.

```sql
SOURCE extras/08_cursor_lembretes.sql;
SET @limite = DATE_ADD(CURRENT_DATE, INTERVAL 30 DAY);
CALL sp_gerar_lembretes_vacinacao(@limite, @total);
SELECT @total AS lembretes_criados;
SELECT mensagem, situacao FROM lembrete_vacinacao ORDER BY id;
```

Com a carga original, a primeira chamada gera cinco lembretes, e a segunda chamada com o mesmo limite gera zero. O papel de operação da entrega mínima mantém as permissões originais. Para demonstrar o cursor, use a conta que instalou a extensão.
