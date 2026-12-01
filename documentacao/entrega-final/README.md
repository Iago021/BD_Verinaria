# VetData | Entrega final de Banco de Dados II

Banco de dados da clínica veterinária Vida Animal. O pacote acompanha o projeto [Iago021/BD_Verinaria](https://github.com/Iago021/BD_Verinaria).

## Arquivos da entrega

| Arquivo | Conteúdo |
| --- | --- |
| [01_documentacao.pdf](01_documentacao.pdf) | Requisitos, regras, normalização, dicionário de dados e os dois diagramas |
| [02_criacao.sql](02_criacao.sql) | Banco `vetdata`, 27 tabelas, restrições e índices |
| [03_carga.sql](03_carga.sql) | Inserções de 469 registros fictícios, com datas relativas ao dia da carga |
| [04_consultas.sql](04_consultas.sql) | 16 consultas comentadas, de cadastro a conciliação financeira |
| [05_programacao.sql](05_programacao.sql) | Quatro visões, seis procedures, uma função e 35 triggers |
| [06_testes.sql](06_testes.sql) | 20 testes de aceitação, incluindo COMMIT e ROLLBACK |
| [07_permissoes.sql](07_permissoes.sql) | Perfis locais de demonstração para operação e gestão |
| [diagramas](diagramas/) | DER, modelo lógico e arquivo editável com duas abas |
| [RESULTADOS_TESTES.tsv](RESULTADOS_TESTES.tsv) | Saída da validação no MariaDB 11.8.9 |

## Como executar

Use um servidor MariaDB ou MySQL, uma conta com permissão para criar o banco e seus objetos e um ambiente com o esquema `vetdata` vazio. A validação desta entrega foi feita no **MariaDB 11.8.9**. Em bancos usados pela aplicação, faça a demonstração em uma instância separada.

**Ordem de execução:** `02 → 05 → 03 → 04 → 06`. A programação precisa estar instalada antes da carga porque os dados já passam pelos triggers, fazem consultas às visões e executam `sp_cancelar`. No DBeaver ou no Workbench, abra cada arquivo e execute como script completo na mesma conexão. Os arquivos de rotinas usam `DELIMITER $$`.

Também é possível usar o cliente de terminal. Execute os comandos a partir da pasta que contém os arquivos. No Windows, use o Prompt de Comando e troque `mariadb` por `mysql` se esse for o nome do seu cliente.

```sql
-- Abra o cliente com: mariadb -u root -p
SOURCE 02_criacao.sql;
SOURCE 05_programacao.sql;
SOURCE 03_carga.sql;
SOURCE 04_consultas.sql;
SOURCE 06_testes.sql;
```

O resultado final esperado do último arquivo é **20 testes, 20 aprovados e 0 falhas**. Os testes usam os identificadores da carga fictícia e devem ser executados antes de editar os dados. A consulta Q11 deve voltar vazia. Na Q16, as duas colunas devem totalizar **8.186,00** na base original. A consulta de agenda do dia pode voltar vazia, pois parte da agenda de demonstração está em datas anteriores ou futuras.

O `script.sql` na raiz do repositório é uma alternativa que reúne criação, programação, carga, consultas e testes em um arquivo. Escolha um dos dois caminhos em cada instalação. O `07_permissoes.sql` é opcional e requer um administrador. Ele cria os papéis `vet_operacao` e `vet_gestao`. No MariaDB, atribua o papel apropriado a uma conta já cadastrada com `GRANT vet_gestao TO usuario@localhost;` e ative-o na sessão dessa conta com `SET ROLE vet_gestao;`. Substitua o usuário e o papel conforme sua instalação.

## Como abrir, editar e exportar os diagramas

1. Acesse [diagrams.net](https://app.diagrams.net/) e escolha **Dispositivo** para abrir um arquivo local.
2. Abra [VetData.drawio](diagramas/VetData.drawio). Na parte inferior, selecione a aba **DER conceitual** ou **Modelo lógico**. Cada aba organiza o esquema em sete módulos. Cartões tracejados apontam para a tabela ou entidade completa no módulo indicado.
3. No DER, siga as conexões e explique as cardinalidades. Cada animal possui um responsável principal, e um responsável pode ter de zero a vários animais.
4. No modelo lógico, selecione uma tabela para editar seus campos e tipos. `PK` indica chave primária, `FK` indica chave estrangeira, `UK` indica unicidade e `NN` indica campo obrigatório. Por exemplo, `animal.responsavel_id` referencia `responsavel.id`.
5. Para exportar, use **Arquivo → Exportar como → PDF**. Os PDFs [01_der.pdf](diagramas/01_der.pdf) e [02_modelo_logico.pdf](diagramas/02_modelo_logico.pdf) já estão incluídos, com uma página por módulo. No celular, amplie a página que estiver explicando.

## Roteiro de demonstração

Mostre a relação entre responsável, animal, atendimento e cobrança no DER. Execute a Q10 para explicar como uma retificação aparece no histórico e a Q12 para apresentar o ranking mensal. Mostre o resumo da Q16 e um teste de rejeição, como o T02. O documento descreve os limites do projeto, incluindo um único responsável principal por animal.
