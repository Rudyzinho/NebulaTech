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

UPDATE venda_produto vp
SET produto_descricao = COALESCE(vp.produto_descricao, p.descricao),
    produto_resumo = COALESCE(vp.produto_resumo, p.resumo),
    produto_categoria = COALESCE(vp.produto_categoria, c.descricao),
    produto_especificacoes = COALESCE(vp.produto_especificacoes, p.especificacoes)
FROM produto p
LEFT JOIN categoria c ON c.id = p.categoria_id
WHERE p.id = vp.produto_id;

ALTER TABLE venda_produto
ALTER COLUMN produto_descricao SET NOT NULL;

ALTER TABLE venda_produto
DROP CONSTRAINT IF EXISTS venda_produto_pkey;

ALTER TABLE venda_produto
ADD COLUMN IF NOT EXISTS id SERIAL;

ALTER TABLE venda_produto
ADD CONSTRAINT venda_produto_pkey PRIMARY KEY (id);

ALTER TABLE venda_produto
DROP CONSTRAINT IF EXISTS venda_produto_produto_id_fkey;

ALTER TABLE venda_produto
ADD CONSTRAINT venda_produto_produto_id_fkey
FOREIGN KEY (produto_id) REFERENCES produto(id) ON DELETE SET NULL;
