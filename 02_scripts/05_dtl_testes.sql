-- DTL
USE plataforma_eventos;

-- TESTE 1
-- Objetivo: Registrar uma compra completa (pedido, item e pagamento) e confirmar tudo de uma vez. Os dados so ficam permanentes depois do COMMIT.
SELECT 'T1 estoque antes' AS etapa, qtd_disponivel FROM lote WHERE id_lote = 3;   -- Resultado esperado: 149

START TRANSACTION;
INSERT INTO pedido (id_participante, status, valor_total, taxa_servico)
VALUES (3, 'Pendente', 38.50, 3.50);
SET @pedido_t1 = LAST_INSERT_ID();
INSERT INTO item_pedido (id_pedido, id_lote, quantidade, preco_unitario)
VALUES (@pedido_t1, 3, 1, 35.00);                  -- o trigger baixa o estoque do lote
CALL sp_registrar_pagamento(@pedido_t1, 'PIX');    -- grava o pagamento e marca o pedido como Pago
COMMIT;

-- Demonstrações
SELECT 'T1 pedido apos COMMIT' AS etapa, id_pedido, status, valor_total FROM pedido WHERE id_pedido = @pedido_t1;   -- Resultado esperado: status Pago, valor_total 38.50
SELECT 'T1 pagamento apos COMMIT' AS etapa, id_pedido, metodo, valor_liquidado FROM pagamento WHERE id_pedido = @pedido_t1;   -- Resultado esperado: PIX, 38.50
SELECT 'T1 estoque depois' AS etapa, qtd_disponivel FROM lote WHERE id_lote = 3;   -- Resultado esperado: 148

-- TESTE 2
-- Objetivo: Desfazer uma compra inteira. O ROLLBACK tambem desfaz a baixa de estoque feita pelo trigger.
SELECT 'T2 estoque antes' AS etapa, qtd_disponivel FROM lote WHERE id_lote = 4;   -- Resultado esperado: 299

START TRANSACTION;
INSERT INTO pedido (id_participante, status, valor_total, taxa_servico)
VALUES (4, 'Pendente', 27.50, 2.50);
SET @pedido_t2 = LAST_INSERT_ID();
INSERT INTO item_pedido (id_pedido, id_lote, quantidade, preco_unitario)
VALUES (@pedido_t2, 4, 1, 25.00);

SELECT 'T2 estoque dentro da transacao' AS etapa, qtd_disponivel FROM lote WHERE id_lote = 4;   -- Resultado esperado: 298
SELECT 'T2 pedido dentro da transacao' AS etapa, COUNT(*) AS qtd FROM pedido WHERE id_pedido = @pedido_t2;   -- Resultado esperado: 1

ROLLBACK;

-- Demonstrações
SELECT 'T2 estoque apos ROLLBACK' AS etapa, qtd_disponivel FROM lote WHERE id_lote = 4;   -- Resultado esperado: 299
SELECT 'T2 pedido apos ROLLBACK' AS etapa, COUNT(*) AS qtd FROM pedido WHERE id_pedido = @pedido_t2;   -- Resultado esperado: 0

-- TESTE 3
-- Objetivo: Desfazer apenas uma parte da transacao. O pedido recebe dois itens, o segundo e desfeito com ROLLBACK TO SAVEPOINT e o restante e confirmado com COMMIT.
SELECT 'T3 estoque antes' AS etapa, qtd_disponivel FROM lote WHERE id_lote = 6;   -- Resultado esperado: 198

START TRANSACTION;
INSERT INTO pedido (id_participante, status, valor_total, taxa_servico)
VALUES (5, 'Pendente', 55.00, 5.00);
SET @pedido_t3 = LAST_INSERT_ID();
INSERT INTO item_pedido (id_pedido, id_lote, quantidade, preco_unitario)
VALUES (@pedido_t3, 5, 1, 50.00);  -- item 1 (permanece)
SAVEPOINT sp_apos_primeiro_item;
INSERT INTO item_pedido (id_pedido, id_lote, quantidade, preco_unitario)
VALUES (@pedido_t3, 6, 1, 100.00);  -- item 2 (sera desfeito)

SELECT 'T3 itens dentro da transacao' AS etapa, COUNT(*) AS qtd FROM item_pedido WHERE id_pedido = @pedido_t3;   -- Resultado esperado: 2
SELECT 'T3 estoque dentro da transacao' AS etapa, qtd_disponivel FROM lote WHERE id_lote = 6;   -- Resultado esperado: 197

ROLLBACK TO SAVEPOINT sp_apos_primeiro_item;       -- desfaz so o item 2; a transacao continua aberta

-- Demonstrações
SELECT 'T3 itens apos rollback parcial' AS etapa, COUNT(*) AS qtd FROM item_pedido WHERE id_pedido = @pedido_t3;   -- Resultado esperado: 1
SELECT 'T3 estoque apos rollback parcial' AS etapa, qtd_disponivel FROM lote WHERE id_lote = 6;   -- Resultado esperado: 198

RELEASE SAVEPOINT sp_apos_primeiro_item; -- remove o savepoint (opcional)

COMMIT; -- confirma o pedido apenas com o item 1

-- Demonstrações
SELECT 'T3 pedido apos COMMIT' AS etapa, id_pedido, status, valor_total FROM pedido WHERE id_pedido = @pedido_t3;   -- Resultado esperado: status Pendente, valor_total 55.00
SELECT 'T3 itens apos COMMIT' AS etapa, id_lote, quantidade FROM item_pedido WHERE id_pedido = @pedido_t3;   -- Resultado esperado: lote 5, quantidade 1

-- TESTE 4
-- Objetivo: Mostrar que, com o autocommit desligado, cada comando fica pendente ate um COMMIT ou ROLLBACK.
SELECT 'T4 status antes' AS etapa, status FROM evento WHERE id_evento = 11;   -- Resultado esperado: Agendado

SET autocommit = 0;
UPDATE evento SET status = 'Cancelado' WHERE id_evento = 11;

SELECT 'T4 status dentro da transacao' AS etapa, status FROM evento WHERE id_evento = 11;   -- Resultado esperado: Cancelado

ROLLBACK;

SET autocommit = 1;  -- volta ao padrao

-- Demonstração
SELECT 'T4 status apos ROLLBACK' AS etapa, status FROM evento WHERE id_evento = 11;   -- Resultado esperado: Agendado
