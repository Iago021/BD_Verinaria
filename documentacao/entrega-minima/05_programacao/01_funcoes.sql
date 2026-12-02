-- Aula 07 | Calcula o total do item com desconto.
USE vetdata_minimo;
SET NAMES utf8mb4;

DELIMITER $$
CREATE FUNCTION fn_item_liquido(p_quantidade INT, p_preco DECIMAL(10,2), p_desconto DECIMAL(5,2))
RETURNS DECIMAL(16,2) DETERMINISTIC NO SQL
BEGIN
  RETURN ROUND(p_quantidade * p_preco * (1 - p_desconto / 100), 2);
END$$
DELIMITER ;
