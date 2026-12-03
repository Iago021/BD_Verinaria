# VetData

Banco de dados para uma clínica veterinária, com 12 tabelas e 150 registros fictícios.

| Pasta | Conteúdo |
| --- | --- |
| [sql/](sql/) | Scripts de instalação, consultas, testes e dois exemplos separados. |
| [diagramas/](diagramas/) | DER e modelo lógico em PDF, com os modelos editáveis do brModeloWeb. |
| [documentacao/](documentacao/) | [Documentação técnica](documentacao/documentacao_tecnica.pdf) em preto e branco. |
| [site/](site/) | Demonstração dos dados fictícios. |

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

Após extrair o projeto, abra `site/index.html` no navegador. O site mostra uma cópia dos dados fictícios da carga SQL e funciona localmente sem servidor.
