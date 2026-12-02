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
