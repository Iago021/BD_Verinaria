-- VetData | Programação, consultas, testes e permissões | MariaDB 11.8.
-- Execute depois de 02_criacao.sql e 03_carga.sql.
-- Para instalar os perfis, defina @vetdata_instalar_perfis = 1 na mesma
-- conexão antes de executar este arquivo com uma conta administrativa.

-- 1. Função, views, procedures e triggers
-- VetData | Função, views, procedures e triggers.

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

-- 2. Doze consultas de demonstração
USE vetdata_minimo;
SET NAMES utf8mb4;
SET @inicio = DATE_SUB(CURRENT_DATE, INTERVAL 90 DAY);
SET @fim = DATE_ADD(CURRENT_DATE, INTERVAL 1 DAY);
SET @animal = 1;

-- Q01 | Cadastro com JOIN de três tabelas.
SELECT n.nome AS animal, r.especie, r.nome AS raca, t.nome AS responsavel
FROM animal n JOIN raca r ON r.id = n.raca_id
JOIN responsavel t ON t.id = n.responsavel_id ORDER BY n.nome;

-- Q02 | Agenda do mês com profissional e paciente.
SELECT a.inicio, a.fim, v.nome AS veterinario, n.nome AS animal, a.situacao
FROM atendimento a JOIN veterinario v ON v.id = a.veterinario_id
JOIN animal n ON n.id = a.animal_id
WHERE a.inicio >= CURRENT_DATE AND a.inicio < DATE_ADD(CURRENT_DATE, INTERVAL 30 DAY)
ORDER BY a.inicio;

-- Q03 | Responsáveis com dois ou mais animais.
SELECT r.nome, COUNT(*) AS animais
FROM responsavel r JOIN animal n ON n.responsavel_id = r.id
GROUP BY r.id, r.nome HAVING COUNT(*) >= 2;

-- Q04 | Subconsulta correlacionada para localizar pacientes sem retorno confirmado.
SELECT n.nome FROM animal n WHERE NOT EXISTS (
  SELECT 1 FROM atendimento a WHERE a.animal_id = n.id
  AND a.inicio >= CURRENT_TIMESTAMP AND a.situacao = 'CONFIRMADO'
) ORDER BY n.nome;

-- Q05 | Funções de data, texto e cálculo de idade.
SELECT UPPER(nome) AS animal, DATE_FORMAT(nascimento,'%d/%m/%Y') AS nascimento,
       TIMESTAMPDIFF(MONTH,nascimento,CURRENT_DATE) AS idade_meses
FROM animal ORDER BY nome;

-- Q06 | Vacinação vencida ou com previsão nos próximos 30 dias.
SELECT * FROM vw_vacinas_pendentes ORDER BY proxima_dose, animal;

-- Q07 | Faturamento por período e categoria, descontado por item.
SELECT i.categoria, SUM(fn_item_liquido(i.quantidade,i.preco,a.desconto_pct)) AS total
FROM atendimento a JOIN item_servico i ON i.atendimento_id = a.id
WHERE a.emitida_em >= @inicio AND a.emitida_em < @fim AND a.situacao <> 'CANCELADO'
GROUP BY i.categoria ORDER BY total DESC;

-- Q08 | Pendências de exame.
SELECT e.id, n.nome AS animal, e.tipo,
       IF(e.coletado_em IS NULL,'Aguardando coleta','Aguardando resultado') AS etapa
FROM exame e JOIN atendimento a ON a.id = e.atendimento_id
JOIN animal n ON n.id = a.animal_id WHERE e.resultado IS NULL ORDER BY e.solicitado_em;

-- Q09 | Valores em aberto ou parcialmente pagos.
SELECT * FROM vw_financeiro WHERE saldo > 0 ORDER BY emitida_em, atendimento_id;

-- Q10 | Prontuário cronológico, com original e retificação.
SELECT a.inicio, c.id, c.criado_em, c.diagnostico, c.retifica_id
FROM atendimento a JOIN registro_clinico c ON c.atendimento_id = a.id
WHERE a.animal_id = @animal ORDER BY a.inicio, c.criado_em, c.id;

-- Q11 | Auditoria de sobreposições por profissional. Resultado esperado vazio.
SELECT a.id AS primeiro, b.id AS segundo
FROM atendimento a JOIN atendimento b ON a.id < b.id AND a.veterinario_id = b.veterinario_id
AND a.inicio < b.fim AND b.inicio < a.fim
WHERE a.situacao <> 'CANCELADO' AND b.situacao <> 'CANCELADO';

-- Q12 | Análise escolhida: ranking mensal das categorias e participação percentual.
SELECT mes, categoria, faturamento,
       DENSE_RANK() OVER (PARTITION BY mes ORDER BY faturamento DESC) AS posicao,
       ROUND(100 * faturamento / NULLIF(SUM(faturamento) OVER (PARTITION BY mes), 0), 2) AS participacao_pct
FROM vw_faturamento ORDER BY mes, posicao, categoria;

-- 3. Doze testes de aceitação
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

-- 4. Perfis opcionais de operação e gestão
DELIMITER $$
BEGIN NOT ATOMIC
  IF COALESCE(@vetdata_instalar_perfis, 0) = 1 THEN
    CREATE ROLE IF NOT EXISTS vet_min_operacao;
    CREATE ROLE IF NOT EXISTS vet_min_gestao;

    GRANT SELECT ON vetdata_minimo.* TO vet_min_operacao;
    GRANT INSERT, UPDATE ON vetdata_minimo.responsavel TO vet_min_operacao;
    GRANT INSERT, UPDATE ON vetdata_minimo.raca TO vet_min_operacao;
    GRANT INSERT, UPDATE ON vetdata_minimo.animal TO vet_min_operacao;
    GRANT INSERT, UPDATE ON vetdata_minimo.veterinario TO vet_min_operacao;
    GRANT INSERT ON vetdata_minimo.disponibilidade TO vet_min_operacao;
    GRANT INSERT ON vetdata_minimo.registro_clinico TO vet_min_operacao;
    GRANT INSERT (atendimento_id, tipo) ON vetdata_minimo.exame TO vet_min_operacao;
    GRANT UPDATE (coletado_em, resultado, registrado_em) ON vetdata_minimo.exame TO vet_min_operacao;
    GRANT INSERT ON vetdata_minimo.vacinacao TO vet_min_operacao;
    GRANT INSERT ON vetdata_minimo.prescricao TO vet_min_operacao;
    GRANT EXECUTE ON PROCEDURE vetdata_minimo.sp_agenda TO vet_min_operacao;
    GRANT EXECUTE ON PROCEDURE vetdata_minimo.sp_financeiro TO vet_min_operacao;
    GRANT EXECUTE ON FUNCTION vetdata_minimo.fn_item_liquido TO vet_min_operacao;

    GRANT SELECT ON vetdata_minimo.vw_financeiro TO vet_min_gestao;
    GRANT SELECT ON vetdata_minimo.vw_faturamento TO vet_min_gestao;
    GRANT SELECT ON vetdata_minimo.vw_vacinas_pendentes TO vet_min_gestao;
  END IF;
END$$
DELIMITER ;
