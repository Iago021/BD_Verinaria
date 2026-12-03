<?php

return [
    'cadastros' => ['Cadastros', [
        'animais' => ['Animais', ['Nome', 'Espécie', 'Raça', 'Responsável'],
            "SELECT a.nome AS animal, r.especie, r.nome AS raca, t.nome AS responsavel
             FROM animal AS a JOIN raca AS r ON r.id = a.raca_id
             JOIN responsavel AS t ON t.id = a.responsavel_id
             WHERE CONCAT_WS(' ', a.nome, r.especie, r.nome, t.nome) COLLATE utf8mb4_unicode_ci
                   LIKE :busca ESCAPE '!'
             ORDER BY a.nome, a.id"],
        'responsaveis' => ['Responsáveis', ['Nome', 'Situação'],
            "SELECT nome, IF(ativo = 1, 'Ativo', 'Inativo') FROM responsavel ORDER BY nome, id"],
        'racas' => ['Raças', ['Espécie', 'Raça'], 'SELECT especie, nome FROM raca ORDER BY especie, nome'],
        'veterinarios' => ['Veterinários', ['Nome', 'Especialidade', 'CRMV'],
            'SELECT nome, especialidade, crmv FROM veterinario ORDER BY nome, id'],
    ]],
    'agenda' => ['Agenda', [
        'atendimentos' => ['Atendimentos', ['Horário', 'Animal', 'Veterinário', 'Motivo', 'Situação'],
            "SELECT DATE_FORMAT(t.inicio, '%d/%m/%Y %H:%i'), a.nome AS animal, v.nome AS veterinario, t.motivo,
                    CASE t.situacao WHEN 'CONFIRMADO' THEN 'Confirmado'
                         WHEN 'CONCLUIDO' THEN 'Concluído' ELSE 'Cancelado' END AS situacao
             FROM atendimento AS t JOIN animal AS a ON a.id = t.animal_id
             JOIN veterinario AS v ON v.id = t.veterinario_id
             WHERE a.nome COLLATE utf8mb4_unicode_ci LIKE :busca ESCAPE '!'
             ORDER BY t.inicio DESC, t.id DESC"],
        'disponibilidade' => ['Disponibilidade', ['Veterinário', 'Dia', 'Horário'],
            "SELECT v.nome, ELT(d.dia_semana + 1, 'Domingo', 'Segunda', 'Terça', 'Quarta', 'Quinta', 'Sexta', 'Sábado') AS dia,
                    CONCAT(TIME_FORMAT(d.inicio, '%H:%i'), '–', TIME_FORMAT(d.fim, '%H:%i')) AS horario
             FROM disponibilidade AS d JOIN veterinario AS v ON v.id = d.veterinario_id
             ORDER BY v.nome, d.dia_semana, d.inicio"],
    ]],
    'clinico' => ['Clínico', [
        'registros-clinicos' => ['Registros clínicos', ['Animal', 'Data', 'Diagnóstico', 'Procedimento'],
            "SELECT a.nome, DATE_FORMAT(r.criado_em, '%d/%m/%Y'), r.diagnostico, r.procedimento
             FROM registro_clinico AS r JOIN atendimento AS t ON t.id = r.atendimento_id
             JOIN animal AS a ON a.id = t.animal_id ORDER BY r.criado_em DESC, r.id DESC"],
        'exames' => ['Exames', ['Animal', 'Exame', 'Solicitação', 'Resultado'],
            "SELECT a.nome, e.tipo, DATE_FORMAT(e.solicitado_em, '%d/%m/%Y'), e.resultado
             FROM exame AS e JOIN atendimento AS t ON t.id = e.atendimento_id
             JOIN animal AS a ON a.id = t.animal_id ORDER BY e.solicitado_em DESC, e.id DESC"],
        'vacinacoes' => ['Vacinações', ['Animal', 'Vacina', 'Lote', 'Aplicação', 'Próxima dose'],
            "SELECT a.nome, v.produto, v.lote, DATE_FORMAT(v.aplicada_em, '%d/%m/%Y'),
                    DATE_FORMAT(v.proxima_dose, '%d/%m/%Y')
             FROM vacinacao AS v JOIN atendimento AS t ON t.id = v.atendimento_id
             JOIN animal AS a ON a.id = t.animal_id ORDER BY v.aplicada_em DESC, v.id DESC"],
        'prescricoes' => ['Prescrições', ['Animal', 'Medicamento', 'Posologia', 'Dias'],
            'SELECT a.nome, p.medicamento, p.posologia, p.duracao_dias
             FROM prescricao AS p JOIN atendimento AS t ON t.id = p.atendimento_id
             JOIN animal AS a ON a.id = t.animal_id ORDER BY p.id DESC'],
    ]],
    'financeiro' => ['Financeiro', [
        'servicos' => ['Serviços', ['Atendimento', 'Descrição', 'Quantidade', 'Preço unitário'],
            "SELECT atendimento_id, descricao, quantidade, CONCAT('R$ ', FORMAT(preco, 2, 'pt_BR'))
             FROM item_servico ORDER BY atendimento_id, id"],
        'pagamentos' => ['Pagamentos', ['Atendimento', 'Forma', 'Valor', 'Pagamento', 'Estorno'],
            "SELECT atendimento_id, forma, CONCAT('R$ ', FORMAT(valor, 2, 'pt_BR')),
                    DATE_FORMAT(pago_em, '%d/%m/%Y'), DATE_FORMAT(estornado_em, '%d/%m/%Y')
             FROM pagamento ORDER BY pago_em DESC, id DESC"],
    ]],
];
