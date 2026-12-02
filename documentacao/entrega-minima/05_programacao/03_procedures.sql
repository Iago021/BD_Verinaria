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
