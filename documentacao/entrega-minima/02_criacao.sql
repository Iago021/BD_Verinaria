-- VetData | Estrutura do banco | MariaDB 11.8.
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
