-- Consulta e confere os dados do VetData.

USE vetdata_minimo;
SET NAMES utf8mb4;
SET @inicio = DATE_SUB(CURRENT_DATE, INTERVAL 90 DAY);
SET @fim = DATE_ADD(CURRENT_DATE, INTERVAL 1 DAY);
SET @animal = 1;

-- Q01. Lista animais com os responsáveis e as raças.
SELECT n.nome AS animal, r.especie, r.nome AS raca, t.nome AS responsavel
FROM animal n JOIN raca r ON r.id = n.raca_id
JOIN responsavel t ON t.id = n.responsavel_id ORDER BY n.nome;

-- Q02. Mostra a agenda do mês.
SELECT a.inicio, a.fim, v.nome AS veterinario, n.nome AS animal, a.situacao
FROM atendimento a JOIN veterinario v ON v.id = a.veterinario_id
JOIN animal n ON n.id = a.animal_id
WHERE a.inicio >= CURRENT_DATE AND a.inicio < DATE_ADD(CURRENT_DATE, INTERVAL 30 DAY)
ORDER BY a.inicio;

-- Q03. Lista responsáveis com dois ou mais animais.
SELECT r.nome, COUNT(*) AS animais
FROM responsavel r JOIN animal n ON n.responsavel_id = r.id
GROUP BY r.id, r.nome HAVING COUNT(*) >= 2;

-- Q04. Encontra animais sem retorno confirmado.
SELECT n.nome FROM animal n WHERE NOT EXISTS (
  SELECT 1 FROM atendimento a WHERE a.animal_id = n.id
  AND a.inicio >= CURRENT_TIMESTAMP AND a.situacao = 'CONFIRMADO'
) ORDER BY n.nome;

-- Q05. Mostra a data de nascimento e calcula a idade.
SELECT UPPER(nome) AS animal, DATE_FORMAT(nascimento,'%d/%m/%Y') AS nascimento,
       TIMESTAMPDIFF(MONTH,nascimento,CURRENT_DATE) AS idade_meses
FROM animal ORDER BY nome;

-- Q06. Lista vacinas vencidas e a vencer.
SELECT * FROM vw_vacinas_pendentes ORDER BY proxima_dose, animal;

-- Q07. Soma o faturamento por categoria no período.
SELECT i.categoria, SUM(fn_item_liquido(i.quantidade,i.preco,a.desconto_pct)) AS total
FROM atendimento a JOIN item_servico i ON i.atendimento_id = a.id
WHERE a.emitida_em >= @inicio AND a.emitida_em < @fim AND a.situacao <> 'CANCELADO'
GROUP BY i.categoria ORDER BY total DESC;

-- Q08. Lista exames pendentes.
SELECT e.id, n.nome AS animal, e.tipo,
       IF(e.coletado_em IS NULL,'Aguardando coleta','Aguardando resultado') AS etapa
FROM exame e JOIN atendimento a ON a.id = e.atendimento_id
JOIN animal n ON n.id = a.animal_id WHERE e.resultado IS NULL ORDER BY e.solicitado_em;

-- Q09. Mostra os saldos em aberto.
SELECT * FROM vw_financeiro WHERE saldo > 0 ORDER BY emitida_em, atendimento_id;

-- Q10. Mostra o prontuário em ordem cronológica.
SELECT a.inicio, c.id, c.criado_em, c.diagnostico, c.retifica_id
FROM atendimento a JOIN registro_clinico c ON c.atendimento_id = a.id
WHERE a.animal_id = @animal ORDER BY a.inicio, c.criado_em, c.id;

-- Q11. Verifica sobreposições na agenda.
SELECT a.id AS primeiro, b.id AS segundo
FROM atendimento a JOIN atendimento b ON a.id < b.id AND a.veterinario_id = b.veterinario_id
AND a.inicio < b.fim AND b.inicio < a.fim
WHERE a.situacao <> 'CANCELADO' AND b.situacao <> 'CANCELADO';

-- Q12. Classifica as categorias por faturamento mensal.
SELECT mes, categoria, faturamento,
       DENSE_RANK() OVER (PARTITION BY mes ORDER BY faturamento DESC) AS posicao,
       ROUND(100 * faturamento / NULLIF(SUM(faturamento) OVER (PARTITION BY mes), 0), 2) AS participacao_pct
FROM vw_faturamento ORDER BY mes, posicao, categoria;
