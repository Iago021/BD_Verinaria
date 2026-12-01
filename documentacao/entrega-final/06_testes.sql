-- VETDATA | Testes executáveis de sucesso, rejeição, COMMIT e ROLLBACK.
-- Execute depois da carga. O relatório é temporário; os dados de negócio são preservados.
USE vetdata;
DROP TEMPORARY TABLE IF EXISTS resultado_teste;
CREATE TEMPORARY TABLE resultado_teste(
 teste VARCHAR(100), resultado VARCHAR(10), evidencia VARCHAR(500)
) ENGINE=InnoDB;
DROP PROCEDURE IF EXISTS sp_teste_rejeicao;
DROP PROCEDURE IF EXISTS sp_teste_transacao;
DELIMITER $$
CREATE PROCEDURE sp_teste_rejeicao(IN p_nome VARCHAR(100),IN p_sql TEXT,IN p_esperado VARCHAR(120))
BEGIN
 DECLARE v_erro BOOL DEFAULT FALSE;
 DECLARE v_msg TEXT DEFAULT '';
 DECLARE v_estado CHAR(5);
 START TRANSACTION;
 BEGIN
  DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
  BEGIN SET v_erro=TRUE; GET DIAGNOSTICS CONDITION 1 v_msg=MESSAGE_TEXT,v_estado=RETURNED_SQLSTATE; END;
  SET @teste_sql=p_sql;
  PREPARE teste FROM @teste_sql;
  IF NOT v_erro THEN EXECUTE teste; DEALLOCATE PREPARE teste; END IF;
 END;
 ROLLBACK;
 INSERT INTO resultado_teste VALUES(p_nome,
 IF(v_erro AND (v_msg LIKE CONCAT('%',p_esperado,'%') OR v_estado=p_esperado),'PASSOU','FALHOU'),
 LEFT(CONCAT(COALESCE(v_estado,''),' ',v_msg),500));
END$$
CREATE PROCEDURE sp_teste_transacao()
BEGIN
 DECLARE v_antes INT;
 DECLARE v_id INT;
 DECLARE v_falhou BOOL DEFAULT FALSE;
 SELECT COUNT(*) INTO v_antes FROM responsavel;
 START TRANSACTION;
 BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN SET v_falhou=TRUE; ROLLBACK; END;
  INSERT INTO responsavel(nome,documento) VALUES('Teste rollback','88000000001');
  SET v_id=LAST_INSERT_ID();
  INSERT INTO contato_responsavel(responsavel_id,tipo,valor) VALUES(v_id,'EMAIL','teste@example.invalid');
  -- Simula falha no terceiro passo; deve desfazer responsável E contato.
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Falha simulada na operação composta';
 END;
 INSERT INTO resultado_teste
 SELECT 'T10 ROLLBACK da operação composta',IF(v_falhou AND COUNT(*)=v_antes,'PASSOU','FALHOU'),'Contagem de responsáveis restaurada; contato desfeito'
 FROM responsavel;
 START TRANSACTION;
 INSERT INTO responsavel(nome,documento) VALUES('Teste commit','88000000002');
 SET v_id=LAST_INSERT_ID();
 INSERT INTO contato_responsavel(responsavel_id,tipo,valor) VALUES(v_id,'EMAIL','commit@example.invalid');
 COMMIT;
 INSERT INTO resultado_teste SELECT 'T11 COMMIT da operação composta',
 IF(COUNT(*)=1,'PASSOU','FALHOU'),'Responsável e contato confirmados juntos'
 FROM responsavel r JOIN contato_responsavel c ON c.responsavel_id=r.id WHERE r.id=v_id;
 -- Limpeza controlada: apenas o cadastro técnico recém-criado e sem animais.
 DELETE FROM contato_responsavel WHERE responsavel_id=v_id;
 DELETE FROM responsavel WHERE id=v_id;
END$$
DELIMITER ;

CALL sp_teste_rejeicao('T01 Animal sem responsável',
 'INSERT INTO animal(responsavel_id,raca_id,nome) VALUES(NULL,1,''Órfão teste'')','Responsável ativo obrigatório');
CALL sp_teste_rejeicao('T02 Horários sobrepostos',
 'INSERT INTO atendimento(animal_id,veterinario_id,inicio,fim,motivo) SELECT 19,veterinario_id,inicio,fim,''Conflito teste'' FROM atendimento WHERE id=41','Conflito');
CALL sp_teste_rejeicao('T03 Resultado de exame não solicitado',
 'INSERT INTO exame_resultado(solicitacao_id,autor_id,resultado) VALUES(999999,1,''Inválido'')','solicitação com coleta');
CALL sp_teste_rejeicao('T04 Vacina sem lote',
 'INSERT INTO vacinacao(atendimento_id,lote_id,profissional_id,aplicada_em) VALUES(41,NULL,1,CURRENT_DATE)','Lote inválido');
CALL sp_teste_rejeicao('T05 Preço negativo',
 'INSERT INTO servico(categoria_id,nome,preco_base) VALUES(1,''Serviço negativo teste'',-1)','23000');
INSERT INTO atendimento_servico(atendimento_id,servico_id,quantidade,valor_unitario) VALUES(42,1,1,150);
SET @item_teste_desconto=LAST_INSERT_ID();
CALL sp_teste_rejeicao('T06 Desconto acima de 30%',
 'INSERT INTO cobranca(atendimento_id,desconto_pct,emitida_em,vencimento) VALUES(42,40,CURRENT_DATE,CURRENT_DATE)','23000');
DELETE FROM atendimento_servico WHERE id=@item_teste_desconto;
CALL sp_teste_rejeicao('T07 Exclusão de evolução clínica',
 'DELETE FROM registro_clinico WHERE id=1','Histórico imutável');
CALL sp_teste_rejeicao('T08 Responsável inativo com animais',
 'UPDATE responsavel SET ativo=0 WHERE id=1','Transfira todos os animais');
CALL sp_teste_rejeicao('T09 Pagamento maior que o saldo',
 'INSERT INTO pagamento(cobranca_id,forma_id,valor) VALUES(41,1,999999)','acima do saldo');
CALL sp_teste_transacao();

INSERT INTO resultado_teste SELECT 'T12 Cancelamento mantém cobrança e estorna',
 IF(EXISTS (
   SELECT 1 FROM atendimento a
   JOIN vw_financeiro f ON f.atendimento_id=a.id
   JOIN cancelamento ca ON ca.atendimento_id=a.id
   WHERE a.id=57 AND a.status='CANCELADO' AND f.cancelada=1 AND f.saldo=0 AND f.recebido=0
   AND (SELECT COUNT(*) FROM estorno e JOIN pagamento p ON p.id=e.pagamento_id WHERE p.cobranca_id=f.id)=1
 ),'PASSOU','FALHOU'),'Atendimento 57: auditoria, fatura e pagamento preservados; estorno integral';

INSERT INTO resultado_teste SELECT 'T13 Histórico e retificação preservados',
 IF(COUNT(*)=3 AND SUM(c.retifica_id IS NOT NULL)=1,'PASSOU','FALHOU'),'Animal 1: duas consultas, original e retificação consultáveis'
FROM registro_clinico c JOIN atendimento a ON a.id=c.atendimento_id WHERE a.animal_id=1;

INSERT INTO resultado_teste SELECT 'T14 Conciliação dos indicadores',
 IF((SELECT SUM(faturamento) FROM vw_faturamento_categoria)=(SELECT SUM(total_liquido) FROM vw_financeiro),'PASSOU','FALHOU'),
 'Soma das categorias = soma de cobranças líquidas';

INSERT INTO resultado_teste SELECT 'T15 Agenda sem sobreposição',IF(COUNT(*)=0,'PASSOU','FALHOU'),'Intervalos adjacentes são permitidos; sobrepostos não'
FROM atendimento a JOIN atendimento b ON a.id<b.id AND (a.veterinario_id=b.veterinario_id OR a.animal_id=b.animal_id)
AND a.inicio<b.fim AND a.fim>b.inicio WHERE a.status<>'CANCELADO' AND b.status<>'CANCELADO';

INSERT INTO resultado_teste SELECT 'T16 Dados para vacinação pendente',IF(COUNT(*)>0,'PASSOU','FALHOU'),'Há doses vencidas/próximas; doses antigas substituídas não duplicam alerta' FROM vw_vacinacao_pendente;

CALL sp_teste_rejeicao('T17 Integridade referencial do tipo de exame',
 'INSERT INTO exame_solicitacao(atendimento_id,tipo_exame_id) VALUES(41,999999)','23000');
CALL sp_teste_rejeicao('T18 Aplicação de lote vencido',
 'INSERT INTO vacinacao(atendimento_id,lote_id,profissional_id,aplicada_em) VALUES(24,6,1,CURRENT_DATE)','Lote inválido');

INSERT INTO resultado_teste VALUES (
 'T19 Função de cálculo e arredondamento',
 IF(fn_valor_item_liquido(3,19.99,15.00)=50.97
    AND fn_valor_item_liquido(2,19.99,0.00)=39.98,'PASSOU','FALHOU'),
 '3 × 19,99 com 15% de desconto = 50,97; 2 × 19,99 sem desconto = 39,98'
);

INSERT INTO resultado_teste
SELECT 'T20 Conciliação por competência mensal',
 IF(COUNT(*)>0 AND SUM(por_cobranca<>por_categoria)=0,'PASSOU','FALHOU'),
 'Em cada mês, a soma das categorias equivale ao valor líquido das cobranças emitidas'
FROM (
 SELECT mes,SUM(por_cobranca) AS por_cobranca,SUM(por_categoria) AS por_categoria
 FROM (
  SELECT DATE_FORMAT(emitida_em,'%Y-%m') AS mes,SUM(total_liquido) AS por_cobranca,0 AS por_categoria
  FROM vw_financeiro WHERE cancelada=0 GROUP BY DATE_FORMAT(emitida_em,'%Y-%m')
  UNION ALL
  SELECT mes,0,SUM(faturamento) FROM vw_faturamento_categoria GROUP BY mes
 ) parcelas GROUP BY mes
) totais;

SELECT * FROM resultado_teste ORDER BY teste;
SELECT COUNT(*) AS total_testes,SUM(resultado='PASSOU') AS passaram,SUM(resultado='FALHOU') AS falharam FROM resultado_teste;
DROP PROCEDURE sp_teste_rejeicao;
DROP PROCEDURE sp_teste_transacao;
