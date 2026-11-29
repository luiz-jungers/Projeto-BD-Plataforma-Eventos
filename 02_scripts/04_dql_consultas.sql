USE plataforma_eventos;

-- DQL
-- CONSULTA 1: INNER JOIN em quatro tabelas: pedidos, participantes, itens e lotes.
-- Objetivo: Mostrar quais participantes realizaram pedidos, quais eventos estão relacionados a esses pedidos e quais lotes e quantidades foram registrados.
SELECT 
	p.id_pedido, 
	pa.nome AS participante,
	e.titulo AS evento,
	l.nome AS lote, 
    i.quantidade, 
    i.preco_unitario
FROM pedido p
INNER JOIN participante pa ON p.id_participante = pa.id_participante
INNER JOIN item_pedido i ON p.id_pedido = i.id_pedido
INNER JOIN lote l ON i.id_lote = l.id_lote
INNER JOIN evento e ON l.id_evento = e.id_evento
ORDER BY p.id_pedido;

-- CONSULTA 2: LEFT JOIN
-- Objetivo: Identificar quais eventos ainda não possuem lotes de ingressos cadastrados.
SELECT 
	e.id_evento, 
	e.titulo
FROM evento e
LEFT JOIN lote l ON e.id_evento = l.id_evento
WHERE l.id_lote IS NULL;

-- CONSULTA 3: Agregação
-- Objetivo: Mostrar a quantidade de itens de pedidos, o número de ingressos vendidos e o preço médio dos ingressos em cada lote.
SELECT
    l.nome AS lote,
    COUNT(ip.id_item) AS quantidade_itens,
    SUM(ip.quantidade) AS ingressos_vendidos,
    AVG(ip.preco_unitario) AS preco_medio
FROM lote l
INNER JOIN item_pedido ip ON l.id_lote = ip.id_lote
GROUP BY l.id_lote, l.nome
ORDER BY l.nome;

-- CONSULTA 4: Participantes sem pedidos
-- Objetivo: Encontrar participantes que foram cadastrados no sistema, mas ainda não realizaram nenhum pedido.
SELECT 
	pa.id_participante, 
	pa.nome, 
	pa.email
FROM participante pa
LEFT JOIN pedido p ON pa.id_participante = p.id_participante
WHERE p.id_pedido IS NULL;

-- CONSULTA 5: Eventos futuros, ordenados por data, usando a Function de ocupacao.
-- Objetivo: Mostrar os próximos eventos cadastrados, suas datas e o percentual atual de ocupação de cada um.
SELECT 
	e.titulo, 
	e.data_inicio,
	fn_lotacao_percentual_evento(e.id_evento) AS ocupacao_percentual
FROM evento e
WHERE e.data_inicio >= NOW()
ORDER BY e.data_inicio;
