package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Locale;
import model.Produto;
import model.ProdutoImagem;

public class ProdutoDAO {

    public List<Produto> listarEmEstoque() throws SQLException {
        String sql = """
                SELECT p.id, p.descricao, p.resumo, p.especificacoes, p.preco, p.foto, p.icone,
                       p.quantidade, p.categoria_id, p.ativo, c.descricao AS categoria_descricao
                FROM produto p
                LEFT JOIN categoria c ON c.id = p.categoria_id
                WHERE p.ativo = true
                ORDER BY p.id
                """;
        return listarPorSql(sql);
    }

    public List<Produto> pesquisarEmEstoque(String busca, int categoriaId) throws SQLException {
        StringBuilder sql = new StringBuilder("""
                SELECT p.id, p.descricao, p.resumo, p.especificacoes, p.preco, p.foto, p.icone,
                       p.quantidade, p.categoria_id, p.ativo, c.descricao AS categoria_descricao
                FROM produto p
                LEFT JOIN categoria c ON c.id = p.categoria_id
                WHERE p.ativo = true
                """);

        if (categoriaId > 0) {
            sql.append(" AND p.categoria_id = ? ");
        }
        sql.append(" ORDER BY p.id ");

        List<Produto> produtos = new ArrayList<>();
        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql.toString())) {
            if (categoriaId > 0) {
                ps.setInt(1, categoriaId);
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    produtos.add(mapear(rs));
                }
            }
        }

        String termo = normalizar(busca);
        if (!termo.isBlank()) {
            produtos.removeIf(produto -> calcularPontuacao(produto, termo) == 0);
            produtos.sort(Comparator
                    .comparingInt((Produto produto) -> calcularPontuacao(produto, termo))
                    .reversed()
                    .thenComparing(Produto::getDescricao));
        }

        return produtos;
    }

    public List<Produto> listarTodos() throws SQLException {
        String sql = """
                SELECT p.id, p.descricao, p.resumo, p.especificacoes, p.preco, p.foto, p.icone,
                       p.quantidade, p.categoria_id, p.ativo, c.descricao AS categoria_descricao
                FROM produto p
                LEFT JOIN categoria c ON c.id = p.categoria_id
                WHERE p.ativo = true
                ORDER BY p.id
                """;
        return listarPorSql(sql);
    }

    public Produto buscarPorId(int id) throws SQLException {
        String sql = """
                SELECT p.id, p.descricao, p.resumo, p.especificacoes, p.preco, p.foto, p.icone,
                       p.quantidade, p.categoria_id, p.ativo, c.descricao AS categoria_descricao
                FROM produto p
                LEFT JOIN categoria c ON c.id = p.categoria_id
                WHERE p.id = ? AND p.ativo = true
                """;

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql)) {
            ps.setInt(1, id);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapear(rs);
                }
            }
        }

        return null;
    }

    public int inserir(Produto produto) throws SQLException {
        String sql = """
                INSERT INTO produto (descricao, resumo, especificacoes, preco, foto, icone, quantidade, categoria_id, ativo)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, true)
                """;

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            preencherStatement(ps, produto);
            ps.executeUpdate();

            int id;
            try (ResultSet rs = ps.getGeneratedKeys()) {
                rs.next();
                id = rs.getInt(1);
            }

            salvarImagens(conexao, id, produto.getGaleria());
            return id;
        }
    }

    public void atualizar(Produto produto) throws SQLException {
        String sql = """
                UPDATE produto
                SET descricao = ?, resumo = ?, especificacoes = ?, preco = ?, foto = ?, icone = ?, quantidade = ?, categoria_id = ?
                WHERE id = ?
                """;

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql)) {
            preencherStatement(ps, produto);
            ps.setInt(9, produto.getId());
            ps.executeUpdate();
            salvarImagens(conexao, produto.getId(), produto.getGaleria());
        }
    }

    public void excluir(int id) throws SQLException {
        String sqlImagens = "DELETE FROM produto_imagem WHERE produto_id = ?";
        String sql = "DELETE FROM produto WHERE id = ?";

        try (Connection conexao = Conexao.conectar();
             PreparedStatement psImagens = conexao.prepareStatement(sqlImagens);
             PreparedStatement ps = conexao.prepareStatement(sql)) {
            psImagens.setInt(1, id);
            psImagens.executeUpdate();
            ps.setInt(1, id);
            ps.executeUpdate();
        }
    }

    public void excluirForcado(int id) throws SQLException {
        excluir(id);
    }

    public boolean possuiVendas(int id) throws SQLException {
        String sql = "SELECT 1 FROM venda_produto WHERE produto_id = ? LIMIT 1";

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql)) {
            ps.setInt(1, id);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public void baixarEstoque(int produtoId, int quantidade) throws SQLException {
        String sql = "UPDATE produto SET quantidade = quantidade - ? WHERE id = ? AND quantidade >= ?";

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql)) {
            ps.setInt(1, quantidade);
            ps.setInt(2, produtoId);
            ps.setInt(3, quantidade);
            ps.executeUpdate();
        }
    }

    private List<Produto> listarPorSql(String sql) throws SQLException {
        List<Produto> produtos = new ArrayList<>();

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                produtos.add(mapear(rs));
            }
        }

        return produtos;
    }

    public List<ProdutoImagem> listarImagens(int produtoId) throws SQLException {
        String sql = """
                SELECT url, COALESCE(posicao_x, 50) AS posicao_x,
                       COALESCE(posicao_y, 50) AS posicao_y,
                       COALESCE(zoom, 100) AS zoom
                FROM produto_imagem
                WHERE produto_id = ?
                ORDER BY ordem, id
                """;
        List<ProdutoImagem> imagens = new ArrayList<>();

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql)) {
            ps.setInt(1, produtoId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    imagens.add(new ProdutoImagem(rs.getString("url"), rs.getInt("posicao_x"), rs.getInt("posicao_y"), rs.getInt("zoom")));
                }
            }
        }

        return imagens;
    }

    private void salvarImagens(Connection conexao, int produtoId, List<ProdutoImagem> imagens) throws SQLException {
        String apagar = "DELETE FROM produto_imagem WHERE produto_id = ?";
        String inserir = "INSERT INTO produto_imagem (produto_id, url, ordem, posicao_x, posicao_y, zoom) VALUES (?, ?, ?, ?, ?, ?)";

        try (PreparedStatement psApagar = conexao.prepareStatement(apagar)) {
            psApagar.setInt(1, produtoId);
            psApagar.executeUpdate();
        }

        if (imagens == null || imagens.isEmpty()) {
            return;
        }

        try (PreparedStatement psInserir = conexao.prepareStatement(inserir)) {
            int ordem = 1;
            for (ProdutoImagem imagem : imagens) {
                if (imagem == null || imagem.getUrl() == null || imagem.getUrl().isBlank()) {
                    continue;
                }
                psInserir.setInt(1, produtoId);
                psInserir.setString(2, imagem.getUrl().trim());
                psInserir.setInt(3, ordem++);
                psInserir.setInt(4, imagem.getPosicaoX());
                psInserir.setInt(5, imagem.getPosicaoY());
                psInserir.setInt(6, imagem.getZoom());
                psInserir.addBatch();
            }
            psInserir.executeBatch();
        }
    }

    private void preencherStatement(PreparedStatement ps, Produto produto) throws SQLException {
        ps.setString(1, produto.getDescricao());
        ps.setString(2, produto.getResumo());
        ps.setString(3, produto.getEspecificacoes());
        ps.setBigDecimal(4, produto.getPreco());
        ps.setString(5, produto.getFoto());
        ps.setString(6, produto.getIcone());
        ps.setInt(7, produto.getQuantidade());
        if (produto.getCategoriaId() > 0) {
            ps.setInt(8, produto.getCategoriaId());
        } else {
            ps.setNull(8, java.sql.Types.INTEGER);
        }
    }

    private Produto mapear(ResultSet rs) throws SQLException {
        Produto produto = new Produto();
        produto.setId(rs.getInt("id"));
        produto.setDescricao(rs.getString("descricao"));
        produto.setResumo(rs.getString("resumo"));
        produto.setEspecificacoes(rs.getString("especificacoes"));
        produto.setPreco(rs.getBigDecimal("preco"));
        produto.setFoto(rs.getString("foto"));
        produto.setIcone(rs.getString("icone"));
        produto.setQuantidade(rs.getInt("quantidade"));
        produto.setCategoriaId(rs.getInt("categoria_id"));
        produto.setAtivo(rs.getBoolean("ativo"));
        produto.setCategoriaDescricao(rs.getString("categoria_descricao"));
        produto.setGaleria(listarImagens(produto.getId()));
        return produto;
    }

    private String normalizar(String valor) {
        return valor == null ? "" : valor.toLowerCase(Locale.ROOT).trim();
    }

    private int calcularPontuacao(Produto produto, String busca) {
        String descricao = normalizar(produto.getDescricao());
        String resumo = normalizar(produto.getResumo());
        String categoria = normalizar(produto.getCategoriaDescricao());
        String especificacoes = normalizar(produto.getEspecificacoes());
        String[] palavras = busca.split("\\s+");
        int pontos = 0;

        if (descricao.equals(busca)) {
            pontos += 120;
        }
        if (descricao.startsWith(busca)) {
            pontos += 80;
        }
        if (descricao.contains(busca)) {
            pontos += 50;
        }
        if (categoria.contains(busca)) {
            pontos += 25;
        }
        if (resumo.contains(busca)) {
            pontos += 15;
        }

        for (String palavra : palavras) {
            if (palavra.length() < 2) {
                continue;
            }
            if (descricao.contains(palavra)) {
                pontos += 20;
            }
            if (categoria.contains(palavra)) {
                pontos += 8;
            }
            if (resumo.contains(palavra)) {
                pontos += 5;
            }
            if (especificacoes.contains(palavra)) {
                pontos += 3;
            }
        }

        return pontos;
    }

    private boolean possuiVendas(Connection conexao, int id) throws SQLException {
        String sql = "SELECT 1 FROM venda_produto WHERE produto_id = ? LIMIT 1";

        try (PreparedStatement ps = conexao.prepareStatement(sql)) {
            ps.setInt(1, id);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }
}
