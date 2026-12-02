-- Aula 08 | Demonstra o pagamento parcial na base fictícia.
-- Execute uma vez, depois da instalação e dos testes. O pagamento é gravado.
USE vetdata_minimo;
SET NAMES utf8mb4;

SET @atendimento = 1;
SET @valor_pago = 20.00;

SELECT saldo AS saldo_antes
FROM vw_financeiro
WHERE atendimento_id = @atendimento;

CALL sp_financeiro('PAGAR', @atendimento, NULL, 'PIX', @valor_pago,
                   NULL, NULL, NULL, @novo_saldo, @mensagem);

SELECT @novo_saldo AS novo_saldo, @mensagem AS mensagem;
