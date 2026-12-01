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

O arquivo `05_programacao.sql` instala três views, duas procedures, três triggers e uma função para calcular o valor do item com desconto. O relatório do último script deve mostrar **12 testes, 12 aprovados e zero falhas**. Rode os testes na base de demonstração antes de alterar os dados. O teste usa o atendimento fictício de ID 22 para emitir, pagar, cancelar e estornar uma cobrança. Depois, restaura o atendimento.

## Conteúdo

| Arquivo | Conteúdo |
| --- | --- |
| `01_documentacao.pdf` | Requisitos, regras, normalização, dicionário e diagramas |
| `02_criacao.sql` | 12 tabelas, suas chaves, restrições e 3 índices adicionais |
| `03_carga.sql` | 150 registros fictícios |
| `04_consultas.sql` | 12 consultas comentadas |
| `05_programacao.sql` | Visões, procedures, função e triggers |
| `06_testes.sql` | Casos válidos e inválidos, COMMIT e ROLLBACK |
| `07_permissoes.sql` | Dois papéis opcionais para operação e gestão |
| `diagramas/` | DER e modelo lógico em PDF e arquivo editável do draw.io |

Em [diagrams.net](https://app.diagrams.net/), abra `diagramas/VetData_Minimo.drawio` em **Arquivo → Abrir de → Dispositivo**. O DER e o modelo lógico estão em duas abas.

## Perfis e apresentação

Um administrador pode executar `07_permissoes.sql` e atribuir um papel a uma conta existente, por exemplo `GRANT vet_min_gestao TO usuario@localhost;`. Na sessão dessa conta, use `SET ROLE vet_min_gestao;`. O papel de operação grava agenda e financeiro pelas procedures e registra laudos por atualização de pedidos existentes. O de gestão só consulta as três visões.

Na apresentação, mostre a Q01 (cadastro), a Q12 (ranking mensal) e o teste 02 (conflito de agenda). Para demonstrar transações, mostre os testes 06 e 08.
