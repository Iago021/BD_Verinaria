# VetData

Banco de dados da Clínica Veterinária Vida Animal. O projeto usa MariaDB 11.8 e contém 12 tabelas e 150 registros fictícios.

## Documentação

O arquivo `01_documentacao.pdf` inclui requisitos, regras, dicionário de dados e normalização. O DER e o modelo lógico estão nas páginas 3 e 4.

## Ordem de execução

Abra os scripts no cliente MariaDB ou no HeidiSQL. Execute cada arquivo inteiro, na ordem abaixo, em um banco novo. O primeiro script cria o esquema `vetdata_minimo`.

| Ordem | Arquivo | Conteúdo |
| --- | --- | --- |
| 1 | `02_criacao.sql` | Banco, tabelas, restrições e índices. |
| 2 | `03_carga.sql` | Inserção dos dados fictícios. |
| 3 | `05_programacao.sql` | Visões, procedures, função, triggers. |
| 4 | `04_consultas.sql` | Doze consultas comentadas. A Q11 deve retornar zero conflitos de agenda. |
| 5 | `06_testes.sql` | Doze casos de aceitação, incluindo COMMIT e ROLLBACK. O resumo esperado é 12 aprovados e zero falhas. |

Os números acompanham a estrutura do pacote da disciplina. A programação é executada antes das consultas porque elas usam as visões e a função criadas por esse script.

No cliente de terminal, abra o MariaDB a partir da pasta do projeto e execute:

```sql
SOURCE 02_criacao.sql;
SOURCE 03_carga.sql;
SOURCE 05_programacao.sql;
SOURCE 04_consultas.sql;
SOURCE 06_testes.sql;
```

## Site

O site consulta os dados do MariaDB. Depois de executar a criação e a carga, use PHP 8.0 ou superior com `pdo_mysql`. Na pasta do projeto, execute:

```sh
php -S 127.0.0.1:8000 -t site
```

Abra <http://127.0.0.1:8000>. A conexão padrão é em `127.0.0.1:3306`, com usuário `root` e senha vazia. Para usar outra configuração, defina no ambiente do PHP as variáveis `VETDATA_HOST`, `VETDATA_PORT`, `VETDATA_USER` e `VETDATA_PASSWORD`. Uma conta com acesso de leitura ao esquema atende ao site.
