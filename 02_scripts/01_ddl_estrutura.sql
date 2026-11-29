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
