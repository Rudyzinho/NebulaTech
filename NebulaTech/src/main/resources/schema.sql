CREATE TABLE IF NOT EXISTS usuario (
    id SERIAL PRIMARY KEY,
    nome VARCHAR NOT NULL,
    sobrenome VARCHAR,
    endereco VARCHAR NOT NULL,
    email VARCHAR UNIQUE NOT NULL,
    login VARCHAR UNIQUE,
    senha VARCHAR NOT NULL,
    telefone VARCHAR,
    administrador BOOLEAN NOT NULL DEFAULT false
);

CREATE TABLE IF NOT EXISTS categoria (
    id SERIAL PRIMARY KEY,
    descricao VARCHAR NOT NULL
);

CREATE TABLE IF NOT EXISTS produto (
    id SERIAL PRIMARY KEY,
    descricao VARCHAR NOT NULL,
    resumo TEXT,
    especificacoes TEXT,
    preco NUMERIC(10,2) NOT NULL,
    foto VARCHAR,
    icone VARCHAR,
    quantidade INTEGER NOT NULL,
    categoria_id INTEGER REFERENCES categoria(id),
    ativo BOOLEAN NOT NULL DEFAULT true
);

ALTER TABLE produto
ADD COLUMN IF NOT EXISTS ativo BOOLEAN NOT NULL DEFAULT true;

CREATE TABLE IF NOT EXISTS produto_imagem (
    id SERIAL PRIMARY KEY,
    produto_id INTEGER NOT NULL REFERENCES produto(id) ON DELETE CASCADE,
    url VARCHAR NOT NULL,
    ordem INTEGER NOT NULL DEFAULT 1,
    posicao_x INTEGER NOT NULL DEFAULT 50,
    posicao_y INTEGER NOT NULL DEFAULT 50,
    zoom INTEGER NOT NULL DEFAULT 100
);

ALTER TABLE produto_imagem
ADD COLUMN IF NOT EXISTS posicao_x INTEGER NOT NULL DEFAULT 50;

ALTER TABLE produto_imagem
ADD COLUMN IF NOT EXISTS posicao_y INTEGER NOT NULL DEFAULT 50;

ALTER TABLE produto_imagem
ADD COLUMN IF NOT EXISTS zoom INTEGER NOT NULL DEFAULT 100;

CREATE TABLE IF NOT EXISTS venda (
    id SERIAL PRIMARY KEY,
    data_hora TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    usuario_id INTEGER REFERENCES usuario(id),
    status VARCHAR(20) NOT NULL DEFAULT 'PENDENTE',
    pix_token VARCHAR(80)
);

ALTER TABLE venda
ADD COLUMN IF NOT EXISTS status VARCHAR(20) NOT NULL DEFAULT 'PENDENTE';

ALTER TABLE venda
ADD COLUMN IF NOT EXISTS pix_token VARCHAR(80);

CREATE TABLE IF NOT EXISTS venda_produto (
    id SERIAL PRIMARY KEY,
    venda_id INTEGER REFERENCES venda(id),
    produto_id INTEGER REFERENCES produto(id) ON DELETE SET NULL,
    produto_descricao VARCHAR NOT NULL,
    produto_resumo TEXT,
    produto_categoria VARCHAR,
    produto_especificacoes TEXT,
    produto_imagem_url VARCHAR,
    produto_estoque_snapshot INTEGER,
    produto_snapshot_html TEXT,
    preco NUMERIC(10,2) NOT NULL,
    quantidade INTEGER NOT NULL
);

ALTER TABLE venda_produto
ADD COLUMN IF NOT EXISTS produto_descricao VARCHAR;

ALTER TABLE venda_produto
ADD COLUMN IF NOT EXISTS produto_resumo TEXT;

ALTER TABLE venda_produto
ADD COLUMN IF NOT EXISTS produto_categoria VARCHAR;

ALTER TABLE venda_produto
ADD COLUMN IF NOT EXISTS produto_especificacoes TEXT;

ALTER TABLE venda_produto
ALTER COLUMN produto_id DROP NOT NULL;

ALTER TABLE venda_produto
ADD COLUMN IF NOT EXISTS produto_snapshot_html TEXT;

ALTER TABLE venda_produto
ADD COLUMN IF NOT EXISTS produto_imagem_url VARCHAR;

ALTER TABLE venda_produto
ADD COLUMN IF NOT EXISTS produto_estoque_snapshot INTEGER;

CREATE TABLE IF NOT EXISTS venda_status_historico (
    id SERIAL PRIMARY KEY,
    venda_id INTEGER NOT NULL REFERENCES venda(id) ON DELETE CASCADE,
    status_anterior VARCHAR(20),
    status_novo VARCHAR(20) NOT NULL,
    data_hora TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    observacao TEXT
);

INSERT INTO categoria (descricao)
SELECT 'Placa de Video'
WHERE NOT EXISTS (SELECT 1 FROM categoria WHERE descricao = 'Placa de Video');

INSERT INTO categoria (descricao)
SELECT 'Processador'
WHERE NOT EXISTS (SELECT 1 FROM categoria WHERE descricao = 'Processador');

INSERT INTO categoria (descricao)
SELECT 'Armazenamento'
WHERE NOT EXISTS (SELECT 1 FROM categoria WHERE descricao = 'Armazenamento');

INSERT INTO categoria (descricao)
SELECT 'Memoria'
WHERE NOT EXISTS (SELECT 1 FROM categoria WHERE descricao = 'Memoria');

INSERT INTO categoria (descricao)
SELECT 'Periferico'
WHERE NOT EXISTS (SELECT 1 FROM categoria WHERE descricao = 'Periferico');

INSERT INTO categoria (descricao)
SELECT 'Monitor'
WHERE NOT EXISTS (SELECT 1 FROM categoria WHERE descricao = 'Monitor');

INSERT INTO usuario (nome, sobrenome, endereco, email, login, senha, telefone, administrador)
SELECT 'Administrador', 'NebulaTech', 'Endereco administrativo', 'admin@nebulatech.com', 'admin', 'admin123', '', true
WHERE NOT EXISTS (SELECT 1 FROM usuario WHERE email = 'admin@nebulatech.com');

INSERT INTO produto (descricao, resumo, especificacoes, preco, foto, icone, quantidade, categoria_id)
SELECT 'Placa de Video Orion X8',
       'Modelo voltado para alto desempenho grafico em jogos e aplicacoes visuais.',
       'Memoria dedicada: 8 GB
Arquitetura avancada para alto desempenho
Ideal para jogos em alta resolucao
Sistema de refrigeracao otimizado',
       2299.90, '', 'GPU', 7, (SELECT id FROM categoria WHERE descricao = 'Placa de Video')
WHERE NOT EXISTS (SELECT 1 FROM produto WHERE descricao = 'Placa de Video Orion X8');

INSERT INTO produto_imagem (produto_id, url, ordem)
SELECT p.id, 'https://images.unsplash.com/photo-1591488320449-011701bb6704?auto=format&fit=crop&w=900&q=80', 1
FROM produto p
WHERE p.descricao = 'Placa de Video Orion X8'
  AND NOT EXISTS (SELECT 1 FROM produto_imagem pi WHERE pi.produto_id = p.id);

INSERT INTO produto (descricao, resumo, especificacoes, preco, foto, icone, quantidade, categoria_id)
SELECT 'Processador Pulse Core Z7',
       'Processador de alto desempenho para multitarefa, produtividade e jogos.',
       'Multiplos nucleos de processamento
Excelente desempenho em multitarefa
Compativel com plataformas modernas
Baixo consumo energetico',
       1599.90, '', 'CPU', 10, (SELECT id FROM categoria WHERE descricao = 'Processador')
WHERE NOT EXISTS (SELECT 1 FROM produto WHERE descricao = 'Processador Pulse Core Z7');

INSERT INTO produto_imagem (produto_id, url, ordem)
SELECT p.id, 'https://images.unsplash.com/photo-1591799264318-7e6ef8ddb7ea?auto=format&fit=crop&w=900&q=80', 1
FROM produto p
WHERE p.descricao = 'Processador Pulse Core Z7'
  AND NOT EXISTS (SELECT 1 FROM produto_imagem pi WHERE pi.produto_id = p.id);

INSERT INTO produto (descricao, resumo, especificacoes, preco, foto, icone, quantidade, categoria_id)
SELECT 'SSD Nebula Drive 1TB',
       'Unidade SSD para inicializacao rapida e carregamento eficiente de arquivos.',
       'Capacidade de 1 TB
Alta velocidade de leitura
Instalacao simples
Ideal para sistema operacional e jogos',
       479.90, '', 'SSD', 18, (SELECT id FROM categoria WHERE descricao = 'Armazenamento')
WHERE NOT EXISTS (SELECT 1 FROM produto WHERE descricao = 'SSD Nebula Drive 1TB');

INSERT INTO produto_imagem (produto_id, url, ordem)
SELECT p.id, 'https://images.unsplash.com/photo-1628557044797-f21a177c37ec?auto=format&fit=crop&w=900&q=80', 1
FROM produto p
WHERE p.descricao = 'SSD Nebula Drive 1TB'
  AND NOT EXISTS (SELECT 1 FROM produto_imagem pi WHERE pi.produto_id = p.id);
