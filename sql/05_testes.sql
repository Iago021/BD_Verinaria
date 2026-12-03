-- VetData | Testes de aceitação. Execute sobre a carga original.

-- Execute sobre a carga de demonstração do MariaDB 11.8.
USE vetdata_minimo;
SET NAMES utf8mb4;
DROP TEMPORARY TABLE IF EXISTS resultado_teste;
CREATE TEMPORARY TABLE resultado_teste (
  teste VARCHAR(110) PRIMARY KEY,
  passou TINYINT NOT NULL
);

DELIMITER $$
BEGIN NOT ATOMIC
  DECLARE v_estado CHAR(5) DEFAULT '00000';
  DECLARE v_antes INT;
  DECLARE v_linhas INT;
  DECLARE v_inicio DATETIME;
  DECLARE v_fim DATETIME;
  DECLARE v_vet INT;
  DECLARE v_novo_saldo DECIMAL(16,2);
  DECLARE v_mensagem VARCHAR(200);

  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLSTATE '23000' SET v_estado = '23000';
    INSERT INTO animal(nome,responsavel_id,raca_id) VALUES ('Teste',999999,1);
  END;
  INSERT INTO resultado_teste VALUES ('01 Animal sem responsável é rejeitado',v_estado = '23000');

  SET v_estado = '00000';
  SELECT inicio,fim,veterinario_id INTO v_inicio,v_fim,v_vet FROM atendimento WHERE id = 16;
  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLSTATE '45000'
    BEGIN
      DECLARE v_msg VARCHAR(160);
      GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
      IF v_msg = 'Conflito de horário' THEN SET v_estado = '45000'; ELSE RESIGNAL; END IF;
    END;
    CALL sp_agenda('AGENDAR',NULL,20,v_vet,v_inicio,v_fim,'Teste de sobreposição');
  END;
  INSERT INTO resultado_teste VALUES ('02 Veterinário não recebe horários sobrepostos',v_estado = '45000');

  UPDATE exame SET coletado_em = NOW(), resultado = 'Teste', registrado_em = NOW() WHERE id = 999999;
  SET v_linhas = ROW_COUNT();
  INSERT INTO resultado_teste VALUES ('03 Exame inexistente não recebe resultado',v_linhas = 0);

  SET v_estado = '00000';
  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLSTATE '23000' SET v_estado = '23000';
    INSERT INTO vacinacao(atendimento_id,profissional_id,produto,lote,aplicada_em)
    VALUES (1,1,'Teste','',CURRENT_DATE);
  END;
  INSERT INTO resultado_teste VALUES ('04 Lote vazio é rejeitado',v_estado = '23000');

  SET v_estado = '00000';
  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLSTATE '23000' SET v_estado = '23000';
    CALL sp_financeiro('ITEM',22,NULL,NULL,-1,'Teste','CONSULTA',1,v_novo_saldo,v_mensagem);
  END;
  INSERT INTO resultado_teste VALUES ('05 Preço negativo é rejeitado',v_estado = '23000');

  CALL sp_financeiro('ITEM',22,NULL,NULL,100,'Cobrança de teste','CONSULTA',1,v_novo_saldo,v_mensagem);
  CALL sp_financeiro('EMITIR',22,10,NULL,NULL,NULL,NULL,NULL,v_novo_saldo,v_mensagem);
  CALL sp_financeiro('PAGAR',22,NULL,'PIX',45,NULL,NULL,NULL,v_novo_saldo,v_mensagem);
  SET v_linhas = v_novo_saldo = 45 AND v_mensagem = 'Pagamento registrado com sucesso';
  SET v_estado = '00000';
  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLSTATE '45000'
    BEGIN
      DECLARE v_msg VARCHAR(160);
      GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
      IF v_msg = 'Pagamento acima do saldo' THEN SET v_estado = '45000'; ELSE RESIGNAL; END IF;
    END;
    CALL sp_financeiro('PAGAR',22,NULL,'PIX',46,NULL,NULL,NULL,v_novo_saldo,v_mensagem);
  END;
  INSERT INTO resultado_teste
  SELECT '06 Pagamento parcial retorna saldo e recusa excesso',
         v_linhas = 1 AND v_estado = '45000'
         AND (SELECT COUNT(*) FROM pagamento WHERE atendimento_id = 22) = 1
         AND IFNULL((SELECT total_original = 90 AND recebido = 45 AND saldo = 45 AND situacao = 'PARCIAL'
                     FROM vw_financeiro WHERE atendimento_id = 22),0);

  CALL sp_agenda('CANCELAR',22,NULL,NULL,NULL,NULL,'Teste de cancelamento');
  INSERT INTO resultado_teste
  SELECT '07 Cancelamento mantém cobrança e estorna pagamento',
         IFNULL((SELECT situacao = 'CANCELADA' AND saldo = 0 AND recebido = 0 AND total_original = 90
                 FROM vw_financeiro WHERE atendimento_id = 22),0)
         AND EXISTS (SELECT 1 FROM pagamento WHERE atendimento_id = 22 AND estornado_em IS NOT NULL);

  -- O administrador restaura a linha de demonstração depois da verificação.
  START TRANSACTION;
  DELETE FROM pagamento WHERE atendimento_id = 22;
  DELETE FROM item_servico WHERE atendimento_id = 22;
  UPDATE atendimento SET situacao = 'CONFIRMADO', motivo_cancelamento = NULL, emitida_em = NULL, desconto_pct = 0 WHERE id = 22;
  COMMIT;

  SELECT COUNT(*) INTO v_antes FROM responsavel;
  SET v_estado = '00000';
  START TRANSACTION;
  BEGIN
    DECLARE EXIT HANDLER FOR SQLSTATE '23000'
    BEGIN
      ROLLBACK;
      SET v_estado = '23000';
    END;
    INSERT INTO responsavel(nome,email) VALUES ('Responsável de teste','rollback@example.invalid');
    INSERT INTO animal(nome,responsavel_id,raca_id) VALUES ('Teste composto',LAST_INSERT_ID(),999999);
  END;
  INSERT INTO resultado_teste
  SELECT '08 ROLLBACK desfaz o cadastro parcial',v_estado = '23000' AND COUNT(*) = v_antes
  FROM responsavel;

  INSERT INTO resultado_teste
  SELECT '09 Histórico cronológico preserva original e retificação',
         EXISTS (SELECT 1 FROM registro_clinico r JOIN registro_clinico o ON o.id = r.retifica_id
                 WHERE r.atendimento_id = 1 AND r.criado_em > o.criado_em);

  INSERT INTO resultado_teste
  SELECT '10 Indicadores conciliam com as cobranças em cada mês',
         COUNT(*) > 0 AND SUM(por_categoria <> por_cobranca) = 0
  FROM (
    SELECT mes,SUM(gerencial) AS por_categoria,SUM(cobranca) AS por_cobranca
    FROM (
      SELECT mes,SUM(faturamento) AS gerencial,0 AS cobranca FROM vw_faturamento GROUP BY mes
      UNION ALL
      SELECT DATE_FORMAT(emitida_em,'%Y-%m'),0,SUM(total_original)
      FROM vw_financeiro WHERE situacao <> 'CANCELADA' GROUP BY DATE_FORMAT(emitida_em,'%Y-%m')
    ) apuracao GROUP BY mes
  ) meses;

  SET v_estado = '00000';
  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLSTATE '45000' SET v_estado = '45000';
    DELETE FROM registro_clinico WHERE id = 1;
  END;
  INSERT INTO resultado_teste VALUES ('11 O prontuário original não pode ser excluído',v_estado = '45000');

  INSERT INTO resultado_teste
  SELECT '12 Carga contém exatamente 150 registros',
    (SELECT COUNT(*) FROM responsavel)+(SELECT COUNT(*) FROM raca)+(SELECT COUNT(*) FROM animal)
    +(SELECT COUNT(*) FROM veterinario)+(SELECT COUNT(*) FROM disponibilidade)+(SELECT COUNT(*) FROM atendimento)
    +(SELECT COUNT(*) FROM registro_clinico)+(SELECT COUNT(*) FROM exame)+(SELECT COUNT(*) FROM vacinacao)
    +(SELECT COUNT(*) FROM prescricao)+(SELECT COUNT(*) FROM item_servico)+(SELECT COUNT(*) FROM pagamento) = 150;
END$$
DELIMITER ;

SELECT teste,IF(passou=1,'PASSOU','FALHOU') AS resultado FROM resultado_teste ORDER BY teste;
SELECT COUNT(*) AS total, SUM(passou) AS passaram, SUM(passou = 0) AS falharam FROM resultado_teste;
