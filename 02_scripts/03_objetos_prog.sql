USE plataforma_eventos;
-- Objetos de programacao (Functions, Triggers, Procedures e Views)

-- Limpeza Preventiva
-- DROP TRIGGER IF EXISTS trg_lote_log_preco;
-- DROP TRIGGER IF EXISTS trg_item_pedido_baixa_estoque;
-- DROP TRIGGER IF EXISTS trg_item_pedido_devolve_estoque;
-- DROP PROCEDURE IF EXISTS sp_registrar_pagamento;
-- DROP PROCEDURE IF EXISTS sp_cancelar_pedido;
-- DROP FUNCTION IF EXISTS fn_lotacao_percentual_evento;
-- DROP FUNCTION IF EXISTS fn_total_pedido;

-- Execute o código de uma vez a partir do DELIMITER // até o DELIMITER ; para evitar erros
DELIMITER //
-- FUNCTION 1: percentual de ocupacao do evento
CREATE FUNCTION fn_lotacao_percentual_evento(p_id_evento INT)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
    DECLARE v_percentual DECIMAL(5,2) DEFAULT 0;

    SELECT ROUND(COALESCE(SUM(l.qtd_total - l.qtd_disponivel), 0) / le.capacidade_maxima * 100, 2)
      INTO v_percentual
      FROM evento e
      INNER JOIN local_evento le ON e.id_local = le.id_local
      LEFT JOIN lote l ON e.id_evento = l.id_evento
     WHERE e.id_evento = p_id_evento
     GROUP BY le.capacidade_maxima;

    RETURN v_percentual;
END //

-- FUNCTION 2: total do pedido (itens + taxa de servico)
CREATE FUNCTION fn_total_pedido(p_id_pedido INT)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(10,2);

    SELECT COALESCE(SUM(ip.quantidade * ip.preco_unitario), 0) + p.taxa_servico
      INTO v_total
      FROM pedido p
      LEFT JOIN item_pedido ip ON p.id_pedido = ip.id_pedido
     WHERE p.id_pedido = p_id_pedido
     GROUP BY p.taxa_servico;

    RETURN v_total;
END //

-- TRIGGER 1: registra no log quando o preco do lote muda
CREATE TRIGGER trg_lote_log_preco
AFTER UPDATE ON lote
FOR EACH ROW
BEGIN
    IF OLD.preco_unitario <> NEW.preco_unitario THEN
        INSERT INTO log_alteracao_preco (id_lote, usuario, preco_antigo, preco_novo)
        VALUES (OLD.id_lote, USER(), OLD.preco_unitario, NEW.preco_unitario);
    END IF;
END //

-- TRIGGER 2: baixa o estoque do lote quando um item e inserido
CREATE TRIGGER trg_item_pedido_baixa_estoque
AFTER INSERT ON item_pedido
FOR EACH ROW
BEGIN
    UPDATE lote
       SET qtd_disponivel = qtd_disponivel - NEW.quantidade
     WHERE id_lote = NEW.id_lote;
END //

-- TRIGGER 3: devolve o estoque quando um item é excluido
CREATE TRIGGER trg_item_pedido_devolve_estoque
AFTER DELETE ON item_pedido
FOR EACH ROW
BEGIN
    DECLARE v_status VARCHAR(20);

    SELECT status INTO v_status
      FROM pedido
     WHERE id_pedido = OLD.id_pedido;

    IF v_status NOT IN ('Cancelado', 'Estornado') THEN
        UPDATE lote
           SET qtd_disponivel = qtd_disponivel + OLD.quantidade
         WHERE id_lote = OLD.id_lote;
    END IF;
END //

-- PROCEDURE 1: registra o pagamento de um pedido
CREATE PROCEDURE sp_registrar_pagamento(IN p_id_pedido INT, IN p_metodo VARCHAR(30))
BEGIN
    DECLARE v_status VARCHAR(20);

    SELECT status INTO v_status
      FROM pedido
     WHERE id_pedido = p_id_pedido;

    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Pedido nao encontrado.';
    ELSEIF v_status <> 'Pendente' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Somente pedidos pendentes podem receber pagamento.';
    END IF;

    INSERT INTO pagamento (id_pedido, metodo, valor_liquidado)
    VALUES (p_id_pedido, p_metodo, fn_total_pedido(p_id_pedido));

    UPDATE pedido
       SET status = 'Pago'
     WHERE id_pedido = p_id_pedido;
END //

-- PROCEDURE 2: cancela o pedido e devolve os ingressos ao lote
CREATE PROCEDURE sp_cancelar_pedido(IN p_id_pedido INT)
BEGIN
    DECLARE v_status VARCHAR(20);

    SELECT status INTO v_status
      FROM pedido
     WHERE id_pedido = p_id_pedido;

    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Pedido nao encontrado.';
    ELSEIF v_status IN ('Cancelado', 'Estornado') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Pedido ja esta cancelado ou estornado.';
    END IF;

    UPDATE lote l
      INNER JOIN (SELECT id_lote, SUM(quantidade) AS qtd_devolvida
                    FROM item_pedido
                   WHERE id_pedido = p_id_pedido
                   GROUP BY id_lote) ip ON l.id_lote = ip.id_lote
       SET l.qtd_disponivel = l.qtd_disponivel + ip.qtd_devolvida
     WHERE l.id_lote = ip.id_lote;

    UPDATE pedido
       SET status = 'Cancelado'
     WHERE id_pedido = p_id_pedido;
END //

DELIMITER ;

-- VIEW 1: resumo dos eventos
CREATE OR REPLACE VIEW vw_resumo_eventos AS
SELECT
    e.id_evento,
    e.titulo,
    e.data_inicio,
    e.status,
    le.nome AS local_evento,
    c.nome AS cidade,
    fn_lotacao_percentual_evento(e.id_evento) AS ocupacao_percentual
FROM evento e
INNER JOIN local_evento le ON e.id_local = le.id_local
INNER JOIN cidade c ON le.id_cidade = c.id_cidade;

-- VIEW 2: pedidos com participante e pagamento
CREATE OR REPLACE VIEW vw_vendas_pedidos AS
SELECT
    p.id_pedido,
    pa.nome AS participante,
    p.data_pedido,
    p.status,
    p.valor_total,
    pg.metodo AS metodo_pagamento
FROM pedido p
INNER JOIN participante pa ON p.id_participante = pa.id_participante
LEFT JOIN pagamento pg ON p.id_pedido = pg.id_pedido;

-- Testes:
SELECT fn_lotacao_percentual_evento(1);   -- Resultado esperado: 0.40
SELECT fn_total_pedido(1);                -- Resultado esperado: 176.00

UPDATE lote SET preco_unitario = 90.00 WHERE id_lote = 1;
SELECT * FROM log_alteracao_preco;

CALL sp_registrar_pagamento(8, 'PIX');
CALL sp_cancelar_pedido(9);

-- Testes das validacoes (cada linha abaixo deve retornar erro; rode uma por vez):
CALL sp_registrar_pagamento(1, 'PIX');    -- pedido ja pago
CALL sp_registrar_pagamento(999, 'PIX');  -- pedido inexistente
CALL sp_cancelar_pedido(9);               -- segunda vez, ja cancelado
CALL sp_cancelar_pedido(999);             -- pedido inexistente

SELECT * FROM vw_resumo_eventos;
SELECT * FROM vw_vendas_pedidos;
