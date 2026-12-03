USE plataforma_eventos;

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
