-- VETDATA | 16 consultas identificadas; ajustar parâmetros conforme a demonstração.
USE vetdata;
SET @inicio=DATE_SUB(CURRENT_DATE,INTERVAL 90 DAY);
SET @fim=DATE_ADD(CURRENT_DATE,INTERVAL 1 DAY);
SET @animal=1;

-- Q01 | Cadastro: pacientes, raça, espécie e responsável (JOIN de 4 tabelas).
SELECT n.id,n.nome,ra.nome AS raca,e.nome AS especie,r.nome AS responsavel
FROM animal n JOIN raca ra ON ra.id=n.raca_id JOIN especie e ON e.id=ra.especie_id
JOIN responsavel r ON r.id=n.responsavel_id WHERE n.ativo=1 ORDER BY n.nome;

-- Q02 | Agenda diária: intervalo fechado no início e aberto no fim.
SELECT a.inicio,a.fim,n.nome AS animal,r.nome AS responsavel,v.nome AS veterinario,a.status
FROM atendimento a JOIN animal n ON n.id=a.animal_id JOIN responsavel r ON r.id=n.responsavel_id
JOIN veterinario v ON v.id=a.veterinario_id
WHERE a.inicio>=CURRENT_DATE AND a.inicio<DATE_ADD(CURRENT_DATE,INTERVAL 1 DAY)
ORDER BY a.inicio,v.nome;

-- Q03 | GROUP BY/HAVING: responsáveis que possuem dois ou mais animais ativos.
SELECT r.id,r.nome,COUNT(n.id) AS animais
FROM responsavel r JOIN animal n ON n.responsavel_id=r.id AND n.ativo=1
GROUP BY r.id,r.nome HAVING COUNT(n.id)>=2 ORDER BY animais DESC,r.nome;

-- Q04 | Subconsulta correlacionada: animais sem próximo atendimento marcado.
SELECT n.id,n.nome FROM animal n WHERE n.ativo=1 AND NOT EXISTS(
 SELECT 1 FROM atendimento a WHERE a.animal_id=n.id AND a.inicio>=NOW()
 AND a.status IN ('AGENDADO','CONFIRMADO')) ORDER BY n.nome;

-- Q05 | Funções de texto, data e cálculo: resumo cadastral e idade.
SELECT n.id,UPPER(n.nome) AS nome,CONCAT(r.nome,' / paciente ',n.nome) AS etiqueta,
 TIMESTAMPDIFF(YEAR,n.nascimento,CURRENT_DATE) AS idade_anos,
 DATE_FORMAT(n.nascimento,'%d/%m/%Y') AS nascimento
FROM animal n JOIN responsavel r ON r.id=n.responsavel_id;

-- Q06 | Vacinação vencida ou prevista para os próximos 30 dias; só a última dose por produto.
SELECT * FROM vw_vacinacao_pendente ORDER BY proxima_dose,animal;

-- Q07 | Faturamento por período e categoria; competência da emissão, sem canceladas.
-- Arredondamento por item igual ao da cobrança; faturamento não é recebimento.
SELECT cat.nome AS categoria,
 SUM(fn_valor_item_liquido(i.quantidade,i.valor_unitario,c.desconto_pct)) AS faturamento
FROM cobranca c JOIN atendimento_servico i ON i.atendimento_id=c.atendimento_id
JOIN servico s ON s.id=i.servico_id JOIN categoria_servico cat ON cat.id=s.categoria_id
WHERE c.cancelada=0 AND c.emitida_em>=@inicio AND c.emitida_em<@fim
GROUP BY cat.id,cat.nome ORDER BY faturamento DESC;

-- Q08 | Pendência operacional: pedidos de exame ainda sem resultado.
SELECT x.id,n.nome AS animal,t.nome AS exame,x.solicitado_em,
 CASE WHEN x.coletado_em IS NULL THEN 'Aguardando coleta' ELSE 'Aguardando resultado' END AS etapa
FROM exame_solicitacao x JOIN atendimento a ON a.id=x.atendimento_id
JOIN animal n ON n.id=a.animal_id JOIN tipo_exame t ON t.id=x.tipo_exame_id
WHERE NOT EXISTS(SELECT 1 FROM exame_resultado z WHERE z.solicitacao_id=x.id)
ORDER BY x.solicitado_em;

-- Q09 | Cobranças abertas; quitação é calculada a partir de recebimentos e estornos.
SELECT f.id,n.nome AS animal,r.nome AS responsavel,f.total_liquido,f.recebido,f.saldo,f.vencimento,f.situacao
FROM vw_financeiro f JOIN atendimento a ON a.id=f.atendimento_id
JOIN animal n ON n.id=a.animal_id JOIN responsavel r ON r.id=n.responsavel_id
WHERE f.saldo>0 ORDER BY f.vencimento;

-- Q10 | Histórico longitudinal do animal: cada evolução, incluindo as retificações.
SELECT a.inicio AS atendimento_em,c.criado_em,c.id,c.retifica_id,v.nome AS autor,
 c.anamnese,c.diagnostico,c.peso_kg
FROM atendimento a JOIN registro_clinico c ON c.atendimento_id=a.id
JOIN veterinario v ON v.id=c.autor_id WHERE a.animal_id=@animal
ORDER BY a.inicio,c.criado_em,c.id;

-- Q11 | Auditoria: nenhum par de intervalos sobrepostos deve ser retornado.
SELECT a.id AS primeiro,b.id AS segundo,a.inicio,b.inicio
FROM atendimento a JOIN atendimento b ON a.id<b.id
 AND (a.veterinario_id=b.veterinario_id OR a.animal_id=b.animal_id)
 AND a.inicio<b.fim AND a.fim>b.inicio
WHERE a.status<>'CANCELADO' AND b.status<>'CANCELADO';

-- Q12 | Análise escolhida: participação por categoria e ranking no mês.
SELECT mes,categoria,faturamento,
 ROUND(100*faturamento/NULLIF(SUM(faturamento) OVER(PARTITION BY mes),0),2) AS participacao_pct,
 DENSE_RANK() OVER(PARTITION BY mes ORDER BY faturamento DESC) AS posicao
FROM vw_faturamento_categoria ORDER BY mes DESC,posicao,categoria;

-- Q13 | Movimentação de caixa: recebimentos na data e estornos na data efetiva.
SELECT DATE(evento_em) AS dia,SUM(valor) AS caixa_liquido FROM (
 SELECT pago_em AS evento_em,valor FROM pagamento
 UNION ALL SELECT e.estornado_em,-p.valor FROM estorno e JOIN pagamento p ON p.id=e.pagamento_id
) movimentos WHERE evento_em>=@inicio AND evento_em<@fim GROUP BY DATE(evento_em) ORDER BY dia;

-- Q14 | Atendimentos por profissional e situação.
SELECT v.nome,a.status,COUNT(*) AS quantidade FROM atendimento a
JOIN veterinario v ON v.id=a.veterinario_id GROUP BY v.id,v.nome,a.status ORDER BY v.nome,a.status;

-- Q15 | Último resultado de cada exame, sem apagar os laudos anteriores.
SELECT x.id,t.nome AS exame,z.resultado,z.registrado_em
FROM exame_solicitacao x JOIN tipo_exame t ON t.id=x.tipo_exame_id
JOIN exame_resultado z ON z.solicitacao_id=x.id
WHERE NOT EXISTS(SELECT 1 FROM exame_resultado z2 WHERE z2.solicitacao_id=x.id
 AND (z2.registrado_em>z.registrado_em OR (z2.registrado_em=z.registrado_em AND z2.id>z.id))) ORDER BY x.id;

-- Q16 | Conciliação: a soma do faturamento das categorias deve igualar o total de cobranças.
SELECT (SELECT COALESCE(SUM(faturamento),0) FROM vw_faturamento_categoria) AS por_categoria,
 (SELECT COALESCE(SUM(total_liquido),0) FROM vw_financeiro) AS por_cobranca;
