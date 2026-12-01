-- VETDATA | 03_carga.sql | Somente dados fictícios.
USE vetdata;
SET @hoje=CURRENT_DATE;
START TRANSACTION;

INSERT INTO responsavel (id,nome,documento) VALUES
(1,'Ana Lima','99000000001'),
(2,'Bruno Alves','99000000002'),
(3,'Carla Costa','99000000003'),
(4,'Diego Rocha','99000000004'),
(5,'Elisa Martins','99000000005'),
(6,'Fábio Santos','99000000006'),
(7,'Gabriela Melo','99000000007'),
(8,'Henrique Lopes','99000000008'),
(9,'Isabela Reis','99000000009'),
(10,'João Duarte','99000000010'),
(11,'Luana Castro','99000000011'),
(12,'Marcos Oliveira','99000000012');

INSERT INTO contato_responsavel (responsavel_id,tipo,valor) VALUES
(1,'EMAIL','cliente1@example.invalid'),
(1,'TELEFONE','(11) 0000-0001'),
(2,'EMAIL','cliente2@example.invalid'),
(2,'TELEFONE','(11) 0000-0002'),
(3,'EMAIL','cliente3@example.invalid'),
(3,'TELEFONE','(11) 0000-0003'),
(4,'EMAIL','cliente4@example.invalid'),
(4,'TELEFONE','(11) 0000-0004'),
(5,'EMAIL','cliente5@example.invalid'),
(5,'TELEFONE','(11) 0000-0005'),
(6,'EMAIL','cliente6@example.invalid'),
(6,'TELEFONE','(11) 0000-0006'),
(7,'EMAIL','cliente7@example.invalid'),
(7,'TELEFONE','(11) 0000-0007'),
(8,'EMAIL','cliente8@example.invalid'),
(8,'TELEFONE','(11) 0000-0008'),
(9,'EMAIL','cliente9@example.invalid'),
(9,'TELEFONE','(11) 0000-0009'),
(10,'EMAIL','cliente10@example.invalid'),
(10,'TELEFONE','(11) 0000-0010'),
(11,'EMAIL','cliente11@example.invalid'),
(11,'TELEFONE','(11) 0000-0011'),
(12,'EMAIL','cliente12@example.invalid'),
(12,'TELEFONE','(11) 0000-0012');

INSERT INTO especie (id,nome) VALUES
(1,'Canina'),
(2,'Felina'),
(3,'Coelho'),
(4,'Ave');

INSERT INTO raca (id,especie_id,nome) VALUES
(1,1,'Sem raça definida'),
(2,1,'Golden Retriever'),
(3,1,'Shih-tzu'),
(4,2,'Sem raça definida'),
(5,2,'Siamês'),
(6,2,'Persa'),
(7,3,'Mini Lop'),
(8,4,'Calopsita');

INSERT INTO animal (id,responsavel_id,raca_id,nome,sexo,nascimento,microchip) VALUES
(1,1,1,'Luna','F',DATE_ADD(@hoje,INTERVAL -365 DAY),'DEMO-000001'),
(2,2,2,'Thor','M',DATE_ADD(@hoje,INTERVAL -730 DAY),'DEMO-000002'),
(3,3,3,'Mel','F',DATE_ADD(@hoje,INTERVAL -1095 DAY),'DEMO-000003'),
(4,4,4,'Simba','M',DATE_ADD(@hoje,INTERVAL -1460 DAY),'DEMO-000004'),
(5,5,5,'Nina','F',DATE_ADD(@hoje,INTERVAL -1825 DAY),'DEMO-000005'),
(6,6,6,'Theo','M',DATE_ADD(@hoje,INTERVAL -2190 DAY),'DEMO-000006'),
(7,7,7,'Amora','F',DATE_ADD(@hoje,INTERVAL -2555 DAY),'DEMO-000007'),
(8,8,8,'Pipoca','M',DATE_ADD(@hoje,INTERVAL -365 DAY),'DEMO-000008'),
(9,9,1,'Bento','F',DATE_ADD(@hoje,INTERVAL -730 DAY),'DEMO-000009'),
(10,10,2,'Lola','M',DATE_ADD(@hoje,INTERVAL -1095 DAY),'DEMO-000010'),
(11,11,4,'Milo','F',DATE_ADD(@hoje,INTERVAL -1460 DAY),'DEMO-000011'),
(12,12,5,'Jade','M',DATE_ADD(@hoje,INTERVAL -1825 DAY),'DEMO-000012'),
(13,1,1,'Paçoca','F',DATE_ADD(@hoje,INTERVAL -2190 DAY),'DEMO-000013'),
(14,2,3,'Belinha','M',DATE_ADD(@hoje,INTERVAL -2555 DAY),'DEMO-000014'),
(15,3,4,'Tom','F',DATE_ADD(@hoje,INTERVAL -365 DAY),'DEMO-000015'),
(16,4,6,'Kiara','M',DATE_ADD(@hoje,INTERVAL -730 DAY),'DEMO-000016'),
(17,5,1,'Cacau','F',DATE_ADD(@hoje,INTERVAL -1095 DAY),'DEMO-000017'),
(18,6,8,'Chico','M',DATE_ADD(@hoje,INTERVAL -1460 DAY),'DEMO-000018'),
(19,7,4,'Lua','F',DATE_ADD(@hoje,INTERVAL -1825 DAY),'DEMO-000019'),
(20,8,2,'Fred','M',DATE_ADD(@hoje,INTERVAL -2190 DAY),'DEMO-000020');

INSERT INTO especialidade (id,nome) VALUES
(1,'Clínica geral'),
(2,'Dermatologia'),
(3,'Diagnóstico por imagem'),
(4,'Animais silvestres'),
(5,'Cirurgia');

INSERT INTO veterinario (id,nome,crmv) VALUES
(1,'Marina Azevedo','DEMO-SP-001'),
(2,'Rafael Nunes','DEMO-SP-002'),
(3,'Beatriz Campos','DEMO-SP-003'),
(4,'Lucas Teixeira','DEMO-SP-004');

INSERT INTO veterinario_especialidade (veterinario_id,especialidade_id) VALUES
(1,1),
(1,2),
(2,1),
(2,5),
(3,1),
(3,3),
(4,1),
(4,4);

INSERT INTO disponibilidade (veterinario_id,dia_semana,inicio,fim) VALUES
(1,0,'08:00','18:00'),
(1,1,'08:00','18:00'),
(1,2,'08:00','18:00'),
(1,3,'08:00','18:00'),
(1,4,'08:00','18:00'),
(1,5,'08:00','18:00'),
(1,6,'08:00','18:00'),
(2,0,'08:00','18:00'),
(2,1,'08:00','18:00'),
(2,2,'08:00','18:00'),
(2,3,'08:00','18:00'),
(2,4,'08:00','18:00'),
(2,5,'08:00','18:00'),
(2,6,'08:00','18:00'),
(3,0,'08:00','18:00'),
(3,1,'08:00','18:00'),
(3,2,'08:00','18:00'),
(3,3,'08:00','18:00'),
(3,4,'08:00','18:00'),
(3,5,'08:00','18:00'),
(3,6,'08:00','18:00'),
(4,0,'08:00','18:00'),
(4,1,'08:00','18:00'),
(4,2,'08:00','18:00'),
(4,3,'08:00','18:00'),
(4,4,'08:00','18:00'),
(4,5,'08:00','18:00'),
(4,6,'08:00','18:00');

INSERT INTO categoria_servico (id,nome) VALUES
(1,'Consultas'),
(2,'Exames'),
(3,'Vacinação'),
(4,'Procedimentos');

INSERT INTO servico (id,categoria_id,nome,preco_base) VALUES
(1,1,'Consulta clínica',150),
(2,1,'Retorno clínico',80),
(3,2,'Hemograma',90),
(4,2,'Ultrassonografia',220),
(5,3,'Aplicação de vacina',100),
(6,4,'Curativo',60),
(7,4,'Avaliação pré-operatória',180),
(8,2,'Exame de urina',70);

INSERT INTO tipo_exame (id,nome) VALUES
(1,'Hemograma'),
(2,'Ultrassonografia'),
(3,'Urina tipo I'),
(4,'Perfil bioquímico'),
(5,'Citologia');

INSERT INTO vacina (id,nome,especie_id) VALUES
(1,'Produto canino demonstrativo',1),
(2,'Produto felino demonstrativo',2),
(3,'Produto para coelhos demonstrativo',3),
(4,'Produto para aves demonstrativo',4);

INSERT INTO vacina_lote (id,vacina_id,codigo,validade) VALUES
(1,1,'DEMO-2026-1',DATE_ADD(@hoje,INTERVAL 360 DAY)),
(2,2,'DEMO-2026-2',DATE_ADD(@hoje,INTERVAL 360 DAY)),
(3,3,'DEMO-2026-3',DATE_ADD(@hoje,INTERVAL 360 DAY)),
(4,4,'DEMO-2026-4',DATE_ADD(@hoje,INTERVAL 360 DAY)),
(5,1,'DEMO-2026-5',DATE_ADD(@hoje,INTERVAL 180 DAY)),
(6,2,'LOTE-VENCIDO-TESTE',DATE_ADD(@hoje,INTERVAL -90 DAY));

INSERT INTO medicamento (id,nome) VALUES
(1,'Medicamento demonstrativo A'),
(2,'Medicamento demonstrativo B'),
(3,'Medicamento demonstrativo C'),
(4,'Medicamento demonstrativo D'),
(5,'Medicamento demonstrativo E');

INSERT INTO forma_pagamento (id,nome) VALUES
(1,'Pix'),
(2,'Dinheiro'),
(3,'Cartão de débito'),
(4,'Cartão de crédito');

INSERT INTO atendimento (id,animal_id,veterinario_id,inicio,fim,motivo) VALUES
(1,1,1,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -60 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -60 DAY),'09:40:00'),'Consulta de rotina'),
(2,2,2,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -60 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -60 DAY),'09:40:00'),'Consulta de rotina'),
(3,3,3,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -60 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -60 DAY),'09:40:00'),'Consulta de rotina'),
(4,4,4,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -60 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -60 DAY),'09:40:00'),'Consulta de rotina'),
(5,5,1,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -59 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -59 DAY),'09:40:00'),'Consulta de rotina'),
(6,6,2,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -59 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -59 DAY),'09:40:00'),'Consulta de rotina'),
(7,7,3,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -59 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -59 DAY),'09:40:00'),'Consulta de rotina'),
(8,8,4,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -59 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -59 DAY),'09:40:00'),'Consulta de rotina'),
(9,9,1,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -58 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -58 DAY),'09:40:00'),'Consulta de rotina'),
(10,10,2,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -58 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -58 DAY),'09:40:00'),'Consulta de rotina'),
(11,11,3,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -58 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -58 DAY),'09:40:00'),'Consulta de rotina'),
(12,12,4,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -58 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -58 DAY),'09:40:00'),'Consulta de rotina'),
(13,13,1,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -57 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -57 DAY),'09:40:00'),'Consulta de rotina'),
(14,14,2,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -57 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -57 DAY),'09:40:00'),'Consulta de rotina'),
(15,15,3,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -57 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -57 DAY),'09:40:00'),'Consulta de rotina'),
(16,16,4,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -57 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -57 DAY),'09:40:00'),'Consulta de rotina'),
(17,17,1,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -56 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -56 DAY),'09:40:00'),'Consulta de rotina'),
(18,18,2,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -56 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -56 DAY),'09:40:00'),'Consulta de rotina'),
(19,19,3,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -56 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -56 DAY),'09:40:00'),'Consulta de rotina'),
(20,20,4,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -56 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -56 DAY),'09:40:00'),'Consulta de rotina'),
(21,1,1,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -25 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -25 DAY),'09:40:00'),'Retorno e acompanhamento'),
(22,2,2,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -25 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -25 DAY),'09:40:00'),'Retorno e acompanhamento'),
(23,3,3,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -25 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -25 DAY),'09:40:00'),'Retorno e acompanhamento'),
(24,4,4,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -25 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -25 DAY),'09:40:00'),'Retorno e acompanhamento'),
(25,5,1,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -24 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -24 DAY),'09:40:00'),'Retorno e acompanhamento'),
(26,6,2,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -24 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -24 DAY),'09:40:00'),'Retorno e acompanhamento'),
(27,7,3,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -24 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -24 DAY),'09:40:00'),'Retorno e acompanhamento'),
(28,8,4,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -24 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -24 DAY),'09:40:00'),'Retorno e acompanhamento'),
(29,9,1,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -23 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -23 DAY),'09:40:00'),'Retorno e acompanhamento'),
(30,10,2,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -23 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -23 DAY),'09:40:00'),'Retorno e acompanhamento'),
(31,11,3,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -23 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -23 DAY),'09:40:00'),'Retorno e acompanhamento'),
(32,12,4,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -23 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -23 DAY),'09:40:00'),'Retorno e acompanhamento'),
(33,13,1,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -22 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -22 DAY),'09:40:00'),'Retorno e acompanhamento'),
(34,14,2,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -22 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -22 DAY),'09:40:00'),'Retorno e acompanhamento'),
(35,15,3,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -22 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -22 DAY),'09:40:00'),'Retorno e acompanhamento'),
(36,16,4,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -22 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -22 DAY),'09:40:00'),'Retorno e acompanhamento'),
(37,17,1,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -21 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -21 DAY),'09:40:00'),'Retorno e acompanhamento'),
(38,18,2,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -21 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -21 DAY),'09:40:00'),'Retorno e acompanhamento'),
(39,19,3,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -21 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -21 DAY),'09:40:00'),'Retorno e acompanhamento'),
(40,20,4,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -21 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -21 DAY),'09:40:00'),'Retorno e acompanhamento'),
(41,1,1,TIMESTAMP(DATE_ADD(@hoje,INTERVAL 0 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL 0 DAY),'09:40:00'),'Consulta de rotina'),
(42,2,2,TIMESTAMP(DATE_ADD(@hoje,INTERVAL 0 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL 0 DAY),'09:40:00'),'Avaliação dermatológica'),
(43,3,3,TIMESTAMP(DATE_ADD(@hoje,INTERVAL 0 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL 0 DAY),'09:40:00'),'Vacinação'),
(44,4,4,TIMESTAMP(DATE_ADD(@hoje,INTERVAL 0 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL 0 DAY),'09:40:00'),'Retorno clínico'),
(45,5,1,TIMESTAMP(DATE_ADD(@hoje,INTERVAL 0 DAY),'10:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL 0 DAY),'10:40:00'),'Consulta de rotina'),
(46,6,2,TIMESTAMP(DATE_ADD(@hoje,INTERVAL 0 DAY),'10:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL 0 DAY),'10:40:00'),'Avaliação dermatológica'),
(47,7,3,TIMESTAMP(DATE_ADD(@hoje,INTERVAL 0 DAY),'10:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL 0 DAY),'10:40:00'),'Vacinação'),
(48,8,4,TIMESTAMP(DATE_ADD(@hoje,INTERVAL 0 DAY),'10:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL 0 DAY),'10:40:00'),'Retorno clínico'),
(49,9,1,TIMESTAMP(DATE_ADD(@hoje,INTERVAL 1 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL 1 DAY),'09:40:00'),'Consulta de rotina'),
(50,10,2,TIMESTAMP(DATE_ADD(@hoje,INTERVAL 1 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL 1 DAY),'09:40:00'),'Avaliação dermatológica'),
(51,11,3,TIMESTAMP(DATE_ADD(@hoje,INTERVAL 1 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL 1 DAY),'09:40:00'),'Vacinação'),
(52,12,4,TIMESTAMP(DATE_ADD(@hoje,INTERVAL 1 DAY),'09:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL 1 DAY),'09:40:00'),'Retorno clínico'),
(53,13,1,TIMESTAMP(DATE_ADD(@hoje,INTERVAL 2 DAY),'10:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL 2 DAY),'10:40:00'),'Consulta de rotina'),
(54,14,2,TIMESTAMP(DATE_ADD(@hoje,INTERVAL 2 DAY),'10:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL 2 DAY),'10:40:00'),'Avaliação dermatológica'),
(55,15,3,TIMESTAMP(DATE_ADD(@hoje,INTERVAL 2 DAY),'10:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL 2 DAY),'10:40:00'),'Vacinação'),
(56,16,4,TIMESTAMP(DATE_ADD(@hoje,INTERVAL 2 DAY),'10:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL 2 DAY),'10:40:00'),'Retorno clínico'),
(57,20,4,TIMESTAMP(DATE_ADD(@hoje,INTERVAL 3 DAY),'15:00:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL 3 DAY),'15:40:00'),'Agendamento cancelado de demonstração');

INSERT INTO registro_clinico (atendimento_id,autor_id,anamnese,diagnostico,observacoes,peso_kg,criado_em) VALUES
(1,1,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',2.0,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -60 DAY),'09:20:00')),
(2,2,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',4.2,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -60 DAY),'09:20:00')),
(3,3,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',6.4,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -60 DAY),'09:20:00')),
(4,4,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',8.6,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -60 DAY),'09:20:00')),
(5,1,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',10.8,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -59 DAY),'09:20:00')),
(6,2,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',13.0,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -59 DAY),'09:20:00')),
(7,3,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',15.2,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -59 DAY),'09:20:00')),
(8,4,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',17.4,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -59 DAY),'09:20:00')),
(9,1,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',19.6,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -58 DAY),'09:20:00')),
(10,2,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',21.8,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -58 DAY),'09:20:00')),
(11,3,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',24.0,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -58 DAY),'09:20:00')),
(12,4,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',26.2,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -58 DAY),'09:20:00')),
(13,1,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',2.0,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -57 DAY),'09:20:00')),
(14,2,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',4.2,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -57 DAY),'09:20:00')),
(15,3,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',6.4,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -57 DAY),'09:20:00')),
(16,4,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',8.6,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -57 DAY),'09:20:00')),
(17,1,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',10.8,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -56 DAY),'09:20:00')),
(18,2,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',13.0,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -56 DAY),'09:20:00')),
(19,3,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',15.2,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -56 DAY),'09:20:00')),
(20,4,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',17.4,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -56 DAY),'09:20:00')),
(21,1,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',19.6,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -25 DAY),'09:20:00')),
(22,2,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',21.8,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -25 DAY),'09:20:00')),
(23,3,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',24.0,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -25 DAY),'09:20:00')),
(24,4,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',26.2,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -25 DAY),'09:20:00')),
(25,1,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',2.0,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -24 DAY),'09:20:00')),
(26,2,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',4.2,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -24 DAY),'09:20:00')),
(27,3,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',6.4,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -24 DAY),'09:20:00')),
(28,4,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',8.6,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -24 DAY),'09:20:00')),
(29,1,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',10.8,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -23 DAY),'09:20:00')),
(30,2,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',13.0,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -23 DAY),'09:20:00')),
(31,3,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',15.2,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -23 DAY),'09:20:00')),
(32,4,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',17.4,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -23 DAY),'09:20:00')),
(33,1,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',19.6,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -22 DAY),'09:20:00')),
(34,2,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',21.8,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -22 DAY),'09:20:00')),
(35,3,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',24.0,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -22 DAY),'09:20:00')),
(36,4,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',26.2,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -22 DAY),'09:20:00')),
(37,1,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',2.0,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -21 DAY),'09:20:00')),
(38,2,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',4.2,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -21 DAY),'09:20:00')),
(39,3,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',6.4,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -21 DAY),'09:20:00')),
(40,4,'Registro fictício: avaliação de rotina e histórico informado pelo responsável.','Avaliação demonstrativa, sem validade clínica.','Dados exclusivamente acadêmicos.',8.6,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -21 DAY),'09:20:00'));

INSERT INTO registro_clinico (atendimento_id,autor_id,anamnese,diagnostico,observacoes,peso_kg,retifica_id) VALUES
(1,1,'Retificação demonstrativa: ajuste do peso aferido.','Mantida a avaliação demonstrativa.','Original preservado no histórico.',2.1,1);

INSERT INTO atendimento_servico (atendimento_id,servico_id,quantidade,valor_unitario) VALUES
(1,1,1,150),
(2,1,1,150),
(3,1,1,150),
(4,1,1,150),
(5,1,1,150),
(6,1,1,150),
(7,1,1,150),
(8,1,1,150),
(9,1,1,150),
(10,1,1,150),
(11,1,1,150),
(12,1,1,150),
(13,1,1,150),
(14,1,1,150),
(15,1,1,150),
(16,1,1,150),
(17,1,1,150),
(18,1,1,150),
(19,1,1,150),
(20,1,1,150),
(21,2,1,80),
(22,2,1,80),
(23,2,1,80),
(24,2,1,80),
(25,2,1,80),
(26,2,1,80),
(27,2,1,80),
(28,2,1,80),
(29,2,1,80),
(30,2,1,80),
(31,2,1,80),
(32,2,1,80),
(33,2,1,80),
(34,2,1,80),
(35,2,1,80),
(36,2,1,80),
(37,2,1,80),
(38,2,1,80),
(39,2,1,80),
(40,2,1,80),
(1,3,1,90),
(2,4,1,220),
(3,5,1,100),
(4,6,1,60),
(5,7,1,180),
(6,8,1,70),
(7,3,1,90),
(8,4,1,220),
(9,5,1,100),
(10,6,1,60),
(11,7,1,180),
(12,8,1,70),
(13,3,1,90),
(14,4,1,220),
(15,5,1,100),
(16,6,1,60),
(17,7,1,180),
(18,8,1,70),
(19,3,1,90),
(20,4,1,220),
(21,5,1,100),
(22,6,1,60),
(23,7,1,180),
(24,8,1,70),
(25,3,1,90),
(26,4,1,220),
(27,5,1,100),
(28,6,1,60),
(29,7,1,180),
(30,8,1,70),
(41,1,1,150),
(57,1,1,150);

INSERT INTO exame_solicitacao (id,atendimento_id,tipo_exame_id,solicitado_em,coletado_em) VALUES
(1,21,1,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -25 DAY),'09:10:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -25 DAY),'09:20:00')),
(2,22,2,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -25 DAY),'09:10:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -25 DAY),'09:20:00')),
(3,23,3,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -25 DAY),'09:10:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -25 DAY),'09:20:00')),
(4,24,4,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -25 DAY),'09:10:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -25 DAY),'09:20:00')),
(5,25,5,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -24 DAY),'09:10:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -24 DAY),'09:20:00')),
(6,26,1,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -24 DAY),'09:10:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -24 DAY),'09:20:00')),
(7,27,2,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -24 DAY),'09:10:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -24 DAY),'09:20:00')),
(8,28,3,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -24 DAY),'09:10:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -24 DAY),'09:20:00')),
(9,29,4,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -23 DAY),'09:10:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -23 DAY),'09:20:00')),
(10,30,5,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -23 DAY),'09:10:00'),TIMESTAMP(DATE_ADD(@hoje,INTERVAL -23 DAY),'09:20:00')),
(11,31,1,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -23 DAY),'09:10:00'),NULL),
(12,32,2,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -23 DAY),'09:10:00'),NULL),
(13,33,3,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -22 DAY),'09:10:00'),NULL),
(14,34,4,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -22 DAY),'09:10:00'),NULL),
(15,35,5,TIMESTAMP(DATE_ADD(@hoje,INTERVAL -22 DAY),'09:10:00'),NULL);

INSERT INTO exame_resultado (solicitacao_id,autor_id,resultado,registrado_em) VALUES
(1,1,'Resultado de demonstração: laudo fictício para validação do sistema.',TIMESTAMP(DATE_ADD(@hoje,INTERVAL -24 DAY),'14:00:00')),
(2,2,'Resultado de demonstração: laudo fictício para validação do sistema.',TIMESTAMP(DATE_ADD(@hoje,INTERVAL -24 DAY),'14:00:00')),
(3,3,'Resultado de demonstração: laudo fictício para validação do sistema.',TIMESTAMP(DATE_ADD(@hoje,INTERVAL -24 DAY),'14:00:00')),
(4,4,'Resultado de demonstração: laudo fictício para validação do sistema.',TIMESTAMP(DATE_ADD(@hoje,INTERVAL -24 DAY),'14:00:00')),
(5,1,'Resultado de demonstração: laudo fictício para validação do sistema.',TIMESTAMP(DATE_ADD(@hoje,INTERVAL -23 DAY),'14:00:00')),
(6,2,'Resultado de demonstração: laudo fictício para validação do sistema.',TIMESTAMP(DATE_ADD(@hoje,INTERVAL -23 DAY),'14:00:00')),
(7,3,'Resultado de demonstração: laudo fictício para validação do sistema.',TIMESTAMP(DATE_ADD(@hoje,INTERVAL -23 DAY),'14:00:00')),
(8,4,'Resultado de demonstração: laudo fictício para validação do sistema.',TIMESTAMP(DATE_ADD(@hoje,INTERVAL -23 DAY),'14:00:00'));

INSERT INTO exame_resultado (solicitacao_id,autor_id,resultado) VALUES
(1,1,'Retificação de demonstração. O laudo anterior permanece disponível.');

INSERT INTO vacinacao (atendimento_id,lote_id,profissional_id,aplicada_em,proxima_dose) VALUES
(1,1,1,DATE_ADD(@hoje,INTERVAL -60 DAY),DATE_ADD(@hoje,INTERVAL -20 DAY)),
(2,1,2,DATE_ADD(@hoje,INTERVAL -60 DAY),DATE_ADD(@hoje,INTERVAL -17 DAY)),
(3,1,3,DATE_ADD(@hoje,INTERVAL -60 DAY),DATE_ADD(@hoje,INTERVAL -14 DAY)),
(4,2,4,DATE_ADD(@hoje,INTERVAL -60 DAY),DATE_ADD(@hoje,INTERVAL -11 DAY)),
(5,2,1,DATE_ADD(@hoje,INTERVAL -59 DAY),DATE_ADD(@hoje,INTERVAL -8 DAY)),
(6,2,2,DATE_ADD(@hoje,INTERVAL -59 DAY),DATE_ADD(@hoje,INTERVAL -5 DAY)),
(7,3,3,DATE_ADD(@hoje,INTERVAL -59 DAY),DATE_ADD(@hoje,INTERVAL -2 DAY)),
(8,4,4,DATE_ADD(@hoje,INTERVAL -59 DAY),DATE_ADD(@hoje,INTERVAL 1 DAY)),
(9,1,1,DATE_ADD(@hoje,INTERVAL -58 DAY),DATE_ADD(@hoje,INTERVAL 4 DAY)),
(10,1,2,DATE_ADD(@hoje,INTERVAL -58 DAY),DATE_ADD(@hoje,INTERVAL 7 DAY)),
(11,2,3,DATE_ADD(@hoje,INTERVAL -58 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(12,2,4,DATE_ADD(@hoje,INTERVAL -58 DAY),DATE_ADD(@hoje,INTERVAL 13 DAY)),
(21,1,1,DATE_ADD(@hoje,INTERVAL -25 DAY),DATE_ADD(@hoje,INTERVAL 180 DAY)),
(22,1,2,DATE_ADD(@hoje,INTERVAL -25 DAY),DATE_ADD(@hoje,INTERVAL 181 DAY)),
(23,1,3,DATE_ADD(@hoje,INTERVAL -25 DAY),DATE_ADD(@hoje,INTERVAL 182 DAY)),
(24,2,4,DATE_ADD(@hoje,INTERVAL -25 DAY),DATE_ADD(@hoje,INTERVAL 183 DAY));

INSERT INTO prescricao (atendimento_id,medicamento_id,posologia,duracao_dias,orientacoes) VALUES
(1,1,'Posologia fictícia para teste; não utilizar em animais.',5,'Exemplo acadêmico sem validade clínica.'),
(2,2,'Posologia fictícia para teste; não utilizar em animais.',6,'Exemplo acadêmico sem validade clínica.'),
(3,3,'Posologia fictícia para teste; não utilizar em animais.',7,'Exemplo acadêmico sem validade clínica.'),
(4,4,'Posologia fictícia para teste; não utilizar em animais.',5,'Exemplo acadêmico sem validade clínica.'),
(5,5,'Posologia fictícia para teste; não utilizar em animais.',6,'Exemplo acadêmico sem validade clínica.'),
(6,1,'Posologia fictícia para teste; não utilizar em animais.',7,'Exemplo acadêmico sem validade clínica.'),
(7,2,'Posologia fictícia para teste; não utilizar em animais.',5,'Exemplo acadêmico sem validade clínica.'),
(8,3,'Posologia fictícia para teste; não utilizar em animais.',6,'Exemplo acadêmico sem validade clínica.'),
(9,4,'Posologia fictícia para teste; não utilizar em animais.',7,'Exemplo acadêmico sem validade clínica.'),
(10,5,'Posologia fictícia para teste; não utilizar em animais.',5,'Exemplo acadêmico sem validade clínica.'),
(11,1,'Posologia fictícia para teste; não utilizar em animais.',6,'Exemplo acadêmico sem validade clínica.'),
(12,2,'Posologia fictícia para teste; não utilizar em animais.',7,'Exemplo acadêmico sem validade clínica.'),
(13,3,'Posologia fictícia para teste; não utilizar em animais.',5,'Exemplo acadêmico sem validade clínica.'),
(14,4,'Posologia fictícia para teste; não utilizar em animais.',6,'Exemplo acadêmico sem validade clínica.'),
(15,5,'Posologia fictícia para teste; não utilizar em animais.',7,'Exemplo acadêmico sem validade clínica.');

INSERT INTO cobranca (id,atendimento_id,desconto_pct,emitida_em,vencimento) VALUES
(1,1,10,DATE_ADD(@hoje,INTERVAL -60 DAY),DATE_ADD(@hoje,INTERVAL -5 DAY)),
(2,2,0,DATE_ADD(@hoje,INTERVAL -60 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(3,3,0,DATE_ADD(@hoje,INTERVAL -60 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(4,4,0,DATE_ADD(@hoje,INTERVAL -60 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(5,5,0,DATE_ADD(@hoje,INTERVAL -59 DAY),DATE_ADD(@hoje,INTERVAL -5 DAY)),
(6,6,10,DATE_ADD(@hoje,INTERVAL -59 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(7,7,0,DATE_ADD(@hoje,INTERVAL -59 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(8,8,0,DATE_ADD(@hoje,INTERVAL -59 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(9,9,0,DATE_ADD(@hoje,INTERVAL -58 DAY),DATE_ADD(@hoje,INTERVAL -5 DAY)),
(10,10,0,DATE_ADD(@hoje,INTERVAL -58 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(11,11,10,DATE_ADD(@hoje,INTERVAL -58 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(12,12,0,DATE_ADD(@hoje,INTERVAL -58 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(13,13,0,DATE_ADD(@hoje,INTERVAL -57 DAY),DATE_ADD(@hoje,INTERVAL -5 DAY)),
(14,14,0,DATE_ADD(@hoje,INTERVAL -57 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(15,15,0,DATE_ADD(@hoje,INTERVAL -57 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(16,16,10,DATE_ADD(@hoje,INTERVAL -57 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(17,17,0,DATE_ADD(@hoje,INTERVAL -56 DAY),DATE_ADD(@hoje,INTERVAL -5 DAY)),
(18,18,0,DATE_ADD(@hoje,INTERVAL -56 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(19,19,0,DATE_ADD(@hoje,INTERVAL -56 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(20,20,0,DATE_ADD(@hoje,INTERVAL -56 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(21,21,10,DATE_ADD(@hoje,INTERVAL -25 DAY),DATE_ADD(@hoje,INTERVAL -5 DAY)),
(22,22,0,DATE_ADD(@hoje,INTERVAL -25 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(23,23,0,DATE_ADD(@hoje,INTERVAL -25 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(24,24,0,DATE_ADD(@hoje,INTERVAL -25 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(25,25,0,DATE_ADD(@hoje,INTERVAL -24 DAY),DATE_ADD(@hoje,INTERVAL -5 DAY)),
(26,26,10,DATE_ADD(@hoje,INTERVAL -24 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(27,27,0,DATE_ADD(@hoje,INTERVAL -24 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(28,28,0,DATE_ADD(@hoje,INTERVAL -24 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(29,29,0,DATE_ADD(@hoje,INTERVAL -23 DAY),DATE_ADD(@hoje,INTERVAL -5 DAY)),
(30,30,0,DATE_ADD(@hoje,INTERVAL -23 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(31,31,10,DATE_ADD(@hoje,INTERVAL -23 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(32,32,0,DATE_ADD(@hoje,INTERVAL -23 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(33,33,0,DATE_ADD(@hoje,INTERVAL -22 DAY),DATE_ADD(@hoje,INTERVAL -5 DAY)),
(34,34,0,DATE_ADD(@hoje,INTERVAL -22 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(35,35,0,DATE_ADD(@hoje,INTERVAL -22 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(36,36,10,DATE_ADD(@hoje,INTERVAL -22 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(37,37,0,DATE_ADD(@hoje,INTERVAL -21 DAY),DATE_ADD(@hoje,INTERVAL -5 DAY)),
(38,38,0,DATE_ADD(@hoje,INTERVAL -21 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(39,39,0,DATE_ADD(@hoje,INTERVAL -21 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(40,40,0,DATE_ADD(@hoje,INTERVAL -21 DAY),DATE_ADD(@hoje,INTERVAL 10 DAY)),
(41,41,0,DATE_ADD(@hoje,INTERVAL 0 DAY),DATE_ADD(@hoje,INTERVAL 7 DAY)),
(42,57,0,DATE_ADD(@hoje,INTERVAL 0 DAY),DATE_ADD(@hoje,INTERVAL 7 DAY));

INSERT INTO pagamento(cobranca_id,forma_id,valor) SELECT id,1,ROUND(total_liquido/2,2) FROM vw_financeiro WHERE id<=40 AND MOD(id,4)<>0;

INSERT INTO pagamento(cobranca_id,forma_id,valor) SELECT id,3,saldo FROM vw_financeiro WHERE id<=40 AND MOD(id,4) IN (1,2);

INSERT INTO pagamento (cobranca_id,forma_id,valor) VALUES
(42,1,60);

UPDATE atendimento SET status='CONCLUIDO' WHERE id<=40;

UPDATE atendimento SET status='CONFIRMADO' WHERE id BETWEEN 41 AND 44;

COMMIT;

CALL sp_cancelar(57,'Cancelamento solicitado pelo responsável (demonstração).');
