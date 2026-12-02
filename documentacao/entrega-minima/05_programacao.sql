-- VetData | Programação completa. Alternativa aos quatro arquivos da pasta 05_programacao.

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

-- Aula 08 | Agenda e financeiro com parâmetros, validação e transações.
USE vetdata_minimo;
SET NAMES utf8mb4;

DELIMITER $$
-- A linha do veterinário serializa gravações de agenda do mesmo profissional.
CREATE PROCEDURE sp_agenda(
 IN p_acao VARCHAR(12), IN p_id INT, IN p_animal INT, IN p_vet INT,
 IN p_inicio DATETIME, IN p_fim DATETIME, IN p_motivo VARCHAR(160)
)
BEGIN
  DECLARE v_vet INT DEFAULT NULL;
  DECLARE v_ativo TINYINT DEFAULT NULL;
  DECLARE v_situacao VARCHAR(12) DEFAULT NULL;
  DECLARE v_qtd INT DEFAULT 0;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  IF p_acao = 'AGENDAR' THEN
    SET v_vet = p_vet;
  ELSEIF p_acao IN ('REMARCAR','CANCELAR','CONCLUIR') THEN
    SELECT veterinario_id INTO v_vet FROM atendimento WHERE id = p_id;
  ELSE
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ação de agenda inválida';
  END IF;
  SELECT ativo INTO v_ativo FROM veterinario WHERE id = v_vet FOR UPDATE;
  IF v_ativo IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Atendimento ou veterinário inexistente';
  END IF;
  IF p_acao <> 'AGENDAR' THEN
    SELECT situacao INTO v_situacao FROM atendimento WHERE id = p_id FOR UPDATE;
    IF v_situacao IS NULL OR v_situacao <> 'CONFIRMADO' THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Atendimento não está confirmado';
    END IF;
  END IF;
  IF p_acao IN ('AGENDAR','REMARCAR') THEN
    IF v_ativo <> 1 OR p_inicio IS NULL OR p_fim IS NULL OR p_fim <= p_inicio
       OR DATE(p_inicio) <> DATE(p_fim)
       OR NOT EXISTS (
         SELECT 1 FROM disponibilidade WHERE veterinario_id = v_vet
         AND dia_semana = WEEKDAY(p_inicio) AND TIME(p_inicio) >= inicio AND TIME(p_fim) <= fim
       ) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Horário fora da disponibilidade';
    END IF;
    SELECT COUNT(*) INTO v_qtd FROM atendimento
    WHERE veterinario_id = v_vet AND situacao <> 'CANCELADO'
      AND (p_acao = 'AGENDAR' OR id <> p_id)
      AND inicio < p_fim AND fim > p_inicio FOR UPDATE;
    IF v_qtd > 0 THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Conflito de horário';
    END IF;
    IF p_acao = 'AGENDAR' THEN
      INSERT INTO atendimento(animal_id,veterinario_id,inicio,fim,motivo)
      VALUES (p_animal,v_vet,p_inicio,p_fim,p_motivo);
    ELSE
      UPDATE atendimento SET inicio = p_inicio, fim = p_fim WHERE id = p_id;
    END IF;
  ELSEIF p_acao = 'CONCLUIR' THEN
    UPDATE atendimento SET situacao = 'CONCLUIDO' WHERE id = p_id;
  ELSE
    IF p_motivo IS NULL OR TRIM(p_motivo) = '' THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Informe o motivo do cancelamento';
    END IF;
    SELECT COUNT(*) INTO v_qtd FROM registro_clinico WHERE atendimento_id = p_id FOR UPDATE;
    IF v_qtd > 0 THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Atendimento já tem registro clínico';
    END IF;
    UPDATE atendimento SET situacao = 'CANCELADO', motivo_cancelamento = p_motivo WHERE id = p_id;
    UPDATE pagamento SET estornado_em = CURRENT_TIMESTAMP
    WHERE atendimento_id = p_id AND estornado_em IS NULL;
  END IF;
  COMMIT;
END$$

-- Emite uma cobrança por atendimento e permite recebimentos parciais.
-- Incluir o item e calcular sua cobrança são operações separadas e auditáveis.
CREATE PROCEDURE sp_financeiro(
 IN p_acao VARCHAR(12), IN p_atendimento INT, IN p_desconto DECIMAL(5,2),
 IN p_forma VARCHAR(12), IN p_valor DECIMAL(10,2),
 IN p_descricao VARCHAR(100), IN p_categoria VARCHAR(15), IN p_quantidade INT,
 OUT p_novo_saldo DECIMAL(16,2), OUT p_mensagem VARCHAR(200)
)
BEGIN
  DECLARE v_situacao VARCHAR(12) DEFAULT NULL;
  DECLARE v_emissao DATE DEFAULT NULL;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  SET p_novo_saldo = NULL;
  SET p_mensagem = NULL;
  START TRANSACTION;
  SELECT situacao, emitida_em INTO v_situacao, v_emissao
  FROM atendimento WHERE id = p_atendimento FOR UPDATE;
  IF v_situacao IS NULL OR v_situacao = 'CANCELADO' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Atendimento inexistente ou cancelado';
  END IF;
  IF p_acao = 'ITEM' THEN
    IF v_emissao IS NOT NULL THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cobrança já emitida';
    END IF;
    INSERT INTO item_servico(atendimento_id,descricao,categoria,quantidade,preco)
    VALUES (p_atendimento,p_descricao,p_categoria,p_quantidade,p_valor);
    SET p_mensagem = 'Item registrado';
  ELSEIF p_acao = 'EMITIR' THEN
    IF v_emissao IS NOT NULL OR NOT EXISTS (SELECT 1 FROM item_servico WHERE atendimento_id = p_atendimento) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Emissão exige itens e cobrança anterior ausente';
    END IF;
    UPDATE atendimento SET emitida_em = CURRENT_DATE, desconto_pct = p_desconto WHERE id = p_atendimento;
    SELECT saldo INTO p_novo_saldo FROM vw_financeiro WHERE atendimento_id = p_atendimento;
    SET p_mensagem = 'Cobrança emitida';
  ELSEIF p_acao = 'PAGAR' THEN
    IF v_emissao IS NULL OR p_valor IS NULL OR p_valor <= 0 THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Informe cobrança emitida e valor positivo';
    END IF;
    SELECT saldo INTO p_novo_saldo FROM vw_financeiro WHERE atendimento_id = p_atendimento;
    IF p_valor > p_novo_saldo THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pagamento acima do saldo';
    END IF;
    INSERT INTO pagamento(atendimento_id,forma,valor) VALUES (p_atendimento,p_forma,p_valor);
    SET p_novo_saldo = p_novo_saldo - p_valor;
    SET p_mensagem = 'Pagamento registrado com sucesso';
  ELSE
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ação financeira inválida';
  END IF;
  COMMIT;
END$$

DELIMITER ;

-- Aula 05 | Preserva o prontuário e valida a referência da retificação.
USE vetdata_minimo;
SET NAMES utf8mb4;

DELIMITER $$
CREATE TRIGGER tr_prontuario_preserva_update BEFORE UPDATE ON registro_clinico
FOR EACH ROW
BEGIN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Preserve o original e insira uma retificação';
END$$

CREATE TRIGGER tr_prontuario_preserva_delete BEFORE DELETE ON registro_clinico
FOR EACH ROW
BEGIN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Não apague o prontuário';
END$$

CREATE TRIGGER tr_prontuario_valida_retificacao BEFORE INSERT ON registro_clinico
FOR EACH ROW
BEGIN
  DECLARE v_situacao VARCHAR(12) DEFAULT NULL;
  SELECT situacao INTO v_situacao FROM atendimento WHERE id = NEW.atendimento_id FOR UPDATE;
  IF v_situacao = 'CANCELADO' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Atendimento cancelado não recebe evolução';
  END IF;
  IF NEW.retifica_id IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM registro_clinico WHERE id = NEW.retifica_id
      AND atendimento_id = NEW.atendimento_id
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Retificação exige um registro original do atendimento';
  END IF;
END$$
DELIMITER ;
