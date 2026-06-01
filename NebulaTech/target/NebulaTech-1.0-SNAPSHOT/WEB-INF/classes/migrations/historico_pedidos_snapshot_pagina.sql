ALTER TABLE venda_produto
ADD COLUMN IF NOT EXISTS produto_snapshot_html TEXT;

ALTER TABLE venda_produto
ADD COLUMN IF NOT EXISTS produto_imagem_url VARCHAR;

UPDATE venda_produto vp
SET produto_imagem_url = pi.url
FROM (
    SELECT DISTINCT ON (produto_id) produto_id, url
    FROM produto_imagem
    ORDER BY produto_id, ordem, id
) pi
WHERE pi.produto_id = vp.produto_id
  AND vp.produto_imagem_url IS NULL;

UPDATE venda_produto
SET produto_snapshot_html = COALESCE(
    produto_snapshot_html,
    '<section class="snapshot-produto"><h4>' || COALESCE(produto_descricao, 'Produto removido') ||
    '</h4><p>' || COALESCE(produto_resumo, '') ||
    '</p><dl><dt>Categoria</dt><dd>' || COALESCE(produto_categoria, 'Sem categoria') ||
    '</dd><dt>Preco no momento da venda</dt><dd>R$ ' || preco ||
    '</dd><dt>Especificacoes</dt><dd>' || REPLACE(COALESCE(produto_especificacoes, ''), E'\n', '<br>') ||
    '</dd></dl></section>'
);

CREATE TABLE IF NOT EXISTS venda_status_historico (
    id SERIAL PRIMARY KEY,
    venda_id INTEGER NOT NULL REFERENCES venda(id) ON DELETE CASCADE,
    status_anterior VARCHAR(20),
    status_novo VARCHAR(20) NOT NULL,
    data_hora TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    observacao TEXT
);

INSERT INTO venda_status_historico (venda_id, status_anterior, status_novo, data_hora, observacao)
SELECT v.id, NULL, COALESCE(v.status, 'PENDENTE'), v.data_hora, 'Historico inicial importado'
FROM venda v
WHERE NOT EXISTS (
    SELECT 1
    FROM venda_status_historico h
    WHERE h.venda_id = v.id
);
