-- Projeto Pratico Final - Plataforma de Gestao de Eventos e Ingressos
-- DDL
CREATE DATABASE IF NOT EXISTS plataforma_eventos;
USE plataforma_eventos;

-- Limpeza preventiva para recriar o projeto do zero:
-- DROP TABLE IF EXISTS log_alteracao_preco;
-- DROP TABLE IF EXISTS pagamento;
-- DROP TABLE IF EXISTS item_pedido;
-- DROP TABLE IF EXISTS pedido;
-- DROP TABLE IF EXISTS participante;
-- DROP TABLE IF EXISTS lote;
-- DROP TABLE IF EXISTS evento;
-- DROP TABLE IF EXISTS local_evento;
-- DROP TABLE IF EXISTS cidade;
-- DROP TABLE IF EXISTS organizador;

CREATE TABLE organizador (
    id_organizador INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    tipo VARCHAR(20) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    telefone VARCHAR(20),
    CONSTRAINT chk_organizador_tipo CHECK (tipo IN ('Pessoa Fisica', 'Pessoa Juridica'))
);

CREATE TABLE cidade (
    id_cidade INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(80) NOT NULL,
    estado CHAR(2) NOT NULL,
    CONSTRAINT uq_cidade_nome_estado UNIQUE (nome, estado)
);

CREATE TABLE local_evento (
    id_local INT AUTO_INCREMENT PRIMARY KEY,
    id_cidade INT NOT NULL,
    nome VARCHAR(120) NOT NULL,
    endereco VARCHAR(180) NOT NULL,
    capacidade_maxima INT NOT NULL,
    CONSTRAINT fk_local_cidade FOREIGN KEY (id_cidade) REFERENCES cidade(id_cidade),
    CONSTRAINT chk_local_capacidade CHECK (capacidade_maxima > 0)
);

CREATE TABLE evento (
    id_evento INT AUTO_INCREMENT PRIMARY KEY,
    id_organizador INT NOT NULL,
    id_local INT NOT NULL,
    titulo VARCHAR(150) NOT NULL,
    descricao VARCHAR(500),
    categoria VARCHAR(40) NOT NULL,
    data_inicio DATETIME NOT NULL,
    data_fim DATETIME NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Agendado',
    CONSTRAINT fk_evento_organizador FOREIGN KEY (id_organizador) REFERENCES organizador(id_organizador),
    CONSTRAINT fk_evento_local FOREIGN KEY (id_local) REFERENCES local_evento(id_local),
    CONSTRAINT chk_evento_datas CHECK (data_fim > data_inicio),
    CONSTRAINT chk_evento_status CHECK (status IN ('Agendado', 'Em Andamento', 'Encerrado', 'Cancelado'))
);

CREATE TABLE lote (
    id_lote INT AUTO_INCREMENT PRIMARY KEY,
    id_evento INT NOT NULL,
    nome VARCHAR(80) NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,
    qtd_total INT NOT NULL,
    qtd_disponivel INT NOT NULL,
    inicio_venda DATETIME NOT NULL,
    fim_venda DATETIME NOT NULL,
    CONSTRAINT fk_lote_evento FOREIGN KEY (id_evento) REFERENCES evento(id_evento),
    CONSTRAINT chk_lote_preco CHECK (preco_unitario >= 0),
    CONSTRAINT chk_lote_quantidades CHECK (qtd_total > 0 AND qtd_disponivel >= 0 AND qtd_disponivel <= qtd_total),
    CONSTRAINT chk_lote_periodo CHECK (fim_venda > inicio_venda)
);

CREATE TABLE participante (
    id_participante INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    cpf CHAR(11) NOT NULL UNIQUE,
    email VARCHAR(120) NOT NULL UNIQUE,
    telefone VARCHAR(20)
);

CREATE TABLE pedido (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_participante INT NOT NULL,
    data_pedido DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) NOT NULL DEFAULT 'Pendente',
    valor_total DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    taxa_servico DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    CONSTRAINT fk_pedido_participante FOREIGN KEY (id_participante) REFERENCES participante(id_participante),
    CONSTRAINT chk_pedido_status CHECK (status IN ('Pendente', 'Pago', 'Cancelado', 'Estornado')),
    CONSTRAINT chk_pedido_valores CHECK (valor_total >= 0 AND taxa_servico >= 0)
);

CREATE TABLE item_pedido (
    id_item INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    id_lote INT NOT NULL,
    quantidade INT NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_item_pedido FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido),
    CONSTRAINT fk_item_lote FOREIGN KEY (id_lote) REFERENCES lote(id_lote),
    CONSTRAINT chk_item_quantidade CHECK (quantidade > 0),
    CONSTRAINT chk_item_preco CHECK (preco_unitario >= 0)
);

CREATE TABLE pagamento (
    id_pagamento INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL UNIQUE,
    metodo VARCHAR(30) NOT NULL,
    data_confirmacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    valor_liquidado DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_pagamento_pedido FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido),
    CONSTRAINT chk_pagamento_metodo CHECK (metodo IN ('PIX', 'Cartao de Credito', 'Boleto')),
    CONSTRAINT chk_pagamento_valor CHECK (valor_liquidado >= 0)
);

CREATE TABLE log_alteracao_preco (
    id_log INT AUTO_INCREMENT PRIMARY KEY,
    id_lote INT NOT NULL,
    usuario VARCHAR(100) NOT NULL,
    data_alteracao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    preco_antigo DECIMAL(10,2) NOT NULL,
    preco_novo DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_log_lote FOREIGN KEY (id_lote) REFERENCES lote(id_lote)
);

-- Indices adicionais.
CREATE INDEX idx_evento_data_status ON evento (data_inicio, status);
CREATE INDEX idx_pedido_data_status ON pedido (data_pedido, status);

-- DML
INSERT INTO organizador (nome, tipo, email, telefone) VALUES
('Cultura em Cena', 'Pessoa Juridica', 'contato@culturaemcena.com', '1130001001'),
('Instituto Saber', 'Pessoa Juridica', 'eventos@institutosaber.org', '1130001002'),
('Marina Costa', 'Pessoa Fisica', 'marina.organiza@email.com', '11990001003'),
('Esporte e Movimento', 'Pessoa Juridica', 'contato@esportemovimento.com', '1130001004'),
('Rafael Lima', 'Pessoa Fisica', 'rafael.eventos@email.com', '11990001005');

INSERT INTO cidade (nome, estado) VALUES
('Sao Paulo', 'SP'),
('Mogi das Cruzes', 'SP'),
('Guarulhos', 'SP');

INSERT INTO local_evento (id_cidade, nome, endereco, capacidade_maxima) VALUES
(1, 'Teatro Municipal', 'Rua das Flores, 100', 500),
(2, 'Auditorio Central', 'Av. Brasil, 250', 300),
(1, 'Centro Cultural', 'Rua do Lago, 45', 400),
(3, 'Arena Esportiva', 'Av. dos Esportes, 900', 800),
(2, 'Espaco Inovacao', 'Rua Tecnologia, 70', 200);

INSERT INTO evento (id_organizador, id_local, titulo, descricao, categoria, data_inicio, data_fim, status) VALUES
(1,1,'Festival de Musica 2027','Apresentacoes de bandas independentes','Show','2027-03-10 18:00:00','2027-03-10 23:00:00','Agendado'),
(2,2,'Workshop de Banco de Dados','Oficina pratica de modelagem e SQL','Workshop','2027-03-15 09:00:00','2027-03-15 17:00:00','Agendado'),
(3,3,'Mostra de Cinema','Exibicao de curtas-metragens','Cultura','2027-04-02 14:00:00','2027-04-02 21:00:00','Agendado'),
(4,4,'Corrida pela Saude','Evento esportivo aberto ao publico','Esporte','2027-04-18 07:00:00','2027-04-18 12:00:00','Agendado'),
(5,5,'Palestra sobre Carreiras','Conversa sobre mercado de tecnologia','Palestra','2027-05-05 19:00:00','2027-05-05 21:00:00','Agendado'),
(1,1,'Noite de Jazz','Show musical ao vivo','Show','2027-05-20 20:00:00','2027-05-20 23:00:00','Agendado'),
(2,2,'Semana Academica ADS','Palestras e atividades academicas','Academico','2027-06-01 08:00:00','2027-06-03 22:00:00','Agendado'),
(3,3,'Feira de Artes','Exposicao de artistas locais','Cultura','2027-06-12 10:00:00','2027-06-12 18:00:00','Agendado'),
(4,4,'Torneio de Futsal','Competicao amadora','Esporte','2027-07-04 08:00:00','2027-07-04 18:00:00','Agendado'),
(5,5,'Encontro de Desenvolvedores','Networking e palestras','Tecnologia','2027-07-22 13:00:00','2027-07-22 20:00:00','Agendado'),
(1,1,'Encontro Comunitario Gratuito','Atividade aberta sem venda de ingressos','Cultura','2027-08-01 09:00:00','2027-08-01 12:00:00','Agendado');

INSERT INTO lote (id_evento, nome, preco_unitario, qtd_total, qtd_disponivel, inicio_venda, fim_venda) VALUES
(1,'1 Lote',80.00,200,198,'2026-11-01 00:00:00','2027-03-09 23:59:59'),
(2,'Ingresso Integral',120.00,120,119,'2026-11-01 00:00:00','2027-03-14 23:59:59'),
(3,'Entrada',35.00,150,149,'2026-11-01 00:00:00','2027-04-01 23:59:59'),
(4,'Participacao',25.00,300,299,'2026-11-01 00:00:00','2027-04-17 23:59:59'),
(5,'Palestra',50.00,100,99,'2026-11-01 00:00:00','2027-05-04 23:59:59'),
(6,'Pista',100.00,200,198,'2026-11-01 00:00:00','2027-05-19 23:59:59'),
(7,'Estudante',40.00,150,149,'2026-11-01 00:00:00','2027-05-31 23:59:59'),
(8,'Visitante',20.00,150,149,'2026-11-01 00:00:00','2027-06-11 23:59:59'),
(9,'Torcedor',30.00,400,399,'2026-11-01 00:00:00','2027-07-03 23:59:59'),
(10,'Participante',60.00,100,99,'2026-11-01 00:00:00','2027-07-21 23:59:59');

INSERT INTO participante (nome, cpf, email, telefone) VALUES
('Ana Souza','53630878842','ana.souza@gmail.com','11987451201'),
('Bruno Lima','59023098060','bruno.lima@gmail.com','11991234502'),
('Carla Santos','24247890845','carla.santos@gmail.com','11976543203'),
('Diego Alves','25287442208','diego.alves@gmail.com','11982349804'),
('Elisa Rocha','46392268052','elisa.rocha@gmail.com','11994567105'),
('Felipe Martins','23423854605','felipe.martins@gmail.com','11965438906'),
('Giovana Melo','32045689090','giovana.melo@gmail.com','11971239007'),
('Henrique Costa','14204829401','henrique.costa@gmail.com','11988776608'),
('Isabela Nunes','38730878811','isabela.nunes@gmail.com','11993451209'),
('Joao Pedro','48822578750','joao.pedro@gmail.com','11969875410'),
('Pedro Lucas','28394012751','pedrolucas@gmail.com','11997483629');

INSERT INTO pedido (id_participante, data_pedido, status, valor_total, taxa_servico) VALUES
(1,'2026-11-02 10:00:00','Pago',176.00,16.00),
(2,'2026-11-03 11:00:00','Pago',132.00,12.00),
(3,'2026-11-04 12:00:00','Pago',38.50,3.50),
(4,'2026-11-05 13:00:00','Pago',27.50,2.50),
(5,'2026-11-06 14:00:00','Pago',55.00,5.00),
(6,'2026-11-07 15:00:00','Pago',220.00,20.00),
(7,'2026-11-08 16:00:00','Pago',44.00,4.00),
(8,'2026-11-09 17:00:00','Pendente',22.00,2.00),
(9,'2026-11-10 18:00:00','Pendente',33.00,3.00),
(10,'2026-11-11 19:00:00','Pendente',66.00,6.00);

INSERT INTO item_pedido (id_pedido, id_lote, quantidade, preco_unitario) VALUES
(1,1,2,80.00),(2,2,1,120.00),(3,3,1,35.00),(4,4,1,25.00),(5,5,1,50.00),
(6,6,2,100.00),(7,7,1,40.00),(8,8,1,20.00),(9,9,1,30.00),(10,10,1,60.00);

INSERT INTO pagamento (id_pedido, metodo, data_confirmacao, valor_liquidado) VALUES
(1,'PIX','2026-11-02 10:05:00',176.00),
(2,'Cartao de Credito','2026-11-03 11:05:00',132.00),
(3,'PIX','2026-11-04 12:05:00',38.50),
(4,'Boleto','2026-11-05 13:05:00',27.50),
(5,'PIX','2026-11-06 14:05:00',55.00),
(6,'Cartao de Credito','2026-11-07 15:05:00',220.00),
(7,'PIX','2026-11-08 16:05:00',44.00);

-- Exemplos solicitados de UPDATE e DELETE.
UPDATE evento SET status = 'Em Andamento' WHERE id_evento = 1;
UPDATE lote SET preco_unitario = 85.00 WHERE id_lote = 1;
DELETE FROM pagamento WHERE id_pagamento = 7;
DELETE FROM item_pedido WHERE id_item = 10;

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
CALL sp_cancelar_pedido(9);               -- ja cancelado
CALL sp_cancelar_pedido(999);             -- pedido inexistente

SELECT * FROM vw_resumo_eventos;
SELECT * FROM vw_vendas_pedidos;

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

-- DTL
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
