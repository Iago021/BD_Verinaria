-- VetData | Carga fictícia | Execute depois de 02_criacao.sql.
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
