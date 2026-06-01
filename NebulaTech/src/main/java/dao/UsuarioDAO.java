package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import model.Usuario;

public class UsuarioDAO {

    public void inserir(Usuario usuario) throws SQLException {
        String sql = """
                INSERT INTO usuario (nome, sobrenome, endereco, email, login, senha, telefone, administrador)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                """;

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql)) {
            ps.setString(1, usuario.getNome());
            ps.setString(2, usuario.getSobrenome());
            ps.setString(3, usuario.getEndereco());
            ps.setString(4, usuario.getEmail());
            ps.setString(5, usuario.getLogin());
            ps.setString(6, usuario.getSenha());
            ps.setString(7, usuario.getTelefone());
            ps.setBoolean(8, usuario.isAdministrador());
            ps.executeUpdate();
        }
    }

    public Usuario autenticar(String emailOuLogin, String senha) throws SQLException {
        String sql = """
                SELECT id, nome, sobrenome, endereco, email, login, senha, telefone, administrador
                FROM usuario
                WHERE (email = ? OR login = ?) AND senha = ?
                """;

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql)) {
            ps.setString(1, emailOuLogin);
            ps.setString(2, emailOuLogin);
            ps.setString(3, senha);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapear(rs);
                }
            }
        }

        return null;
    }

    public List<Usuario> listarTodos() throws SQLException {
        String sql = """
                SELECT id, nome, sobrenome, endereco, email, login, senha, telefone, administrador
                FROM usuario
                ORDER BY id
                """;
        List<Usuario> usuarios = new ArrayList<>();

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                usuarios.add(mapear(rs));
            }
        }

        return usuarios;
    }

    public Usuario buscarPorId(int id) throws SQLException {
        String sql = """
                SELECT id, nome, sobrenome, endereco, email, login, senha, telefone, administrador
                FROM usuario
                WHERE id = ?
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

    public void atualizar(Usuario usuario) throws SQLException {
        String sql = """
                UPDATE usuario
                SET nome = ?, sobrenome = ?, endereco = ?, email = ?, login = ?, senha = ?, telefone = ?, administrador = ?
                WHERE id = ?
                """;

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql)) {
            ps.setString(1, usuario.getNome());
            ps.setString(2, usuario.getSobrenome());
            ps.setString(3, usuario.getEndereco());
            ps.setString(4, usuario.getEmail());
            ps.setString(5, usuario.getLogin());
            ps.setString(6, usuario.getSenha());
            ps.setString(7, usuario.getTelefone());
            ps.setBoolean(8, usuario.isAdministrador());
            ps.setInt(9, usuario.getId());
            ps.executeUpdate();
        }
    }

    public void excluir(int id) throws SQLException {
        String sql = "DELETE FROM usuario WHERE id = ?";

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.executeUpdate();
        }
    }

    public void excluirClienteMantendoHistorico(int id) throws SQLException {
        String atualizarVendas = "UPDATE venda SET usuario_id = NULL WHERE usuario_id = ?";
        String excluirUsuario = "DELETE FROM usuario WHERE id = ?";

        try (Connection conexao = Conexao.conectar()) {
            conexao.setAutoCommit(false);

            try (PreparedStatement psVendas = conexao.prepareStatement(atualizarVendas);
                 PreparedStatement psUsuario = conexao.prepareStatement(excluirUsuario)) {
                psVendas.setInt(1, id);
                psVendas.executeUpdate();

                psUsuario.setInt(1, id);
                psUsuario.executeUpdate();

                conexao.commit();
            } catch (SQLException e) {
                conexao.rollback();
                throw e;
            } finally {
                conexao.setAutoCommit(true);
            }
        }
    }

    private Usuario mapear(ResultSet rs) throws SQLException {
        Usuario usuario = new Usuario();
        usuario.setId(rs.getInt("id"));
        usuario.setNome(rs.getString("nome"));
        usuario.setSobrenome(rs.getString("sobrenome"));
        usuario.setEndereco(rs.getString("endereco"));
        usuario.setEmail(rs.getString("email"));
        usuario.setLogin(rs.getString("login"));
        usuario.setSenha(rs.getString("senha"));
        usuario.setTelefone(rs.getString("telefone"));
        usuario.setAdministrador(rs.getBoolean("administrador"));
        return usuario;
    }
}
