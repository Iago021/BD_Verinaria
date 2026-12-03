# VetData

Banco de dados para uma clínica veterinária, com 12 tabelas e 150 registros fictícios.

| Pasta | Conteúdo |
| --- | --- |
| [sql/](sql/) | Scripts de instalação, consultas, testes e dois exemplos separados. |
| [diagramas/](diagramas/) | DER e modelo lógico em PDF, com os modelos editáveis do brModeloWeb. |
| [documentacao/](documentacao/) | [Documentação técnica](documentacao/documentacao_tecnica.pdf) em preto e branco. |
| [site/](site/) | Site de consulta ao banco. |

## Executar o banco

Use MariaDB 11.8. Execute os arquivos inteiros abaixo, na ordem, sobre um banco novo. A criação prepara o esquema `vetdata_minimo`.

| Ordem | Arquivo | Conteúdo |
| --- | --- | --- |
| 1 | [01_criacao.sql](sql/01_criacao.sql) | Banco, tabelas, chaves, restrições e índices. |
| 2 | [02_populacao.sql](sql/02_populacao.sql) | INSERTs dos dados fictícios. |
| 3 | [03_programacao.sql](sql/03_programacao.sql) | Triggers, procedures, função e visões. |
| 4 | [04_consultas.sql](sql/04_consultas.sql) | 12 consultas de conferência. |
| 5 | [05_testes.sql](sql/05_testes.sql) | 12 testes de aceitação. Resultado esperado: 12 aprovados e zero falhas. |

Os exemplos de [pagamento](sql/exemplos/registrar_pagamento.sql) e [cursor](sql/exemplos/cursor_lembretes_vacinacao.sql) ficam em `sql/exemplos/`. Execute-os depois dos testes. O exemplo de pagamento insere um registro. O de cursor instala a rotina `sp_gerar_lembretes_vacinacao`.

## Abrir o site

Com o MariaDB rodando, execute `01_criacao.sql` e `02_populacao.sql` para preparar os dados do site. O site consulta diretamente as tabelas do esquema `vetdata_minimo`. No menu, selecione uma seção e a tabela que deseja consultar. Cada página mostra até seis registros.

Na raiz do projeto, com PHP 8.0 ou superior e a extensão `pdo_mysql`, execute:

```sh
php -S 127.0.0.1:8000 -t site
```

Abra <http://127.0.0.1:8000>. A conexão usa `127.0.0.1:3306` e o usuário local `root` sem senha por padrão. Se sua configuração for diferente, defina `VETDATA_HOST`, `VETDATA_PORT`, `VETDATA_USER` e `VETDATA_PASSWORD` no ambiente que inicia o PHP. Uma conta com acesso de leitura ao esquema é suficiente.

O repositório no GitHub guarda os arquivos do projeto. O site conectado precisa de PHP e MariaDB em execução.
