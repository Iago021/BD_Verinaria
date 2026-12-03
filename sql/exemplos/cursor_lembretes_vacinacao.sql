-- Aula 09 | Extensão opcional. Execute depois de instalar e testar a entrega mínima.
USE vetdata_minimo;
SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS lembrete_vacinacao (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  vacinacao_id INT UNSIGNED NOT NULL,
  responsavel_id INT UNSIGNED NOT NULL,
  mensagem VARCHAR(500) NOT NULL,
  gerado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  situacao ENUM('PENDENTE','ENVIADO','CANCELADO') NOT NULL DEFAULT 'PENDENTE',
  UNIQUE (vacinacao_id, responsavel_id),
  FOREIGN KEY (vacinacao_id) REFERENCES vacinacao(id),
  FOREIGN KEY (responsavel_id) REFERENCES responsavel(id)
) ENGINE=InnoDB;

DELIMITER $$
CREATE OR REPLACE PROCEDURE sp_gerar_lembretes_vacinacao(
  IN p_data_limite DATE,
  OUT p_total_gerado INT
)
BEGIN
  DECLARE v_fim BOOLEAN DEFAULT FALSE;
  DECLARE v_vacinacao INT UNSIGNED;
  DECLARE v_responsavel INT UNSIGNED;
  DECLARE v_nome_animal VARCHAR(70);
  DECLARE v_nome_responsavel VARCHAR(100);
  DECLARE v_produto VARCHAR(90);
  DECLARE v_proxima_dose DATE;
  DECLARE v_inseriu BOOLEAN;

  DECLARE cur_vacinacoes CURSOR FOR
    SELECT v.id, r.id, n.nome, r.nome, v.produto, v.proxima_dose
    FROM vacinacao v
    INNER JOIN atendimento a ON a.id = v.atendimento_id
    INNER JOIN animal n ON n.id = a.animal_id
    INNER JOIN responsavel r ON r.id = n.responsavel_id
    WHERE r.ativo = 1
      AND v.proxima_dose BETWEEN CURRENT_DATE AND p_data_limite
      AND NOT EXISTS (
        SELECT 1 FROM vacinacao nova
        INNER JOIN atendimento t ON t.id = nova.atendimento_id
        WHERE t.animal_id = n.id AND nova.produto = v.produto
          AND (nova.aplicada_em > v.aplicada_em OR (nova.aplicada_em = v.aplicada_em AND nova.id > v.id))
      )
      AND NOT EXISTS (
        SELECT 1 FROM lembrete_vacinacao l
        WHERE l.vacinacao_id = v.id AND l.responsavel_id = r.id
      )
    ORDER BY v.proxima_dose, v.id;

  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fim = TRUE;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  SET p_total_gerado = 0;
  IF p_data_limite IS NULL OR p_data_limite < CURRENT_DATE THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Informe uma data limite válida';
  END IF;

  START TRANSACTION;
  OPEN cur_vacinacoes;

  leitura: LOOP
    FETCH cur_vacinacoes INTO v_vacinacao, v_responsavel, v_nome_animal,
      v_nome_responsavel, v_produto, v_proxima_dose;
    IF v_fim THEN
      LEAVE leitura;
    END IF;

    SET v_inseriu = TRUE;
    BEGIN
      -- Se outra sessão já gerou o mesmo lembrete, a restrição evita duplicidade.
      DECLARE CONTINUE HANDLER FOR 1062 SET v_inseriu = FALSE;
      INSERT INTO lembrete_vacinacao(vacinacao_id,responsavel_id,mensagem)
      VALUES (v_vacinacao, v_responsavel,
        CONCAT('Olá, ',v_nome_responsavel,'. A próxima dose de ',v_produto,' de ',
               v_nome_animal,' está prevista para ',DATE_FORMAT(v_proxima_dose,'%d/%m/%Y'),'.'));
    END;
    IF v_inseriu THEN
      SET p_total_gerado = p_total_gerado + 1;
    END IF;
  END LOOP;

  CLOSE cur_vacinacoes;
  COMMIT;
END$$
DELIMITER ;
