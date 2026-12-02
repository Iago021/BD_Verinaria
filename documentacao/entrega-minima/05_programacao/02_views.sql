-- Aula 06 | Financeiro, faturamento mensal e vacinas pendentes.
USE vetdata_minimo;
SET NAMES utf8mb4;

CREATE OR REPLACE VIEW vw_financeiro AS
SELECT a.id AS atendimento_id, a.emitida_em,
       CASE WHEN a.situacao = 'CANCELADO' THEN 'CANCELADA'
            WHEN COALESCE(p.recebido, 0) >= COALESCE(i.total, 0) THEN 'PAGA'
            WHEN COALESCE(p.recebido, 0) > 0 THEN 'PARCIAL' ELSE 'ABERTA' END AS situacao,
       COALESCE(i.total, 0) AS total_original,
       COALESCE(p.recebido, 0) AS recebido,
       IF(a.situacao = 'CANCELADO', 0, COALESCE(i.total, 0) - COALESCE(p.recebido, 0)) AS saldo
FROM atendimento a
LEFT JOIN (
  SELECT s.atendimento_id,
         SUM(fn_item_liquido(s.quantidade, s.preco, t.desconto_pct)) AS total
  FROM item_servico s JOIN atendimento t ON t.id = s.atendimento_id
  GROUP BY s.atendimento_id
) i ON i.atendimento_id = a.id
LEFT JOIN (
  SELECT atendimento_id, SUM(valor) AS recebido FROM pagamento
  WHERE estornado_em IS NULL GROUP BY atendimento_id
) p ON p.atendimento_id = a.id
WHERE a.emitida_em IS NOT NULL;

CREATE OR REPLACE VIEW vw_faturamento AS
SELECT DATE_FORMAT(a.emitida_em, '%Y-%m') AS mes, i.categoria,
       SUM(fn_item_liquido(i.quantidade, i.preco, a.desconto_pct)) AS faturamento
FROM atendimento a JOIN item_servico i ON i.atendimento_id = a.id
WHERE a.emitida_em IS NOT NULL AND a.situacao <> 'CANCELADO'
GROUP BY DATE_FORMAT(a.emitida_em, '%Y-%m'), i.categoria;

CREATE OR REPLACE VIEW vw_vacinas_pendentes AS
SELECT a.animal_id, n.nome AS animal, v.produto, v.proxima_dose,
       CASE WHEN v.proxima_dose < CURRENT_DATE THEN 'VENCIDA' ELSE 'A VENCER' END AS situacao
FROM vacinacao v JOIN atendimento a ON a.id = v.atendimento_id
JOIN animal n ON n.id = a.animal_id
WHERE v.proxima_dose <= DATE_ADD(CURRENT_DATE, INTERVAL 30 DAY)
  AND NOT EXISTS (
    SELECT 1 FROM vacinacao nova JOIN atendimento t ON t.id = nova.atendimento_id
    WHERE t.animal_id = a.animal_id AND nova.produto = v.produto
      AND (nova.aplicada_em > v.aplicada_em OR (nova.aplicada_em = v.aplicada_em AND nova.id > v.id))
  );
