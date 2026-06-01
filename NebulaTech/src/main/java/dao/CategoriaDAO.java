package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.Categoria;

public class CategoriaDAO {

    public List<Categoria> listarTodas() throws SQLException {
        String sql = "SELECT id, descricao FROM categoria ORDER BY descricao";
        List<Categoria> categorias = new ArrayList<>();

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Categoria categoria = new Categoria();
                categoria.setId(rs.getInt("id"));
                categoria.setDescricao(rs.getString("descricao"));
                categorias.add(categoria);
            }
        }

        return categorias;
    }

    public Categoria buscarPorId(int id) throws SQLException {
        String sql = "SELECT id, descricao FROM categoria WHERE id = ?";

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql)) {
            ps.setInt(1, id);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Categoria categoria = new Categoria();
                    categoria.setId(rs.getInt("id"));
                    categoria.setDescricao(rs.getString("descricao"));
                    return categoria;
                }
            }
        }

        return null;
    }

    public void inserir(Categoria categoria) throws SQLException {
        String sql = "INSERT INTO categoria (descricao) VALUES (?)";

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql)) {
            ps.setString(1, categoria.getDescricao());
            ps.executeUpdate();
        }
    }

    public void atualizar(Categoria categoria) throws SQLException {
        String sql = "UPDATE categoria SET descricao = ? WHERE id = ?";

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql)) {
            ps.setString(1, categoria.getDescricao());
            ps.setInt(2, categoria.getId());
            ps.executeUpdate();
        }
    }

    public void excluir(int id) throws SQLException {
        String excluir = "DELETE FROM categoria WHERE id = ?";

        try (Connection conexao = Conexao.conectar();
             PreparedStatement psExcluir = conexao.prepareStatement(excluir)) {
            psExcluir.setInt(1, id);
            psExcluir.executeUpdate();
        }
    }

    public void excluirForcado(int id) throws SQLException {
        String limparProdutos = "UPDATE produto SET categoria_id = NULL WHERE categoria_id = ?";
        String excluir = "DELETE FROM categoria WHERE id = ?";

        try (Connection conexao = Conexao.conectar();
             PreparedStatement psLimpar = conexao.prepareStatement(limparProdutos);
             PreparedStatement psExcluir = conexao.prepareStatement(excluir)) {
            psLimpar.setInt(1, id);
            psLimpar.executeUpdate();

            psExcluir.setInt(1, id);
            psExcluir.executeUpdate();
        }
    }

    public boolean possuiProdutos(int id) throws SQLException {
        String sql = "SELECT 1 FROM produto WHERE categoria_id = ? LIMIT 1";

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql)) {
            ps.setInt(1, id);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }
}
