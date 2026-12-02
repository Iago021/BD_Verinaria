-- VetData | Script completo da entrega mínima | MariaDB 11.8.
-- Execute uma vez em um esquema vazio. Os exemplos são executados à parte.
-- Para instalar os perfis, defina @vetdata_instalar_perfis = 1 na mesma
-- conexão antes de executar este arquivo com uma conta administrativa.

-- 1. Criação do banco e das tabelas
-- VetData | Esquema da entrega mínima | MariaDB 11.8
CREATE DATABASE IF NOT EXISTS vetdata_minimo CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE vetdata_minimo;
SET NAMES utf8mb4;

CREATE TABLE responsavel (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(100) NOT NULL,
  email VARCHAR(120) UNIQUE,
  telefone VARCHAR(24),
  ativo TINYINT NOT NULL DEFAULT 1,
  UNIQUE (id, ativo),
  CHECK (ativo IN (0, 1)),
  CHECK (email IS NOT NULL OR telefone IS NOT NULL)
) ENGINE=InnoDB;

CREATE TABLE raca (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  especie VARCHAR(45) NOT NULL,
  nome VARCHAR(65) NOT NULL,
  UNIQUE (especie, nome)
) ENGINE=InnoDB;

CREATE TABLE animal (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(70) NOT NULL,
  nascimento DATE,
  responsavel_id INT UNSIGNED NOT NULL,
  responsavel_ativo TINYINT NOT NULL DEFAULT 1,
  raca_id INT UNSIGNED NOT NULL,
  CHECK (responsavel_ativo = 1),
  FOREIGN KEY (responsavel_id, responsavel_ativo) REFERENCES responsavel(id, ativo),
  FOREIGN KEY (raca_id) REFERENCES raca(id)
) ENGINE=InnoDB;

CREATE TABLE veterinario (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(100) NOT NULL,
  crmv VARCHAR(24) NOT NULL UNIQUE,
  especialidade VARCHAR(70) NOT NULL,
  ativo TINYINT NOT NULL DEFAULT 1,
  CHECK (ativo IN (0, 1))
) ENGINE=InnoDB;

CREATE TABLE disponibilidade (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  veterinario_id INT UNSIGNED NOT NULL,
  dia_semana TINYINT UNSIGNED NOT NULL,
  inicio TIME NOT NULL,
  fim TIME NOT NULL,
  UNIQUE (veterinario_id, dia_semana, inicio),
  FOREIGN KEY (veterinario_id) REFERENCES veterinario(id),
  CHECK (dia_semana BETWEEN 0 AND 6 AND fim > inicio)
) ENGINE=InnoDB;

CREATE TABLE atendimento (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  animal_id INT UNSIGNED NOT NULL,
  veterinario_id INT UNSIGNED NOT NULL,
  inicio DATETIME NOT NULL,
  fim DATETIME NOT NULL,
  motivo VARCHAR(160) NOT NULL,
  situacao ENUM('CONFIRMADO','CONCLUIDO','CANCELADO') NOT NULL DEFAULT 'CONFIRMADO',
  motivo_cancelamento VARCHAR(160),
  emitida_em DATE,
  desconto_pct DECIMAL(5,2) NOT NULL DEFAULT 0,
  FOREIGN KEY (animal_id) REFERENCES animal(id),
  FOREIGN KEY (veterinario_id) REFERENCES veterinario(id),
  CHECK (fim > inicio AND DATE(inicio) = DATE(fim)),
  CHECK ((situacao = 'CANCELADO') = (motivo_cancelamento IS NOT NULL)),
  CHECK (desconto_pct BETWEEN 0 AND 30),
  INDEX idx_agenda (veterinario_id, situacao, inicio),
  INDEX idx_historico (animal_id, inicio)
) ENGINE=InnoDB;

CREATE TABLE registro_clinico (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  atendimento_id INT UNSIGNED NOT NULL,
  anamnese TEXT NOT NULL,
  diagnostico TEXT NOT NULL,
  procedimento VARCHAR(160),
  observacoes TEXT,
  criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  retifica_id INT UNSIGNED,
  UNIQUE (id, atendimento_id),
  UNIQUE (retifica_id),
  FOREIGN KEY (atendimento_id) REFERENCES atendimento(id),
  FOREIGN KEY (retifica_id, atendimento_id) REFERENCES registro_clinico(id, atendimento_id)
) ENGINE=InnoDB;

CREATE TABLE exame (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  atendimento_id INT UNSIGNED NOT NULL,
  tipo VARCHAR(90) NOT NULL,
  solicitado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  coletado_em DATETIME,
  resultado TEXT,
  registrado_em DATETIME,
  FOREIGN KEY (atendimento_id) REFERENCES atendimento(id),
  CHECK (coletado_em IS NULL OR coletado_em >= solicitado_em),
  CHECK (
    (resultado IS NULL AND registrado_em IS NULL)
    OR (resultado IS NOT NULL AND CHAR_LENGTH(TRIM(resultado)) > 0
        AND coletado_em IS NOT NULL AND registrado_em IS NOT NULL AND registrado_em >= coletado_em)
  )
) ENGINE=InnoDB;

CREATE TABLE vacinacao (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  atendimento_id INT UNSIGNED NOT NULL,
  profissional_id INT UNSIGNED NOT NULL,
  produto VARCHAR(90) NOT NULL,
  lote VARCHAR(35) NOT NULL,
  aplicada_em DATE NOT NULL,
  proxima_dose DATE,
  FOREIGN KEY (atendimento_id) REFERENCES atendimento(id),
  FOREIGN KEY (profissional_id) REFERENCES veterinario(id),
  CHECK (TRIM(produto) <> '' AND TRIM(lote) <> ''),
  CHECK (proxima_dose IS NULL OR proxima_dose > aplicada_em),
  INDEX idx_dose (proxima_dose)
) ENGINE=InnoDB;

CREATE TABLE prescricao (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  atendimento_id INT UNSIGNED NOT NULL,
  medicamento VARCHAR(100) NOT NULL,
  posologia VARCHAR(160) NOT NULL,
  duracao_dias SMALLINT UNSIGNED NOT NULL,
  orientacoes TEXT,
  FOREIGN KEY (atendimento_id) REFERENCES atendimento(id),
  CHECK (duracao_dias BETWEEN 1 AND 365 AND TRIM(posologia) <> '')
) ENGINE=InnoDB;

CREATE TABLE item_servico (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  atendimento_id INT UNSIGNED NOT NULL,
  descricao VARCHAR(100) NOT NULL,
  categoria ENUM('CONSULTA','EXAME','VACINA','PROCEDIMENTO') NOT NULL,
  quantidade SMALLINT UNSIGNED NOT NULL DEFAULT 1,
  preco DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (atendimento_id) REFERENCES atendimento(id),
  CHECK (quantidade > 0 AND preco >= 0)
) ENGINE=InnoDB;

CREATE TABLE pagamento (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  atendimento_id INT UNSIGNED NOT NULL,
  forma ENUM('PIX','DINHEIRO','CARTAO') NOT NULL,
  valor DECIMAL(10,2) NOT NULL,
  pago_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  estornado_em DATETIME,
  FOREIGN KEY (atendimento_id) REFERENCES atendimento(id),
  CHECK (valor > 0),
  CHECK (estornado_em IS NULL OR estornado_em >= pago_em)
) ENGINE=InnoDB;

-- 2. Função, views, procedures e triggers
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

-- 3. Carga dos 150 registros fictícios
USE vetdata_minimo;
SET NAMES utf8mb4;
SET @hoje = CURRENT_DATE;
START TRANSACTION;

INSERT INTO responsavel (id,nome,email,telefone) VALUES
  (1, 'Ana Lima', 'tutor1@example.invalid', '0000000001'),
  (2, 'Bruno Alves', 'tutor2@example.invalid', '0000000002'),
  (3, 'Carla Costa', 'tutor3@example.invalid', '0000000003'),
  (4, 'Diego Reis', 'tutor4@example.invalid', '0000000004'),
  (5, 'Elisa Martins', 'tutor5@example.invalid', '0000000005'),
  (6, 'Fábio Leal', 'tutor6@example.invalid', '0000000006'),
  (7, 'Gabi Melo', 'tutor7@example.invalid', '0000000007'),
  (8, 'Hugo Ramos', 'tutor8@example.invalid', '0000000008'),
  (9, 'Iara Paes', 'tutor9@example.invalid', '0000000009'),
  (10, 'João Nunes', 'tutor10@example.invalid', '0000000010');

INSERT INTO raca (id,especie,nome) VALUES
  (1, 'Cão', 'SRD'),
  (2, 'Cão', 'Poodle'),
  (3, 'Cão', 'Labrador'),
  (4, 'Cão', 'Shih Tzu'),
  (5, 'Gato', 'SRD'),
  (6, 'Gato', 'Siamês'),
  (7, 'Gato', 'Persa'),
  (8, 'Coelho', 'Mini Lop');

INSERT INTO animal (id,nome,nascimento,responsavel_id,raca_id) VALUES
  (1, 'Lua', DATE_SUB(@hoje, INTERVAL 5 MONTH), 1, 1),
  (2, 'Pingo', DATE_SUB(@hoje, INTERVAL 6 MONTH), 1, 2),
  (3, 'Mel', DATE_SUB(@hoje, INTERVAL 7 MONTH), 2, 3),
  (4, 'Nina', DATE_SUB(@hoje, INTERVAL 8 MONTH), 2, 4),
  (5, 'Thor', DATE_SUB(@hoje, INTERVAL 9 MONTH), 3, 5),
  (6, 'Bidu', DATE_SUB(@hoje, INTERVAL 10 MONTH), 3, 6),
  (7, 'Sol', DATE_SUB(@hoje, INTERVAL 11 MONTH), 4, 7),
  (8, 'Amora', DATE_SUB(@hoje, INTERVAL 12 MONTH), 4, 8),
  (9, 'Lola', DATE_SUB(@hoje, INTERVAL 13 MONTH), 5, 1),
  (10, 'Bento', DATE_SUB(@hoje, INTERVAL 14 MONTH), 5, 2),
  (11, 'Mimi', DATE_SUB(@hoje, INTERVAL 15 MONTH), 6, 3),
  (12, 'Tico', DATE_SUB(@hoje, INTERVAL 16 MONTH), 6, 4),
  (13, 'Nuvem', DATE_SUB(@hoje, INTERVAL 17 MONTH), 7, 5),
  (14, 'Pérola', DATE_SUB(@hoje, INTERVAL 18 MONTH), 7, 6),
  (15, 'Theo', DATE_SUB(@hoje, INTERVAL 19 MONTH), 8, 7),
  (16, 'Luna', DATE_SUB(@hoje, INTERVAL 20 MONTH), 8, 8),
  (17, 'Fubá', DATE_SUB(@hoje, INTERVAL 21 MONTH), 9, 1),
  (18, 'Nico', DATE_SUB(@hoje, INTERVAL 22 MONTH), 9, 2),
  (19, 'Babi', DATE_SUB(@hoje, INTERVAL 23 MONTH), 10, 3),
  (20, 'Max', DATE_SUB(@hoje, INTERVAL 24 MONTH), 10, 4);

INSERT INTO veterinario (id,nome,crmv,especialidade) VALUES
  (1, 'Lia Reis', 'FICT-SP-01', 'Clínica geral'),
  (2, 'Marina Souza', 'FICT-SP-02', 'Dermatologia'),
  (3, 'Paulo Prado', 'FICT-SP-03', 'Diagnóstico'),
  (4, 'Bia Lopes', 'FICT-SP-04', 'Medicina preventiva');

INSERT INTO disponibilidade (veterinario_id,dia_semana,inicio,fim) VALUES
  (1, 0, '08:00', '18:00'),
  (1, 1, '08:00', '18:00'),
  (1, 2, '08:00', '18:00'),
  (1, 3, '08:00', '18:00'),
  (1, 4, '08:00', '18:00'),
  (1, 5, '08:00', '18:00'),
  (1, 6, '08:00', '18:00'),
  (2, 0, '08:00', '18:00'),
  (2, 1, '08:00', '18:00'),
  (2, 2, '08:00', '18:00'),
  (2, 3, '08:00', '18:00'),
  (2, 4, '08:00', '18:00'),
  (2, 5, '08:00', '18:00'),
  (2, 6, '08:00', '18:00'),
  (3, 0, '08:00', '18:00'),
  (3, 1, '08:00', '18:00'),
  (3, 2, '08:00', '18:00'),
  (3, 3, '08:00', '18:00'),
  (3, 4, '08:00', '18:00'),
  (3, 5, '08:00', '18:00'),
  (3, 6, '08:00', '18:00'),
  (4, 0, '08:00', '18:00'),
  (4, 1, '08:00', '18:00'),
  (4, 2, '08:00', '18:00'),
  (4, 3, '08:00', '18:00'),
  (4, 4, '08:00', '18:00'),
  (4, 5, '08:00', '18:00'),
  (4, 6, '08:00', '18:00');

INSERT INTO atendimento (id,animal_id,veterinario_id,inicio,fim,motivo,situacao,motivo_cancelamento,emitida_em,desconto_pct) VALUES
  (1, 1, 1, TIMESTAMP(DATE_ADD(@hoje, INTERVAL -42 DAY), '09:00:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL -42 DAY), '09:30:00'), 'Consulta de rotina', 'CONCLUIDO', NULL, DATE_ADD(@hoje, INTERVAL -41 DAY), 10),
  (2, 2, 2, TIMESTAMP(DATE_ADD(@hoje, INTERVAL -40 DAY), '09:00:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL -40 DAY), '09:30:00'), 'Consulta de rotina', 'CONCLUIDO', NULL, DATE_ADD(@hoje, INTERVAL -41 DAY), 0),
  (3, 3, 3, TIMESTAMP(DATE_ADD(@hoje, INTERVAL -38 DAY), '09:00:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL -38 DAY), '09:30:00'), 'Consulta de rotina', 'CONCLUIDO', NULL, DATE_ADD(@hoje, INTERVAL -41 DAY), 10),
  (4, 4, 4, TIMESTAMP(DATE_ADD(@hoje, INTERVAL -36 DAY), '09:00:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL -36 DAY), '09:30:00'), 'Consulta de rotina', 'CONCLUIDO', NULL, DATE_ADD(@hoje, INTERVAL -41 DAY), 0),
  (5, 5, 1, TIMESTAMP(DATE_ADD(@hoje, INTERVAL -34 DAY), '09:00:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL -34 DAY), '09:30:00'), 'Consulta de rotina', 'CONCLUIDO', NULL, DATE_ADD(@hoje, INTERVAL -41 DAY), 10),
  (6, 6, 2, TIMESTAMP(DATE_ADD(@hoje, INTERVAL -32 DAY), '09:00:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL -32 DAY), '09:30:00'), 'Consulta de rotina', 'CONCLUIDO', NULL, DATE_ADD(@hoje, INTERVAL -4 DAY), 0),
  (7, 7, 3, TIMESTAMP(DATE_ADD(@hoje, INTERVAL -30 DAY), '09:00:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL -30 DAY), '09:30:00'), 'Consulta de rotina', 'CONCLUIDO', NULL, DATE_ADD(@hoje, INTERVAL -4 DAY), 10),
  (8, 8, 4, TIMESTAMP(DATE_ADD(@hoje, INTERVAL -28 DAY), '09:00:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL -28 DAY), '09:30:00'), 'Consulta de rotina', 'CONCLUIDO', NULL, DATE_ADD(@hoje, INTERVAL -4 DAY), 0),
  (9, 9, 1, TIMESTAMP(DATE_ADD(@hoje, INTERVAL -26 DAY), '09:00:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL -26 DAY), '09:30:00'), 'Consulta de rotina', 'CONCLUIDO', NULL, DATE_ADD(@hoje, INTERVAL -4 DAY), 10),
  (10, 10, 2, TIMESTAMP(DATE_ADD(@hoje, INTERVAL -24 DAY), '09:00:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL -24 DAY), '09:30:00'), 'Consulta de rotina', 'CONCLUIDO', NULL, NULL, 0),
  (11, 11, 3, TIMESTAMP(DATE_ADD(@hoje, INTERVAL -22 DAY), '09:00:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL -22 DAY), '09:30:00'), 'Consulta de rotina', 'CONCLUIDO', NULL, NULL, 0),
  (12, 12, 4, TIMESTAMP(DATE_ADD(@hoje, INTERVAL -20 DAY), '09:00:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL -20 DAY), '09:30:00'), 'Consulta de rotina', 'CONCLUIDO', NULL, NULL, 0),
  (13, 13, 1, TIMESTAMP(DATE_ADD(@hoje, INTERVAL -18 DAY), '09:00:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL -18 DAY), '09:30:00'), 'Consulta de rotina', 'CONCLUIDO', NULL, NULL, 0),
  (14, 14, 2, TIMESTAMP(DATE_ADD(@hoje, INTERVAL -16 DAY), '09:00:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL -16 DAY), '09:30:00'), 'Consulta de rotina', 'CONCLUIDO', NULL, NULL, 0),
  (15, 15, 3, TIMESTAMP(DATE_ADD(@hoje, INTERVAL -14 DAY), '09:00:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL -14 DAY), '09:30:00'), 'Consulta de rotina', 'CONCLUIDO', NULL, NULL, 0),
  (16, 16, 4, TIMESTAMP(DATE_ADD(@hoje, INTERVAL 1 DAY), '09:00:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL 1 DAY), '09:30:00'), 'Consulta de rotina', 'CONFIRMADO', NULL, NULL, 0),
  (17, 17, 1, TIMESTAMP(DATE_ADD(@hoje, INTERVAL 2 DAY), '09:00:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL 2 DAY), '09:30:00'), 'Consulta de rotina', 'CONFIRMADO', NULL, NULL, 0),
  (18, 18, 2, TIMESTAMP(DATE_ADD(@hoje, INTERVAL 3 DAY), '09:00:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL 3 DAY), '09:30:00'), 'Consulta de rotina', 'CONFIRMADO', NULL, NULL, 0),
  (19, 19, 3, TIMESTAMP(DATE_ADD(@hoje, INTERVAL 4 DAY), '09:00:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL 4 DAY), '09:30:00'), 'Consulta de rotina', 'CONFIRMADO', NULL, NULL, 0),
  (20, 20, 4, TIMESTAMP(DATE_ADD(@hoje, INTERVAL 5 DAY), '09:00:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL 5 DAY), '09:30:00'), 'Consulta de rotina', 'CONFIRMADO', NULL, NULL, 0),
  (21, 1, 1, TIMESTAMP(DATE_ADD(@hoje, INTERVAL 6 DAY), '09:00:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL 6 DAY), '09:30:00'), 'Consulta de rotina', 'CONFIRMADO', NULL, NULL, 0),
  (22, 2, 2, TIMESTAMP(DATE_ADD(@hoje, INTERVAL 7 DAY), '09:00:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL 7 DAY), '09:30:00'), 'Consulta de rotina', 'CONFIRMADO', NULL, NULL, 0),
  (23, 3, 3, TIMESTAMP(DATE_ADD(@hoje, INTERVAL 8 DAY), '09:00:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL 8 DAY), '09:30:00'), 'Consulta de rotina', 'CONFIRMADO', NULL, NULL, 0),
  (24, 4, 4, TIMESTAMP(DATE_ADD(@hoje, INTERVAL 9 DAY), '09:00:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL 9 DAY), '09:30:00'), 'Consulta de rotina', 'CANCELADO', 'Cancelamento solicitado pelo responsável', DATE_ADD(@hoje, INTERVAL -4 DAY), 0);

INSERT INTO registro_clinico (id,atendimento_id,anamnese,diagnostico,procedimento,observacoes,criado_em,retifica_id) VALUES
  (1, 1, 'Avaliação do histórico informado pelo tutor.', 'Avaliação de rotina', 'Exame clínico', 'Reavaliar caso haja alteração.', TIMESTAMP(DATE_ADD(@hoje, INTERVAL -42 DAY), '10:30:00'), NULL),
  (2, 2, 'Avaliação do histórico informado pelo tutor.', 'Avaliação de rotina', 'Exame clínico', 'Reavaliar caso haja alteração.', TIMESTAMP(DATE_ADD(@hoje, INTERVAL -40 DAY), '10:30:00'), NULL),
  (3, 3, 'Avaliação do histórico informado pelo tutor.', 'Avaliação de rotina', 'Exame clínico', 'Reavaliar caso haja alteração.', TIMESTAMP(DATE_ADD(@hoje, INTERVAL -38 DAY), '10:30:00'), NULL),
  (4, 4, 'Avaliação do histórico informado pelo tutor.', 'Avaliação de rotina', 'Exame clínico', 'Reavaliar caso haja alteração.', TIMESTAMP(DATE_ADD(@hoje, INTERVAL -36 DAY), '10:30:00'), NULL),
  (5, 5, 'Avaliação do histórico informado pelo tutor.', 'Avaliação de rotina', 'Exame clínico', 'Reavaliar caso haja alteração.', TIMESTAMP(DATE_ADD(@hoje, INTERVAL -34 DAY), '10:30:00'), NULL),
  (6, 6, 'Avaliação do histórico informado pelo tutor.', 'Avaliação de rotina', 'Exame clínico', 'Reavaliar caso haja alteração.', TIMESTAMP(DATE_ADD(@hoje, INTERVAL -32 DAY), '10:30:00'), NULL),
  (7, 7, 'Avaliação do histórico informado pelo tutor.', 'Avaliação de rotina', 'Exame clínico', 'Reavaliar caso haja alteração.', TIMESTAMP(DATE_ADD(@hoje, INTERVAL -30 DAY), '10:30:00'), NULL),
  (8, 8, 'Avaliação do histórico informado pelo tutor.', 'Avaliação de rotina', 'Exame clínico', 'Reavaliar caso haja alteração.', TIMESTAMP(DATE_ADD(@hoje, INTERVAL -28 DAY), '10:30:00'), NULL),
  (9, 9, 'Avaliação do histórico informado pelo tutor.', 'Avaliação de rotina', 'Exame clínico', 'Reavaliar caso haja alteração.', TIMESTAMP(DATE_ADD(@hoje, INTERVAL -26 DAY), '10:30:00'), NULL),
  (10, 10, 'Avaliação do histórico informado pelo tutor.', 'Avaliação de rotina', 'Exame clínico', 'Reavaliar caso haja alteração.', TIMESTAMP(DATE_ADD(@hoje, INTERVAL -24 DAY), '10:30:00'), NULL),
  (11, 11, 'Avaliação do histórico informado pelo tutor.', 'Avaliação de rotina', 'Exame clínico', 'Reavaliar caso haja alteração.', TIMESTAMP(DATE_ADD(@hoje, INTERVAL -22 DAY), '10:30:00'), NULL),
  (12, 12, 'Avaliação do histórico informado pelo tutor.', 'Avaliação de rotina', 'Exame clínico', 'Reavaliar caso haja alteração.', TIMESTAMP(DATE_ADD(@hoje, INTERVAL -20 DAY), '10:30:00'), NULL),
  (13, 13, 'Avaliação do histórico informado pelo tutor.', 'Avaliação de rotina', 'Exame clínico', 'Reavaliar caso haja alteração.', TIMESTAMP(DATE_ADD(@hoje, INTERVAL -18 DAY), '10:30:00'), NULL),
  (14, 14, 'Avaliação do histórico informado pelo tutor.', 'Avaliação de rotina', 'Exame clínico', 'Reavaliar caso haja alteração.', TIMESTAMP(DATE_ADD(@hoje, INTERVAL -16 DAY), '10:30:00'), NULL),
  (15, 15, 'Avaliação do histórico informado pelo tutor.', 'Avaliação de rotina', 'Exame clínico', 'Reavaliar caso haja alteração.', TIMESTAMP(DATE_ADD(@hoje, INTERVAL -14 DAY), '10:30:00'), NULL),
  (16, 1, 'Retificação do prontuário original.', 'Sem alteração na avaliação de rotina', 'Revisão da anotação', 'Histórico original preservado.', TIMESTAMP(DATE_ADD(@hoje, INTERVAL -38 DAY), '10:30:00'), 1);

INSERT INTO exame (id,atendimento_id,tipo,solicitado_em,coletado_em,resultado,registrado_em) VALUES
  (1, 1, 'Hemograma', TIMESTAMP(DATE_ADD(@hoje, INTERVAL -42 DAY), '09:40:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL -42 DAY), '10:00:00'), 'Resultado fictício para a demonstração', TIMESTAMP(DATE_ADD(@hoje, INTERVAL -41 DAY), '11:00:00')),
  (2, 2, 'Urina tipo I', TIMESTAMP(DATE_ADD(@hoje, INTERVAL -40 DAY), '09:40:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL -40 DAY), '10:00:00'), 'Resultado fictício para a demonstração', TIMESTAMP(DATE_ADD(@hoje, INTERVAL -39 DAY), '11:00:00')),
  (3, 3, 'Hemograma', TIMESTAMP(DATE_ADD(@hoje, INTERVAL -38 DAY), '09:40:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL -38 DAY), '10:00:00'), 'Resultado fictício para a demonstração', TIMESTAMP(DATE_ADD(@hoje, INTERVAL -37 DAY), '11:00:00')),
  (4, 4, 'Urina tipo I', TIMESTAMP(DATE_ADD(@hoje, INTERVAL -36 DAY), '09:40:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL -36 DAY), '10:00:00'), 'Resultado fictício para a demonstração', TIMESTAMP(DATE_ADD(@hoje, INTERVAL -35 DAY), '11:00:00')),
  (5, 5, 'Hemograma', TIMESTAMP(DATE_ADD(@hoje, INTERVAL -34 DAY), '09:40:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL -34 DAY), '10:00:00'), NULL, NULL),
  (6, 6, 'Urina tipo I', TIMESTAMP(DATE_ADD(@hoje, INTERVAL -32 DAY), '09:40:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL -32 DAY), '10:00:00'), NULL, NULL),
  (7, 7, 'Hemograma', TIMESTAMP(DATE_ADD(@hoje, INTERVAL -30 DAY), '09:40:00'), NULL, NULL, NULL),
  (8, 8, 'Urina tipo I', TIMESTAMP(DATE_ADD(@hoje, INTERVAL -28 DAY), '09:40:00'), NULL, NULL, NULL);

INSERT INTO vacinacao (atendimento_id,profissional_id,produto,lote,aplicada_em,proxima_dose) VALUES
  (1, 1, 'Vacina canina', 'FICT-01', DATE_ADD(@hoje, INTERVAL -42 DAY), DATE_ADD(@hoje, INTERVAL -2 DAY)),
  (2, 2, 'Vacina canina', 'FICT-02', DATE_ADD(@hoje, INTERVAL -40 DAY), DATE_ADD(@hoje, INTERVAL -2 DAY)),
  (3, 3, 'Vacina canina', 'FICT-03', DATE_ADD(@hoje, INTERVAL -38 DAY), DATE_ADD(@hoje, INTERVAL -2 DAY)),
  (4, 4, 'Vacina canina', 'FICT-04', DATE_ADD(@hoje, INTERVAL -36 DAY), DATE_ADD(@hoje, INTERVAL 5 DAY)),
  (5, 1, 'Vacina felina', 'FICT-05', DATE_ADD(@hoje, INTERVAL -34 DAY), DATE_ADD(@hoje, INTERVAL 6 DAY)),
  (6, 2, 'Vacina felina', 'FICT-06', DATE_ADD(@hoje, INTERVAL -32 DAY), DATE_ADD(@hoje, INTERVAL 7 DAY)),
  (7, 3, 'Vacina felina', 'FICT-07', DATE_ADD(@hoje, INTERVAL -30 DAY), DATE_ADD(@hoje, INTERVAL 8 DAY)),
  (8, 4, 'Vacina de coelho', 'FICT-08', DATE_ADD(@hoje, INTERVAL -28 DAY), DATE_ADD(@hoje, INTERVAL 9 DAY));

INSERT INTO prescricao (atendimento_id,medicamento,posologia,duracao_dias,orientacoes) VALUES
  (1, 'Medicamento fictício 1', 'Conforme orientação fictícia', 3, 'Exemplo para fins acadêmicos.'),
  (2, 'Medicamento fictício 2', 'Conforme orientação fictícia', 4, 'Exemplo para fins acadêmicos.'),
  (3, 'Medicamento fictício 3', 'Conforme orientação fictícia', 5, 'Exemplo para fins acadêmicos.'),
  (4, 'Medicamento fictício 1', 'Conforme orientação fictícia', 6, 'Exemplo para fins acadêmicos.'),
  (5, 'Medicamento fictício 2', 'Conforme orientação fictícia', 7, 'Exemplo para fins acadêmicos.'),
  (6, 'Medicamento fictício 3', 'Conforme orientação fictícia', 8, 'Exemplo para fins acadêmicos.');

INSERT INTO item_servico (atendimento_id,descricao,categoria,quantidade,preco) VALUES
  (1, 'Consulta', 'CONSULTA', 1, 105),
  (2, 'Exame', 'EXAME', 1, 110),
  (3, 'Vacina', 'VACINA', 1, 115),
  (4, 'Procedimento', 'PROCEDIMENTO', 1, 120),
  (5, 'Consulta', 'CONSULTA', 1, 125),
  (6, 'Exame', 'EXAME', 1, 130),
  (7, 'Vacina', 'VACINA', 1, 135),
  (8, 'Procedimento', 'PROCEDIMENTO', 1, 140),
  (9, 'Consulta', 'CONSULTA', 1, 145),
  (24, 'Exame', 'EXAME', 1, 220);

INSERT INTO pagamento (atendimento_id,forma,valor,pago_em,estornado_em) VALUES
  (1, 'PIX', 50, TIMESTAMP(DATE_ADD(@hoje, INTERVAL -3 DAY), '13:00:00'), NULL),
  (2, 'CARTAO', 50, TIMESTAMP(DATE_ADD(@hoje, INTERVAL -3 DAY), '13:00:00'), NULL),
  (3, 'PIX', 50, TIMESTAMP(DATE_ADD(@hoje, INTERVAL -3 DAY), '13:00:00'), NULL),
  (4, 'CARTAO', 50, TIMESTAMP(DATE_ADD(@hoje, INTERVAL -3 DAY), '13:00:00'), NULL),
  (5, 'PIX', 50, TIMESTAMP(DATE_ADD(@hoje, INTERVAL -3 DAY), '13:00:00'), NULL),
  (6, 'CARTAO', 50, TIMESTAMP(DATE_ADD(@hoje, INTERVAL -3 DAY), '13:00:00'), NULL),
  (7, 'PIX', 50, TIMESTAMP(DATE_ADD(@hoje, INTERVAL -3 DAY), '13:00:00'), NULL),
  (24, 'CARTAO', 75, TIMESTAMP(DATE_ADD(@hoje, INTERVAL -3 DAY), '13:00:00'), TIMESTAMP(DATE_ADD(@hoje, INTERVAL -1 DAY), '14:00:00'));

COMMIT;

-- 4. Doze consultas de demonstração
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

-- 5. Doze testes de aceitação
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

-- 6. Perfis opcionais de operação e gestão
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
