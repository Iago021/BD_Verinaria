-- VETDATA | 07_permissoes.sql | Opcional: execute como administrador.
-- Perfis para atribuir a contas existentes no servidor de demonstração.
CREATE ROLE IF NOT EXISTS 'vet_operacao';
CREATE ROLE IF NOT EXISTS 'vet_gestao';

GRANT SELECT ON vetdata.* TO 'vet_operacao';
GRANT SELECT ON vetdata.vw_agenda TO 'vet_gestao';
GRANT SELECT ON vetdata.vw_financeiro TO 'vet_gestao';
GRANT SELECT ON vetdata.vw_faturamento_categoria TO 'vet_gestao';
GRANT SELECT ON vetdata.vw_vacinacao_pendente TO 'vet_gestao';
GRANT INSERT,UPDATE ON vetdata.responsavel TO 'vet_operacao';
GRANT INSERT,UPDATE ON vetdata.contato_responsavel TO 'vet_operacao';
GRANT INSERT,UPDATE ON vetdata.animal TO 'vet_operacao';
GRANT INSERT,UPDATE ON vetdata.veterinario TO 'vet_operacao';
GRANT INSERT,UPDATE ON vetdata.veterinario_especialidade TO 'vet_operacao';
GRANT INSERT,UPDATE ON vetdata.disponibilidade TO 'vet_operacao';
GRANT DELETE ON vetdata.contato_responsavel TO 'vet_operacao';
GRANT INSERT ON vetdata.registro_clinico TO 'vet_operacao';
GRANT INSERT ON vetdata.atendimento_servico TO 'vet_operacao';
GRANT INSERT ON vetdata.exame_solicitacao TO 'vet_operacao';
GRANT INSERT ON vetdata.exame_resultado TO 'vet_operacao';
GRANT INSERT ON vetdata.vacinacao TO 'vet_operacao';
GRANT INSERT ON vetdata.prescricao TO 'vet_operacao';
GRANT UPDATE (coletado_em) ON vetdata.exame_solicitacao TO 'vet_operacao';
GRANT UPDATE (status) ON vetdata.atendimento TO 'vet_operacao';
GRANT EXECUTE ON PROCEDURE vetdata.sp_agendar TO 'vet_operacao';
GRANT EXECUTE ON PROCEDURE vetdata.sp_remarcar TO 'vet_operacao';
GRANT EXECUTE ON PROCEDURE vetdata.sp_cancelar TO 'vet_operacao';
GRANT EXECUTE ON PROCEDURE vetdata.sp_receber TO 'vet_operacao';
GRANT EXECUTE ON PROCEDURE vetdata.sp_emitir_cobranca TO 'vet_operacao';
SHOW GRANTS FOR 'vet_operacao';
SHOW GRANTS FOR 'vet_gestao';
