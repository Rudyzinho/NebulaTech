ALTER TABLE venda_produto
ADD COLUMN IF NOT EXISTS produto_estoque_snapshot INTEGER;

UPDATE venda_produto vp
SET produto_estoque_snapshot = COALESCE(vp.produto_estoque_snapshot, p.quantidade)
FROM produto p
WHERE p.id = vp.produto_id;
