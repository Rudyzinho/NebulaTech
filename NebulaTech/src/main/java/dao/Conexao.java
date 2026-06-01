package dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class Conexao {
    private static final String URL = obterConfiguracao("NEBULATECH_DB_URL", "jdbc:postgresql://localhost:5432/nebulatech");
    private static final String USUARIO = obterConfiguracao("NEBULATECH_DB_USUARIO", "postgres");
    private static final String SENHA = obterConfiguracao("NEBULATECH_DB_SENHA", "cavalocraft123");

    static {
        try {
            Class.forName("org.postgresql.Driver");
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("Driver PostgreSQL nao encontrado.", e);
        }
    }

    private Conexao() {
    }

    public static Connection conectar() throws SQLException {
        return DriverManager.getConnection(URL, USUARIO, SENHA);
    }

    private static String obterConfiguracao(String nome, String padrao) {
        String valor = System.getProperty(nome);
        if (valor == null || valor.isBlank()) {
            valor = System.getenv(nome);
        }
        return valor == null || valor.isBlank() ? padrao : valor;
    }
}
