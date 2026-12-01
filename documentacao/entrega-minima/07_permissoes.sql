-- Opcional: execute como administrador e atribua os papéis às contas existentes.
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
