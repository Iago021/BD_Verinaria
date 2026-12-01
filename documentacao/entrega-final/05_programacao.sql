-- VETDATA | 05_programacao.sql
-- Instalar ANTES da carga para testar os dados sob as mesmas regras de produção.
USE vetdata;

-- Arredonda cada item antes da soma, inclusive em relatórios por categoria.
DELIMITER $$
CREATE FUNCTION fn_valor_item_liquido(
 p_quantidade SMALLINT UNSIGNED,
 p_valor_unitario DECIMAL(10,2),
 p_desconto_pct DECIMAL(5,2)
)
RETURNS DECIMAL(16,2)
DETERMINISTIC
NO SQL
RETURN ROUND(p_quantidade * p_valor_unitario * (1 - p_desconto_pct / 100), 2)$$
DELIMITER ;

CREATE VIEW vw_agenda AS
SELECT a.id,a.inicio,a.fim,a.status,a.motivo,a.animal_id,a.veterinario_id,
       n.nome AS animal,e.nome AS especie,r.nome AS responsavel,v.nome AS veterinario
FROM atendimento a JOIN animal n ON n.id=a.animal_id
JOIN raca ra ON ra.id=n.raca_id JOIN especie e ON e.id=ra.especie_id
JOIN responsavel r ON r.id=n.responsavel_id JOIN veterinario v ON v.id=a.veterinario_id;

CREATE VIEW vw_financeiro AS
SELECT x.*, GREATEST(x.total_liquido-x.recebido,0) AS saldo,
  CASE WHEN x.cancelada=1 THEN 'CANCELADA'
       WHEN x.recebido>=x.total_liquido THEN 'PAGA'
       WHEN x.vencimento<CURRENT_DATE THEN 'ATRASADA'
       WHEN x.recebido>0 THEN 'PARCIAL' ELSE 'ABERTA' END AS situacao
FROM (
 SELECT c.id,c.atendimento_id,c.desconto_pct,c.emitida_em,c.vencimento,c.cancelada,
   COALESCE(it.bruto,0) AS total_bruto,COALESCE(it.liquido,0) AS total_original,
   CASE WHEN c.cancelada=1 THEN 0 ELSE COALESCE(it.liquido,0) END AS total_liquido,
   COALESCE(p.recebido,0) AS recebido
 FROM cobranca c
 LEFT JOIN (SELECT b.id, SUM(s.quantidade*s.valor_unitario) AS bruto,
   SUM(fn_valor_item_liquido(s.quantidade,s.valor_unitario,b.desconto_pct)) AS liquido
   FROM cobranca b JOIN atendimento_servico s ON s.atendimento_id=b.atendimento_id GROUP BY b.id) it ON it.id=c.id
 LEFT JOIN (SELECT pg.cobranca_id,SUM(CASE WHEN es.id IS NULL THEN pg.valor ELSE 0 END) AS recebido
   FROM pagamento pg LEFT JOIN estorno es ON es.pagamento_id=pg.id GROUP BY pg.cobranca_id) p ON p.cobranca_id=c.id
) x;

CREATE VIEW vw_faturamento_categoria AS
SELECT DATE_FORMAT(c.emitida_em,'%Y-%m') AS mes,cat.id AS categoria_id,cat.nome AS categoria,
       SUM(fn_valor_item_liquido(s.quantidade,s.valor_unitario,c.desconto_pct)) AS faturamento,
       SUM(s.quantidade) AS quantidade
FROM cobranca c JOIN atendimento_servico s ON s.atendimento_id=c.atendimento_id
JOIN servico se ON se.id=s.servico_id JOIN categoria_servico cat ON cat.id=se.categoria_id
WHERE c.cancelada=0 GROUP BY DATE_FORMAT(c.emitida_em,'%Y-%m'),cat.id,cat.nome;

-- Considera apenas a última aplicação de cada produto em cada animal.
CREATE VIEW vw_vacinacao_pendente AS
SELECT va.id,a.animal_id,n.nome AS animal,r.nome AS responsavel,v.nome AS vacina,
       va.proxima_dose,DATEDIFF(va.proxima_dose,CURRENT_DATE) AS dias,
       CASE WHEN va.proxima_dose<CURRENT_DATE THEN 'VENCIDA' ELSE 'PROXIMA' END AS situacao
FROM vacinacao va JOIN atendimento a ON a.id=va.atendimento_id
JOIN animal n ON n.id=a.animal_id JOIN responsavel r ON r.id=n.responsavel_id
JOIN vacina_lote l ON l.id=va.lote_id JOIN vacina v ON v.id=l.vacina_id
WHERE n.ativo=1 AND va.proxima_dose<=DATE_ADD(CURRENT_DATE,INTERVAL 30 DAY)
 AND NOT EXISTS (SELECT 1 FROM vacinacao vb JOIN atendimento ab ON ab.id=vb.atendimento_id
   JOIN vacina_lote lb ON lb.id=vb.lote_id
   WHERE ab.animal_id=a.animal_id AND lb.vacina_id=l.vacina_id
     AND (vb.aplicada_em>va.aplicada_em OR (vb.aplicada_em=va.aplicada_em AND vb.id>va.id)));

DELIMITER $$
CREATE PROCEDURE sp_validar_agenda(IN p_id INT,IN p_animal INT,IN p_vet INT,IN p_inicio DATETIME,IN p_fim DATETIME)
SQL SECURITY DEFINER
BEGIN
 IF NOT EXISTS(SELECT 1 FROM animal n JOIN responsavel r ON r.id=n.responsavel_id WHERE n.id=p_animal AND n.ativo=1 AND r.ativo=1) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Animal e responsável precisam estar ativos'; END IF;
 IF NOT EXISTS(SELECT 1 FROM veterinario WHERE id=p_vet AND ativo=1) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Veterinário inativo ou inexistente'; END IF;
 IF DATE(p_inicio)<>DATE(p_fim) OR NOT EXISTS(SELECT 1 FROM disponibilidade WHERE veterinario_id=p_vet
   AND dia_semana=WEEKDAY(p_inicio) AND TIME(p_inicio)>=inicio AND TIME(p_fim)<=fim) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Horário fora da disponibilidade'; END IF;
 IF EXISTS(SELECT 1 FROM atendimento WHERE id<>p_id AND status<>'CANCELADO'
   AND (veterinario_id=p_vet OR animal_id=p_animal) AND inicio<p_fim AND fim>p_inicio) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Conflito de horário do veterinário ou animal'; END IF;
END$$

-- Os procedimentos de agenda são a porta de escrita dos perfis operacionais.
-- O mutex único evita corrida inclusive quando o mesmo animal usa veterinários distintos.
-- É uma linha existente de catálogo, bloqueada somente durante a transação curta.
CREATE PROCEDURE sp_agendar(IN p_animal INT,IN p_vet INT,IN p_inicio DATETIME,IN p_fim DATETIME,IN p_motivo VARCHAR(200))
SQL SECURITY DEFINER
BEGIN
 DECLARE v_lock INT;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 START TRANSACTION;
 SELECT id INTO v_lock FROM especie WHERE id=1 FOR UPDATE;
 INSERT INTO atendimento(animal_id,veterinario_id,inicio,fim,motivo) VALUES(p_animal,p_vet,p_inicio,p_fim,p_motivo);
 SET @vetdata_novo_id=LAST_INSERT_ID();
 COMMIT;
 SELECT @vetdata_novo_id AS id;
END$$

CREATE PROCEDURE sp_remarcar(IN p_id INT,IN p_inicio DATETIME,IN p_fim DATETIME)
SQL SECURITY DEFINER
BEGIN
 DECLARE v_lock INT;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 START TRANSACTION;
 SELECT id INTO v_lock FROM especie WHERE id=1 FOR UPDATE;
 IF NOT EXISTS(SELECT 1 FROM atendimento WHERE id=p_id AND status IN ('AGENDADO','CONFIRMADO')) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Somente agendamentos abertos podem ser remarcados'; END IF;
 UPDATE atendimento SET inicio=p_inicio,fim=p_fim WHERE id=p_id;
 COMMIT;
END$$

CREATE PROCEDURE sp_receber(IN p_cobranca INT,IN p_forma INT,IN p_valor DECIMAL(10,2))
SQL SECURITY DEFINER
BEGIN
 DECLARE v_id INT DEFAULT NULL;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 START TRANSACTION;
 SELECT id INTO v_id FROM cobranca WHERE id=p_cobranca FOR UPDATE;
 IF v_id IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Cobrança inexistente'; END IF;
 INSERT INTO pagamento(cobranca_id,forma_id,valor) VALUES(p_cobranca,p_forma,p_valor);
 COMMIT;
END$$

CREATE PROCEDURE sp_cancelar(IN p_id INT,IN p_motivo VARCHAR(200))
SQL SECURITY DEFINER
BEGIN
 DECLARE v_lock INT;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 START TRANSACTION;
 SELECT id INTO v_lock FROM especie WHERE id=1 FOR UPDATE;
 SELECT id INTO v_lock FROM atendimento WHERE id=p_id FOR UPDATE;
 IF NOT EXISTS(SELECT 1 FROM atendimento WHERE id=p_id AND status IN ('AGENDADO','CONFIRMADO')) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Atendimento já concluído, cancelado ou inexistente'; END IF;
 IF EXISTS(SELECT 1 FROM registro_clinico WHERE atendimento_id=p_id)
 OR EXISTS(SELECT 1 FROM vacinacao WHERE atendimento_id=p_id)
 OR EXISTS(SELECT 1 FROM prescricao WHERE atendimento_id=p_id)
 OR EXISTS(SELECT 1 FROM exame_solicitacao WHERE atendimento_id=p_id) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Atendimento com histórico clínico não pode ser cancelado'; END IF;
 IF EXISTS(SELECT 1 FROM cobranca WHERE atendimento_id=p_id) THEN
   SELECT id INTO v_lock FROM cobranca WHERE atendimento_id=p_id FOR UPDATE;
 END IF;
 INSERT INTO estorno(pagamento_id,motivo)
 SELECT p.id,p_motivo FROM pagamento p JOIN cobranca c ON c.id=p.cobranca_id
 WHERE c.atendimento_id=p_id AND NOT EXISTS(SELECT 1 FROM estorno e WHERE e.pagamento_id=p.id);
 UPDATE cobranca SET cancelada=1 WHERE atendimento_id=p_id;
 INSERT INTO cancelamento(atendimento_id,motivo) VALUES(p_id,p_motivo);
 UPDATE atendimento SET status='CANCELADO' WHERE id=p_id;
 COMMIT;
END$$

CREATE PROCEDURE sp_emitir_cobranca(IN p_atendimento INT,IN p_desconto DECIMAL(5,2),IN p_vencimento DATE)
SQL SECURITY DEFINER
BEGIN
 DECLARE v_lock INT;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 START TRANSACTION;
 SELECT id INTO v_lock FROM atendimento WHERE id=p_atendimento FOR UPDATE;
 INSERT INTO cobranca(atendimento_id,desconto_pct,emitida_em,vencimento)
 VALUES(p_atendimento,p_desconto,CURRENT_DATE,p_vencimento);
 COMMIT;
END$$

CREATE TRIGGER tr_animal_insert BEFORE INSERT ON animal FOR EACH ROW
BEGIN
 IF NOT EXISTS(SELECT 1 FROM responsavel WHERE id=NEW.responsavel_id AND ativo=1) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Responsável ativo obrigatório'; END IF;
 IF NEW.nascimento>CURRENT_DATE THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Nascimento não pode ser futuro'; END IF;
END$$

CREATE TRIGGER tr_animal_update BEFORE UPDATE ON animal FOR EACH ROW
BEGIN
 IF NOT EXISTS(SELECT 1 FROM responsavel WHERE id=NEW.responsavel_id AND ativo=1) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Responsável ativo obrigatório'; END IF;
 IF NEW.nascimento>CURRENT_DATE THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Nascimento não pode ser futuro'; END IF;
END$$

CREATE TRIGGER tr_responsavel_inativar BEFORE UPDATE ON responsavel FOR EACH ROW
BEGIN
 IF NEW.ativo=0 AND EXISTS(SELECT 1 FROM animal WHERE responsavel_id=OLD.id) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Transfira todos os animais antes de inativar o responsável'; END IF;
END$$

CREATE TRIGGER tr_veterinario_inativar BEFORE UPDATE ON veterinario FOR EACH ROW
BEGIN
 IF NEW.ativo=0 AND EXISTS(SELECT 1 FROM atendimento WHERE veterinario_id=OLD.id AND status IN ('AGENDADO','CONFIRMADO')) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Resolva a agenda aberta antes de inativar o veterinário'; END IF;
END$$

CREATE TRIGGER tr_agenda_insert BEFORE INSERT ON atendimento FOR EACH ROW
BEGIN
 CALL sp_validar_agenda(0,NEW.animal_id,NEW.veterinario_id,NEW.inicio,NEW.fim);
 IF NEW.status<>'AGENDADO' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Novo atendimento deve iniciar como AGENDADO'; END IF;
END$$

CREATE TRIGGER tr_agenda_update BEFORE UPDATE ON atendimento FOR EACH ROW
BEGIN
 IF OLD.status IN ('CONCLUIDO','CANCELADO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Agenda encerrada é imutável'; END IF;
 IF NEW.animal_id<>OLD.animal_id OR NEW.veterinario_id<>OLD.veterinario_id THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Animal e veterinário não podem ser trocados; cancele e reagende'; END IF;
 IF NEW.status<>'CANCELADO' THEN CALL sp_validar_agenda(OLD.id,NEW.animal_id,NEW.veterinario_id,NEW.inicio,NEW.fim); END IF;
 IF NEW.status='CONCLUIDO' AND NOT EXISTS(SELECT 1 FROM registro_clinico WHERE atendimento_id=OLD.id) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Registre a evolução clínica antes de concluir'; END IF;
 IF NEW.status='CANCELADO' AND NOT EXISTS(SELECT 1 FROM cancelamento WHERE atendimento_id=OLD.id) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Use sp_cancelar para preservar histórico financeiro'; END IF;
END$$

CREATE TRIGGER tr_registro_insert BEFORE INSERT ON registro_clinico FOR EACH ROW
BEGIN
 IF NOT EXISTS(SELECT 1 FROM atendimento WHERE id=NEW.atendimento_id AND status<>'CANCELADO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Atendimento inexistente ou cancelado'; END IF;
 IF NOT EXISTS(SELECT 1 FROM veterinario WHERE id=NEW.autor_id AND ativo=1) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Autor deve ser veterinário ativo'; END IF;
 IF NEW.retifica_id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM registro_clinico WHERE id=NEW.retifica_id AND atendimento_id=NEW.atendimento_id) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Retificação deve apontar registro do mesmo atendimento'; END IF;
END$$

CREATE TRIGGER tr_exame_coleta BEFORE UPDATE ON exame_solicitacao FOR EACH ROW
BEGIN
 IF NEW.atendimento_id<>OLD.atendimento_id OR NEW.tipo_exame_id<>OLD.tipo_exame_id OR NEW.solicitado_em<>OLD.solicitado_em
 OR OLD.coletado_em IS NOT NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Pedido preservado; coleta só pode ser informada uma vez'; END IF;
END$$

CREATE TRIGGER tr_resultado_insert BEFORE INSERT ON exame_resultado FOR EACH ROW
BEGIN
 IF NOT EXISTS(SELECT 1 FROM exame_solicitacao WHERE id=NEW.solicitacao_id AND coletado_em IS NOT NULL AND coletado_em<=NEW.registrado_em) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Resultado exige solicitação com coleta anterior'; END IF;
 IF NOT EXISTS(SELECT 1 FROM veterinario WHERE id=NEW.autor_id AND ativo=1) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Autor deve ser veterinário ativo'; END IF;
END$$

CREATE TRIGGER tr_vacinacao_insert BEFORE INSERT ON vacinacao FOR EACH ROW
BEGIN
 IF NOT EXISTS(SELECT 1 FROM vacina_lote l JOIN vacina v ON v.id=l.vacina_id
 JOIN atendimento a ON a.id=NEW.atendimento_id JOIN animal n ON n.id=a.animal_id JOIN raca r ON r.id=n.raca_id
 WHERE l.id=NEW.lote_id AND l.validade>=NEW.aplicada_em AND v.especie_id=r.especie_id
 AND a.status<>'CANCELADO' AND DATE(a.inicio)<=NEW.aplicada_em) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Lote inválido, vencido, espécie incompatível ou data anterior ao atendimento'; END IF;
 IF NEW.aplicada_em>CURRENT_DATE THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Aplicação não pode ser futura'; END IF;
 IF NOT EXISTS(SELECT 1 FROM veterinario WHERE id=NEW.profissional_id AND ativo=1) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Aplicador deve ser veterinário ativo'; END IF;
END$$

CREATE TRIGGER tr_exame_solicitacao_insert BEFORE INSERT ON exame_solicitacao FOR EACH ROW
BEGIN
 IF NOT EXISTS(SELECT 1 FROM atendimento WHERE id=NEW.atendimento_id AND status<>'CANCELADO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Atendimento inexistente ou cancelado'; END IF;
END$$

CREATE TRIGGER tr_prescricao_insert BEFORE INSERT ON prescricao FOR EACH ROW
BEGIN
 IF NOT EXISTS(SELECT 1 FROM atendimento WHERE id=NEW.atendimento_id AND status<>'CANCELADO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Atendimento inexistente ou cancelado'; END IF;
END$$

CREATE TRIGGER tr_item_insert BEFORE INSERT ON atendimento_servico FOR EACH ROW
BEGIN
 IF EXISTS(SELECT 1 FROM cobranca WHERE atendimento_id=NEW.atendimento_id) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Itens congelados após emissão da cobrança'; END IF;
 IF NOT EXISTS(SELECT 1 FROM atendimento WHERE id=NEW.atendimento_id AND status<>'CANCELADO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Atendimento cancelado ou inexistente'; END IF;
END$$

CREATE TRIGGER tr_item_update BEFORE UPDATE ON atendimento_servico FOR EACH ROW
BEGIN
 IF EXISTS(SELECT 1 FROM cobranca WHERE atendimento_id=NEW.atendimento_id) OR EXISTS(SELECT 1 FROM cobranca WHERE atendimento_id=OLD.atendimento_id) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Itens congelados após emissão da cobrança'; END IF;
 IF NOT EXISTS(SELECT 1 FROM atendimento WHERE id=NEW.atendimento_id AND status<>'CANCELADO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Atendimento cancelado ou inexistente'; END IF;
END$$

CREATE TRIGGER tr_item_delete BEFORE DELETE ON atendimento_servico FOR EACH ROW
BEGIN
 IF EXISTS(SELECT 1 FROM cobranca WHERE atendimento_id=OLD.atendimento_id) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Itens congelados após emissão da cobrança'; END IF;
 IF NOT EXISTS(SELECT 1 FROM atendimento WHERE id=OLD.atendimento_id AND status<>'CANCELADO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Atendimento cancelado ou inexistente'; END IF;
END$$

CREATE TRIGGER tr_cobranca_insert BEFORE INSERT ON cobranca FOR EACH ROW
BEGIN
 IF NOT EXISTS(SELECT 1 FROM atendimento_servico WHERE atendimento_id=NEW.atendimento_id) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Cobrança exige ao menos um serviço'; END IF;
 IF NOT EXISTS(SELECT 1 FROM atendimento WHERE id=NEW.atendimento_id AND status<>'CANCELADO') THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Não é possível cobrar atendimento cancelado'; END IF;
END$$

CREATE TRIGGER tr_cobranca_update BEFORE UPDATE ON cobranca FOR EACH ROW
BEGIN
 IF NEW.atendimento_id<>OLD.atendimento_id OR NEW.desconto_pct<>OLD.desconto_pct OR NEW.emitida_em<>OLD.emitida_em OR NEW.vencimento<>OLD.vencimento OR OLD.cancelada=1 THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Cobrança emitida é imutável, exceto cancelamento'; END IF;
 IF NEW.cancelada=1 AND EXISTS(SELECT 1 FROM pagamento p LEFT JOIN estorno e ON e.pagamento_id=p.id WHERE p.cobranca_id=OLD.id AND e.id IS NULL) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Estorne os pagamentos antes de cancelar'; END IF;
END$$

CREATE TRIGGER tr_pagamento_insert BEFORE INSERT ON pagamento FOR EACH ROW
BEGIN
 IF NOT EXISTS(SELECT 1 FROM vw_financeiro WHERE id=NEW.cobranca_id AND cancelada=0 AND saldo>=NEW.valor) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Cobrança inexistente, cancelada ou pagamento acima do saldo'; END IF;
END$$

CREATE TRIGGER tr_registro_clinico_update BEFORE UPDATE ON registro_clinico FOR EACH ROW
BEGIN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Histórico imutável; acrescente novo registro ou estorno';
END$$

CREATE TRIGGER tr_registro_clinico_delete BEFORE DELETE ON registro_clinico FOR EACH ROW
BEGIN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Histórico imutável; acrescente novo registro ou estorno';
END$$

CREATE TRIGGER tr_exame_resultado_update BEFORE UPDATE ON exame_resultado FOR EACH ROW
BEGIN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Histórico imutável; acrescente novo registro ou estorno';
END$$

CREATE TRIGGER tr_exame_resultado_delete BEFORE DELETE ON exame_resultado FOR EACH ROW
BEGIN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Histórico imutável; acrescente novo registro ou estorno';
END$$

CREATE TRIGGER tr_vacinacao_update BEFORE UPDATE ON vacinacao FOR EACH ROW
BEGIN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Histórico imutável; acrescente novo registro ou estorno';
END$$

CREATE TRIGGER tr_vacinacao_delete BEFORE DELETE ON vacinacao FOR EACH ROW
BEGIN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Histórico imutável; acrescente novo registro ou estorno';
END$$

CREATE TRIGGER tr_prescricao_update BEFORE UPDATE ON prescricao FOR EACH ROW
BEGIN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Histórico imutável; acrescente novo registro ou estorno';
END$$

CREATE TRIGGER tr_prescricao_delete BEFORE DELETE ON prescricao FOR EACH ROW
BEGIN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Histórico imutável; acrescente novo registro ou estorno';
END$$

CREATE TRIGGER tr_pagamento_update BEFORE UPDATE ON pagamento FOR EACH ROW
BEGIN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Histórico imutável; acrescente novo registro ou estorno';
END$$

CREATE TRIGGER tr_pagamento_delete BEFORE DELETE ON pagamento FOR EACH ROW
BEGIN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Histórico imutável; acrescente novo registro ou estorno';
END$$

CREATE TRIGGER tr_estorno_update BEFORE UPDATE ON estorno FOR EACH ROW
BEGIN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Histórico imutável; acrescente novo registro ou estorno';
END$$

CREATE TRIGGER tr_estorno_delete BEFORE DELETE ON estorno FOR EACH ROW
BEGIN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Histórico imutável; acrescente novo registro ou estorno';
END$$

CREATE TRIGGER tr_cancelamento_update BEFORE UPDATE ON cancelamento FOR EACH ROW
BEGIN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Histórico imutável; acrescente novo registro ou estorno';
END$$

CREATE TRIGGER tr_cancelamento_delete BEFORE DELETE ON cancelamento FOR EACH ROW
BEGIN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Histórico imutável; acrescente novo registro ou estorno';
END$$

CREATE TRIGGER tr_atendimento_delete BEFORE DELETE ON atendimento FOR EACH ROW
BEGIN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Exclusão física não permitida; preserve o histórico';
END$$

CREATE TRIGGER tr_exame_solicitacao_delete BEFORE DELETE ON exame_solicitacao FOR EACH ROW
BEGIN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Exclusão física não permitida; preserve o histórico';
END$$

CREATE TRIGGER tr_cobranca_delete BEFORE DELETE ON cobranca FOR EACH ROW
BEGIN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Exclusão física não permitida; preserve o histórico';
END$$

DELIMITER ;
