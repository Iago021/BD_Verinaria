-- VETDATA | 02_criacao.sql | 17/09/2026
-- MariaDB 10.4+ / MySQL 8.0.16+. Executar uma vez em banco vazio.
-- Sem DROP DATABASE: uma segunda importação falha sem apagar dados.
CREATE DATABASE IF NOT EXISTS vetdata CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE vetdata;
SET NAMES utf8mb4;
SET time_zone = '-03:00';
SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
SET SESSION sql_mode = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';

-- Pessoa responsável pelo animal.
CREATE TABLE responsavel (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(120) NOT NULL,
  documento CHAR(11) NOT NULL UNIQUE,
  ativo BOOLEAN NOT NULL DEFAULT TRUE,
  criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CHECK (CHAR_LENGTH(TRIM(nome)) >= 2),
  CHECK (documento REGEXP '^[0-9]{11}$'),
  CHECK (ativo IN (0,1))
) ENGINE=InnoDB;

-- Contatos multivalorados separados do cadastro.
CREATE TABLE contato_responsavel (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  responsavel_id INT UNSIGNED NOT NULL,
  tipo ENUM('EMAIL','TELEFONE') NOT NULL,
  valor VARCHAR(160) NOT NULL,
  FOREIGN KEY (responsavel_id) REFERENCES responsavel(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  UNIQUE (responsavel_id,tipo,valor),
  CHECK (CHAR_LENGTH(TRIM(valor)) > 0)
) ENGINE=InnoDB;

-- Catálogo de espécies.
CREATE TABLE especie (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(60) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- Raça pertencente a uma espécie.
CREATE TABLE raca (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  especie_id INT UNSIGNED NOT NULL,
  nome VARCHAR(70) NOT NULL,
  FOREIGN KEY (especie_id) REFERENCES especie(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  UNIQUE (especie_id,nome)
) ENGINE=InnoDB;

-- Paciente com um responsável principal obrigatório.
CREATE TABLE animal (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  responsavel_id INT UNSIGNED NOT NULL,
  raca_id INT UNSIGNED NOT NULL,
  nome VARCHAR(70) NOT NULL,
  sexo ENUM('F','M','NI') NOT NULL DEFAULT 'NI',
  nascimento DATE NULL,
  microchip VARCHAR(30) NULL UNIQUE,
  ativo BOOLEAN NOT NULL DEFAULT TRUE,
  criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (responsavel_id) REFERENCES responsavel(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  FOREIGN KEY (raca_id) REFERENCES raca(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CHECK (CHAR_LENGTH(TRIM(nome)) > 0),
  CHECK (ativo IN (0,1)),
  INDEX idx_animal_nome (nome)
) ENGINE=InnoDB;

-- Catálogo de especialidades veterinárias.
CREATE TABLE especialidade (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(80) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- Profissional e identificação no conselho.
CREATE TABLE veterinario (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(120) NOT NULL,
  crmv VARCHAR(24) NOT NULL UNIQUE,
  ativo BOOLEAN NOT NULL DEFAULT TRUE,
  CHECK (ativo IN (0,1))
) ENGINE=InnoDB;

-- Associação N:N entre profissionais e especialidades.
CREATE TABLE veterinario_especialidade (
  veterinario_id INT UNSIGNED NOT NULL,
  especialidade_id INT UNSIGNED NOT NULL,
  PRIMARY KEY (veterinario_id,especialidade_id),
  FOREIGN KEY (veterinario_id) REFERENCES veterinario(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  FOREIGN KEY (especialidade_id) REFERENCES especialidade(id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB;

-- Janelas semanais de trabalho.
CREATE TABLE disponibilidade (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  veterinario_id INT UNSIGNED NOT NULL,
  dia_semana TINYINT UNSIGNED NOT NULL,
  inicio TIME NOT NULL,
  fim TIME NOT NULL,
  FOREIGN KEY (veterinario_id) REFERENCES veterinario(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CHECK (dia_semana BETWEEN 0 AND 6),
  CHECK (fim > inicio),
  UNIQUE (veterinario_id,dia_semana,inicio)
) ENGINE=InnoDB;

-- Agenda e ciclo de um atendimento.
CREATE TABLE atendimento (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  animal_id INT UNSIGNED NOT NULL,
  veterinario_id INT UNSIGNED NOT NULL,
  inicio DATETIME NOT NULL,
  fim DATETIME NOT NULL,
  motivo VARCHAR(200) NOT NULL,
  status ENUM('AGENDADO','CONFIRMADO','CONCLUIDO','CANCELADO') NOT NULL DEFAULT 'AGENDADO',
  criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (animal_id) REFERENCES animal(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  FOREIGN KEY (veterinario_id) REFERENCES veterinario(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CHECK (fim > inicio),
  CHECK (CHAR_LENGTH(TRIM(motivo)) > 0),
  INDEX idx_agenda_vet_periodo (veterinario_id,inicio,fim,status),
  INDEX idx_historico_animal (animal_id,inicio),
  INDEX idx_agenda_status_inicio (status,inicio)
) ENGINE=InnoDB;

-- Evoluções clínicas imutáveis; correção é novo registro.
CREATE TABLE registro_clinico (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  atendimento_id INT UNSIGNED NOT NULL,
  autor_id INT UNSIGNED NOT NULL,
  anamnese TEXT NOT NULL,
  diagnostico TEXT NOT NULL,
  observacoes TEXT NULL,
  peso_kg DECIMAL(6,2) NULL,
  retifica_id INT UNSIGNED NULL UNIQUE,
  criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (atendimento_id) REFERENCES atendimento(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  FOREIGN KEY (autor_id) REFERENCES veterinario(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  FOREIGN KEY (retifica_id) REFERENCES registro_clinico(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CHECK (peso_kg IS NULL OR peso_kg > 0),
  CHECK (CHAR_LENGTH(TRIM(anamnese)) > 0 AND CHAR_LENGTH(TRIM(diagnostico)) > 0)
) ENGINE=InnoDB;

-- Categoria usada no faturamento gerencial.
CREATE TABLE categoria_servico (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(60) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- Catálogo e preço sugerido atual.
CREATE TABLE servico (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  categoria_id INT UNSIGNED NOT NULL,
  nome VARCHAR(90) NOT NULL UNIQUE,
  preco_base DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (categoria_id) REFERENCES categoria_servico(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CHECK (preco_base >= 0)
) ENGINE=InnoDB;

-- Itens realizados e preço histórico praticado.
CREATE TABLE atendimento_servico (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  atendimento_id INT UNSIGNED NOT NULL,
  servico_id INT UNSIGNED NOT NULL,
  quantidade SMALLINT UNSIGNED NOT NULL DEFAULT 1,
  valor_unitario DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (atendimento_id) REFERENCES atendimento(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  FOREIGN KEY (servico_id) REFERENCES servico(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CHECK (quantidade > 0),
  CHECK (valor_unitario >= 0)
) ENGINE=InnoDB;

-- Catálogo de exames solicitáveis.
CREATE TABLE tipo_exame (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(90) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- Pedido anterior à coleta e ao resultado.
CREATE TABLE exame_solicitacao (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  atendimento_id INT UNSIGNED NOT NULL,
  tipo_exame_id INT UNSIGNED NOT NULL,
  solicitado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  coletado_em DATETIME NULL,
  FOREIGN KEY (atendimento_id) REFERENCES atendimento(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  FOREIGN KEY (tipo_exame_id) REFERENCES tipo_exame(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CHECK (coletado_em IS NULL OR coletado_em >= solicitado_em)
) ENGINE=InnoDB;

-- Resultados versionados por acréscimo, sem sobrescrita.
CREATE TABLE exame_resultado (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  solicitacao_id INT UNSIGNED NOT NULL,
  autor_id INT UNSIGNED NOT NULL,
  resultado TEXT NOT NULL,
  registrado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (solicitacao_id) REFERENCES exame_solicitacao(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  FOREIGN KEY (autor_id) REFERENCES veterinario(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CHECK (CHAR_LENGTH(TRIM(resultado)) > 0)
) ENGINE=InnoDB;

-- Produto vacinal e espécie de destino.
CREATE TABLE vacina (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(90) NOT NULL UNIQUE,
  especie_id INT UNSIGNED NOT NULL,
  FOREIGN KEY (especie_id) REFERENCES especie(id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB;

-- Rastreabilidade e validade do lote.
CREATE TABLE vacina_lote (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  vacina_id INT UNSIGNED NOT NULL,
  codigo VARCHAR(40) NOT NULL,
  validade DATE NOT NULL,
  FOREIGN KEY (vacina_id) REFERENCES vacina(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  UNIQUE (vacina_id,codigo),
  CHECK (CHAR_LENGTH(TRIM(codigo)) > 0)
) ENGINE=InnoDB;

-- Aplicação realizada no contexto do atendimento.
CREATE TABLE vacinacao (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  atendimento_id INT UNSIGNED NOT NULL,
  lote_id INT UNSIGNED NOT NULL,
  profissional_id INT UNSIGNED NOT NULL,
  aplicada_em DATE NOT NULL,
  proxima_dose DATE NULL,
  FOREIGN KEY (atendimento_id) REFERENCES atendimento(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  FOREIGN KEY (lote_id) REFERENCES vacina_lote(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  FOREIGN KEY (profissional_id) REFERENCES veterinario(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CHECK (proxima_dose IS NULL OR proxima_dose > aplicada_em),
  INDEX idx_vacina_proxima (proxima_dose)
) ENGINE=InnoDB;

-- Catálogo de medicamentos de demonstração.
CREATE TABLE medicamento (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- Itens prescritos, vinculados ao atendimento.
CREATE TABLE prescricao (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  atendimento_id INT UNSIGNED NOT NULL,
  medicamento_id INT UNSIGNED NOT NULL,
  posologia VARCHAR(200) NOT NULL,
  duracao_dias SMALLINT UNSIGNED NOT NULL,
  orientacoes TEXT NULL,
  criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (atendimento_id) REFERENCES atendimento(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  FOREIGN KEY (medicamento_id) REFERENCES medicamento(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CHECK (duracao_dias BETWEEN 1 AND 365),
  CHECK (CHAR_LENGTH(TRIM(posologia)) > 0)
) ENGINE=InnoDB;

-- Uma cobrança por atendimento; total calculado dos itens.
CREATE TABLE cobranca (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  atendimento_id INT UNSIGNED NOT NULL UNIQUE,
  desconto_pct DECIMAL(5,2) NOT NULL DEFAULT 0,
  emitida_em DATE NOT NULL,
  vencimento DATE NOT NULL,
  cancelada BOOLEAN NOT NULL DEFAULT FALSE,
  FOREIGN KEY (atendimento_id) REFERENCES atendimento(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CHECK (desconto_pct BETWEEN 0 AND 30),
  CHECK (vencimento >= emitida_em),
  CHECK (cancelada IN (0,1)),
  INDEX idx_cobranca_periodo (emitida_em,cancelada)
) ENGINE=InnoDB;

-- Formas permitidas para recebimentos.
CREATE TABLE forma_pagamento (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(40) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- Recebimentos parciais imutáveis.
CREATE TABLE pagamento (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  cobranca_id INT UNSIGNED NOT NULL,
  forma_id INT UNSIGNED NOT NULL,
  valor DECIMAL(10,2) NOT NULL,
  pago_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (cobranca_id) REFERENCES cobranca(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  FOREIGN KEY (forma_id) REFERENCES forma_pagamento(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CHECK (valor > 0),
  INDEX idx_pagamento_data (pago_em)
) ENGINE=InnoDB;

-- Estorno integral de um pagamento; lançamento separado.
CREATE TABLE estorno (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  pagamento_id INT UNSIGNED NOT NULL UNIQUE,
  motivo VARCHAR(200) NOT NULL,
  estornado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (pagamento_id) REFERENCES pagamento(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CHECK (CHAR_LENGTH(TRIM(motivo)) > 0)
) ENGINE=InnoDB;

-- Auditoria do cancelamento de atendimento.
CREATE TABLE cancelamento (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  atendimento_id INT UNSIGNED NOT NULL UNIQUE,
  motivo VARCHAR(200) NOT NULL,
  cancelado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (atendimento_id) REFERENCES atendimento(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CHECK (CHAR_LENGTH(TRIM(motivo)) > 0)
) ENGINE=InnoDB;
