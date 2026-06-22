package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.Month;
import java.time.YearMonth;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import model.Venda;
import model.VendaProduto;
import model.Produto;
import model.Usuario;
import model.VendaStatusHistorico;

public class VendaDAO {

    public int finalizarCompra(Usuario usuario, Map<Integer, Integer> carrinho) throws SQLException {
        String sqlVenda = "INSERT INTO venda (usuario_id, status, pix_token) VALUES (?, 'PENDENTE', ?)";
        String sqlItem = """
                INSERT INTO venda_produto
                    (venda_id, produto_id, produto_descricao, produto_resumo, produto_categoria, produto_especificacoes, produto_imagem_url, produto_estoque_snapshot, produto_snapshot_html, preco, quantidade)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """;
        String sqlEstoque = "UPDATE produto SET quantidade = quantidade - ? WHERE id = ? AND quantidade >= ?";
        String sqlHistorico = """
                INSERT INTO venda_status_historico (venda_id, status_anterior, status_novo, observacao)
                VALUES (?, NULL, 'PENDENTE', 'Pedido criado')
                """;
        ProdutoDAO produtoDAO = new ProdutoDAO();

        try (Connection conexao = Conexao.conectar()) {
            conexao.setAutoCommit(false);

            try (PreparedStatement psVenda = conexao.prepareStatement(sqlVenda, Statement.RETURN_GENERATED_KEYS)) {
                psVenda.setInt(1, usuario.getId());
                psVenda.setString(2, UUID.randomUUID().toString());
                psVenda.executeUpdate();

                int vendaId;
                try (ResultSet rs = psVenda.getGeneratedKeys()) {
                    rs.next();
                    vendaId = rs.getInt(1);
                }

                for (Map.Entry<Integer, Integer> item : carrinho.entrySet()) {
                    Produto produto = produtoDAO.buscarPorId(item.getKey());
                    if (produto == null || produto.getQuantidade() < item.getValue()) {
                        conexao.rollback();
                        throw new SQLException("Produto sem estoque suficiente.");
                    }

                    try (PreparedStatement psItem = conexao.prepareStatement(sqlItem);
                         PreparedStatement psEstoque = conexao.prepareStatement(sqlEstoque)) {
                        psItem.setInt(1, vendaId);
                        psItem.setInt(2, produto.getId());
                        psItem.setString(3, produto.getDescricao());
                        psItem.setString(4, produto.getResumo());
                        psItem.setString(5, produto.getCategoriaDescricao());
                        psItem.setString(6, produto.getEspecificacoes());
                        psItem.setString(7, produto.getImagemPrincipal());
                        psItem.setInt(8, produto.getQuantidade());
                        psItem.setString(9, criarSnapshotProduto(produto, item.getValue()));
                        psItem.setBigDecimal(10, produto.getPreco());
                        psItem.setInt(11, item.getValue());
                        psItem.executeUpdate();

                        psEstoque.setInt(1, item.getValue());
                        psEstoque.setInt(2, produto.getId());
                        psEstoque.setInt(3, item.getValue());
                        psEstoque.executeUpdate();
                    }
                }

                try (PreparedStatement psHistorico = conexao.prepareStatement(sqlHistorico)) {
                    psHistorico.setInt(1, vendaId);
                    psHistorico.executeUpdate();
                }

                conexao.commit();
                return vendaId;
            } catch (SQLException e) {
                conexao.rollback();
                throw e;
            } finally {
                conexao.setAutoCommit(true);
            }
        }
    }

    public List<Venda> listarTodas() throws SQLException {
        String sql = """
                SELECT v.id, v.data_hora, v.usuario_id, COALESCE(v.status, 'PENDENTE') AS status, v.pix_token,
                       u.nome AS usuario_nome, u.email AS usuario_email,
                       COALESCE(SUM(vp.preco * vp.quantidade), 0) AS total
                FROM venda v
                LEFT JOIN usuario u ON u.id = v.usuario_id
                LEFT JOIN venda_produto vp ON vp.venda_id = v.id
                GROUP BY v.id, v.data_hora, v.usuario_id, v.status, v.pix_token, u.nome, u.email
                ORDER BY v.data_hora DESC, v.id DESC
                """;
        List<Venda> vendas = new ArrayList<>();

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Venda venda = mapearVenda(rs);
                venda.setItens(listarItens(venda.getId()));
                venda.setHistoricoStatus(listarHistoricoStatus(venda.getId()));
                vendas.add(venda);
            }
        }

        return vendas;
    }

    public List<Venda> listarPorUsuario(int usuarioId) throws SQLException {
        String sql = """
                SELECT v.id, v.data_hora, v.usuario_id, COALESCE(v.status, 'PENDENTE') AS status, v.pix_token,
                       u.nome AS usuario_nome, u.email AS usuario_email,
                       COALESCE(SUM(vp.preco * vp.quantidade), 0) AS total
                FROM venda v
                LEFT JOIN usuario u ON u.id = v.usuario_id
                LEFT JOIN venda_produto vp ON vp.venda_id = v.id
                WHERE v.usuario_id = ?
                GROUP BY v.id, v.data_hora, v.usuario_id, v.status, v.pix_token, u.nome, u.email
                ORDER BY v.data_hora DESC, v.id DESC
                """;
        List<Venda> vendas = new ArrayList<>();

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql)) {
            ps.setInt(1, usuarioId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Venda venda = mapearVenda(rs);
                    venda.setItens(listarItens(venda.getId()));
                    venda.setHistoricoStatus(listarHistoricoStatus(venda.getId()));
                    vendas.add(venda);
                }
            }
        }

        return vendas;
    }

    public void excluir(int vendaId) throws SQLException {
        String itens = "DELETE FROM venda_produto WHERE venda_id = ?";
        String historico = "DELETE FROM venda_status_historico WHERE venda_id = ?";
        String venda = "DELETE FROM venda WHERE id = ?";

        try (Connection conexao = Conexao.conectar()) {
            conexao.setAutoCommit(false);

            try (PreparedStatement psItens = conexao.prepareStatement(itens);
                 PreparedStatement psHistorico = conexao.prepareStatement(historico);
                 PreparedStatement psVenda = conexao.prepareStatement(venda)) {
                psItens.setInt(1, vendaId);
                psItens.executeUpdate();

                psHistorico.setInt(1, vendaId);
                psHistorico.executeUpdate();

                psVenda.setInt(1, vendaId);
                psVenda.executeUpdate();

                conexao.commit();
            } catch (SQLException e) {
                conexao.rollback();
                throw e;
            } finally {
                conexao.setAutoCommit(true);
            }
        }
    }

    public void atualizarStatus(int vendaId, String status) throws SQLException {
        String buscarAtual = "SELECT COALESCE(status, 'PENDENTE') AS status FROM venda WHERE id = ?";
        String atualizar = "UPDATE venda SET status = ? WHERE id = ?";
        String historico = """
                INSERT INTO venda_status_historico (venda_id, status_anterior, status_novo, observacao)
                VALUES (?, ?, ?, 'Status atualizado pelo administrador')
                """;

        String statusNovo = normalizarStatus(status);

        try (Connection conexao = Conexao.conectar()) {
            conexao.setAutoCommit(false);

            try (PreparedStatement psBuscar = conexao.prepareStatement(buscarAtual);
                 PreparedStatement psAtualizar = conexao.prepareStatement(atualizar);
                 PreparedStatement psHistorico = conexao.prepareStatement(historico)) {
                psBuscar.setInt(1, vendaId);
                String statusAnterior;
                try (ResultSet rs = psBuscar.executeQuery()) {
                    if (!rs.next()) {
                        conexao.rollback();
                        throw new SQLException("Pedido nao encontrado.");
                    }
                    statusAnterior = rs.getString("status");
                }

                psAtualizar.setString(1, statusNovo);
                psAtualizar.setInt(2, vendaId);
                psAtualizar.executeUpdate();

                if (!statusNovo.equals(statusAnterior)) {
                    psHistorico.setInt(1, vendaId);
                    psHistorico.setString(2, statusAnterior);
                    psHistorico.setString(3, statusNovo);
                    psHistorico.executeUpdate();
                }

                conexao.commit();
            } catch (SQLException e) {
                conexao.rollback();
                throw e;
            } finally {
                conexao.setAutoCommit(true);
            }
        }
    }

    public Venda buscarPorIdToken(int vendaId, String token) throws SQLException {
        String sql = """
                SELECT v.id, v.data_hora, v.usuario_id, COALESCE(v.status, 'PENDENTE') AS status,
                       v.pix_token, u.nome AS usuario_nome, u.email AS usuario_email,
                       COALESCE(SUM(vp.preco * vp.quantidade), 0) AS total
                FROM venda v
                LEFT JOIN usuario u ON u.id = v.usuario_id
                LEFT JOIN venda_produto vp ON vp.venda_id = v.id
                WHERE v.id = ? AND v.pix_token = ?
                GROUP BY v.id, v.data_hora, v.usuario_id, v.status, v.pix_token, u.nome, u.email
                """;

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql)) {
            ps.setInt(1, vendaId);
            ps.setString(2, token);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Venda venda = mapearVenda(rs);
                    venda.setItens(listarItens(venda.getId()));
                    venda.setHistoricoStatus(listarHistoricoStatus(venda.getId()));
                    return venda;
                }
            }
        }

        return null;
    }

    public void confirmarPagamentoPix(int vendaId, String token) throws SQLException {
        String sql = """
                UPDATE venda
                SET status = 'PAGO'
                WHERE id = ? AND pix_token = ? AND COALESCE(status, 'PENDENTE') = 'PENDENTE'
                """;
        String historico = """
                INSERT INTO venda_status_historico (venda_id, status_anterior, status_novo, observacao)
                SELECT ?, 'PENDENTE', 'PAGO', 'Pagamento Pix confirmado'
                WHERE NOT EXISTS (
                    SELECT 1 FROM venda_status_historico
                    WHERE venda_id = ? AND status_novo = 'PAGO'
                )
                """;

        try (Connection conexao = Conexao.conectar()) {
            conexao.setAutoCommit(false);

            try (PreparedStatement ps = conexao.prepareStatement(sql);
                 PreparedStatement psHistorico = conexao.prepareStatement(historico)) {
                ps.setInt(1, vendaId);
                ps.setString(2, token);
                int alterados = ps.executeUpdate();

                if (alterados > 0) {
                    psHistorico.setInt(1, vendaId);
                    psHistorico.setInt(2, vendaId);
                    psHistorico.executeUpdate();
                }

                conexao.commit();
            } catch (SQLException e) {
                conexao.rollback();
                throw e;
            } finally {
                conexao.setAutoCommit(true);
            }
        }
    }

    public Map<String, Integer> contarPorStatus() throws SQLException {
        String sql = """
                SELECT COALESCE(status, 'PENDENTE') AS status, COUNT(*) AS total
                FROM venda
                GROUP BY COALESCE(status, 'PENDENTE')
                """;
        Map<String, Integer> dados = new LinkedHashMap<>();
        dados.put("PENDENTE", 0);
        dados.put("PAGO", 0);
        dados.put("PROCESSANDO", 0);
        dados.put("ENVIADO", 0);
        dados.put("ENTREGUE", 0);
        dados.put("CANCELADO", 0);

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                dados.put(rs.getString("status"), rs.getInt("total"));
            }
        }

        return dados;
    }

    public Map<LocalDate, Integer> contarVendasUltimosDias(int dias) throws SQLException {
        String sql = """
                SELECT CAST(data_hora AS DATE) AS dia, COUNT(*) AS total
                FROM venda
                WHERE data_hora >= CURRENT_DATE - (? * INTERVAL '1 day')
                GROUP BY CAST(data_hora AS DATE)
                ORDER BY dia
                """;
        Map<LocalDate, Integer> dados = new LinkedHashMap<>();
        LocalDate hoje = LocalDate.now();
        for (int i = dias - 1; i >= 0; i--) {
            dados.put(hoje.minusDays(i), 0);
        }

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql)) {
            ps.setInt(1, Math.max(dias - 1, 0));

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    dados.put(rs.getDate("dia").toLocalDate(), rs.getInt("total"));
                }
            }
        }

        return dados;
    }

    public Map<String, Integer> contarVendasPorHora(LocalDate data) throws SQLException {
        String sql = """
                SELECT EXTRACT(HOUR FROM data_hora)::INT AS hora, COUNT(*) AS total
                FROM venda
                WHERE CAST(data_hora AS DATE) = ?
                GROUP BY EXTRACT(HOUR FROM data_hora)::INT
                ORDER BY hora
                """;
        Map<String, Integer> dados = new LinkedHashMap<>();
        for (int hora = 0; hora < 24; hora++) {
            dados.put(String.format("%02dh", hora), 0);
        }

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql)) {
            ps.setObject(1, data);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    dados.put(String.format("%02dh", rs.getInt("hora")), rs.getInt("total"));
                }
            }
        }

        return dados;
    }

    public Map<String, Integer> contarVendasPorDiaDoMes(int ano, int mes) throws SQLException {
        String sql = """
                SELECT EXTRACT(DAY FROM data_hora)::INT AS dia, COUNT(*) AS total
                FROM venda
                WHERE data_hora >= ? AND data_hora < ?
                GROUP BY EXTRACT(DAY FROM data_hora)::INT
                ORDER BY dia
                """;
        YearMonth anoMes = YearMonth.of(ano, mes);
        LocalDate inicio = anoMes.atDay(1);
        LocalDate fim = anoMes.plusMonths(1).atDay(1);
        Map<String, Integer> dados = new LinkedHashMap<>();

        for (int dia = 1; dia <= anoMes.lengthOfMonth(); dia++) {
            dados.put(String.format("%02d/%02d", dia, mes), 0);
        }

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql)) {
            ps.setObject(1, inicio.atStartOfDay());
            ps.setObject(2, fim.atStartOfDay());

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    dados.put(String.format("%02d/%02d", rs.getInt("dia"), mes), rs.getInt("total"));
                }
            }
        }

        return dados;
    }

    public Map<String, Integer> contarVendasPorMesDoAno(int ano) throws SQLException {
        String sql = """
                SELECT EXTRACT(MONTH FROM data_hora)::INT AS mes, COUNT(*) AS total
                FROM venda
                WHERE data_hora >= ? AND data_hora < ?
                GROUP BY EXTRACT(MONTH FROM data_hora)::INT
                ORDER BY mes
                """;
        LocalDate inicio = LocalDate.of(ano, 1, 1);
        LocalDate fim = inicio.plusYears(1);
        Map<String, Integer> dados = new LinkedHashMap<>();

        for (int mes = 1; mes <= 12; mes++) {
            dados.put(nomeMesCurto(mes), 0);
        }

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql)) {
            ps.setObject(1, inicio.atStartOfDay());
            ps.setObject(2, fim.atStartOfDay());

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    dados.put(nomeMesCurto(rs.getInt("mes")), rs.getInt("total"));
                }
            }
        }

        return dados;
    }

    public Map<String, Integer> contarVendasPorAnoDesdeInicio() throws SQLException {
        String intervaloSql = "SELECT MIN(EXTRACT(YEAR FROM data_hora)::INT) AS inicio, MAX(EXTRACT(YEAR FROM data_hora)::INT) AS fim FROM venda";
        String dadosSql = """
                SELECT EXTRACT(YEAR FROM data_hora)::INT AS ano, COUNT(*) AS total
                FROM venda
                GROUP BY EXTRACT(YEAR FROM data_hora)::INT
                ORDER BY ano
                """;
        Map<String, Integer> dados = new LinkedHashMap<>();
        int anoAtual = LocalDate.now().getYear();
        int inicio = anoAtual;
        int fim = anoAtual;

        try (Connection conexao = Conexao.conectar();
             PreparedStatement psIntervalo = conexao.prepareStatement(intervaloSql);
             ResultSet rsIntervalo = psIntervalo.executeQuery()) {
            if (rsIntervalo.next() && rsIntervalo.getObject("inicio") != null) {
                inicio = rsIntervalo.getInt("inicio");
                fim = rsIntervalo.getInt("fim");
            }

            for (int ano = inicio; ano <= fim; ano++) {
                dados.put(String.valueOf(ano), 0);
            }

            try (PreparedStatement psDados = conexao.prepareStatement(dadosSql);
                 ResultSet rsDados = psDados.executeQuery()) {
                while (rsDados.next()) {
                    dados.put(String.valueOf(rsDados.getInt("ano")), rsDados.getInt("total"));
                }
            }
        }

        return dados;
    }

    public int contarTotalPedidos() throws SQLException {
        String sql = "SELECT COUNT(*) AS total FROM venda";

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            rs.next();
            return rs.getInt("total");
        }
    }

    public List<Map<String, Object>> relatorioComprasPorCliente(LocalDate inicio, LocalDate fim) throws SQLException {
        String sql = """
                SELECT u.id, COALESCE(u.nome, 'Cliente removido') AS nome, COUNT(v.id) AS quantidade
                FROM venda v
                LEFT JOIN usuario u ON u.id = v.usuario_id
                WHERE v.data_hora >= ? AND v.data_hora < ?
                  AND COALESCE(v.status, 'PENDENTE') <> 'CANCELADO'
                GROUP BY u.id, u.nome
                ORDER BY quantidade DESC, nome ASC
                """;
        List<Map<String, Object>> linhas = new ArrayList<>();

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql)) {
            ps.setObject(1, inicio.atStartOfDay());
            ps.setObject(2, fim.plusDays(1).atStartOfDay());

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> linha = new LinkedHashMap<>();
                    linha.put("id", rs.getObject("id"));
                    linha.put("nome", rs.getString("nome"));
                    linha.put("quantidade", rs.getInt("quantidade"));
                    linhas.add(linha);
                }
            }
        }

        return linhas;
    }

    public List<Produto> relatorioProdutosSemEstoque() throws SQLException {
        String sql = """
                SELECT id, descricao, preco, quantidade
                FROM produto
                WHERE quantidade <= 0 AND COALESCE(ativo, true) = true
                ORDER BY descricao ASC
                """;
        List<Produto> produtos = new ArrayList<>();

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Produto produto = new Produto();
                produto.setId(rs.getInt("id"));
                produto.setDescricao(rs.getString("descricao"));
                produto.setPreco(rs.getBigDecimal("preco"));
                produto.setQuantidade(rs.getInt("quantidade"));
                produtos.add(produto);
            }
        }

        return produtos;
    }

    public Map<LocalDate, BigDecimal> relatorioValorRecebidoPorDia(LocalDate inicio, LocalDate fim) throws SQLException {
        String sql = """
                SELECT CAST(v.data_hora AS DATE) AS dia, COALESCE(SUM(vp.preco * vp.quantidade), 0) AS total
                FROM venda v
                INNER JOIN venda_produto vp ON vp.venda_id = v.id
                WHERE v.data_hora >= ? AND v.data_hora < ?
                  AND COALESCE(v.status, 'PENDENTE') <> 'CANCELADO'
                GROUP BY CAST(v.data_hora AS DATE)
                ORDER BY dia ASC
                """;
        Map<LocalDate, BigDecimal> dados = new LinkedHashMap<>();

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql)) {
            ps.setObject(1, inicio.atStartOfDay());
            ps.setObject(2, fim.plusDays(1).atStartOfDay());

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    dados.put(rs.getDate("dia").toLocalDate(), rs.getBigDecimal("total"));
                }
            }
        }

        return dados;
    }

    public List<Venda> relatorioComprasDetalhadas(LocalDate inicio, LocalDate fim) throws SQLException {
        String sql = """
                SELECT v.id, v.data_hora, v.usuario_id, COALESCE(v.status, 'PENDENTE') AS status,
                       v.pix_token, COALESCE(u.nome, 'Cliente removido') AS usuario_nome, u.email AS usuario_email,
                       COALESCE(SUM(vp.preco * vp.quantidade), 0) AS total
                FROM venda v
                LEFT JOIN usuario u ON u.id = v.usuario_id
                LEFT JOIN venda_produto vp ON vp.venda_id = v.id
                WHERE v.data_hora >= ? AND v.data_hora < ?
                  AND COALESCE(v.status, 'PENDENTE') <> 'CANCELADO'
                GROUP BY v.id, v.data_hora, v.usuario_id, v.status, v.pix_token, u.nome, u.email
                ORDER BY v.data_hora DESC, v.id DESC
                """;
        List<Venda> vendas = new ArrayList<>();

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql)) {
            ps.setObject(1, inicio.atStartOfDay());
            ps.setObject(2, fim.plusDays(1).atStartOfDay());

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Venda venda = mapearVenda(rs);
                    venda.setItens(listarItens(venda.getId()));
                    vendas.add(venda);
                }
            }
        }

        return vendas;
    }

    private List<VendaProduto> listarItens(int vendaId) throws SQLException {
        String sql = """
                SELECT vp.venda_id, vp.produto_id,
                       COALESCE(vp.produto_descricao, p.descricao, 'Produto removido') AS produto_descricao,
                       vp.produto_resumo,
                       vp.produto_categoria,
                       vp.produto_especificacoes,
                       vp.produto_imagem_url,
                       vp.produto_estoque_snapshot,
                       vp.produto_snapshot_html,
                       vp.preco, vp.quantidade
                FROM venda_produto vp
                LEFT JOIN produto p ON p.id = vp.produto_id
                WHERE vp.venda_id = ?
                ORDER BY COALESCE(vp.produto_descricao, p.descricao, 'Produto removido')
                """;
        List<VendaProduto> itens = new ArrayList<>();

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql)) {
            ps.setInt(1, vendaId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    VendaProduto item = new VendaProduto();
                    item.setVendaId(rs.getInt("venda_id"));
                    item.setProdutoId(rs.getInt("produto_id"));
                    item.setProdutoDescricao(rs.getString("produto_descricao"));
                    item.setProdutoResumo(rs.getString("produto_resumo"));
                    item.setProdutoCategoria(rs.getString("produto_categoria"));
                    item.setProdutoEspecificacoes(rs.getString("produto_especificacoes"));
                    item.setProdutoImagemUrl(rs.getString("produto_imagem_url"));
                    item.setProdutoEstoqueSnapshot((Integer) rs.getObject("produto_estoque_snapshot"));
                    item.setProdutoSnapshotHtml(rs.getString("produto_snapshot_html"));
                    item.setPreco(rs.getBigDecimal("preco"));
                    item.setQuantidade(rs.getInt("quantidade"));
                    itens.add(item);
                }
            }
        }

        return itens;
    }

    private List<VendaStatusHistorico> listarHistoricoStatus(int vendaId) throws SQLException {
        String sql = """
                SELECT id, venda_id, status_anterior, status_novo, data_hora, observacao
                FROM venda_status_historico
                WHERE venda_id = ?
                ORDER BY data_hora, id
                """;
        List<VendaStatusHistorico> historico = new ArrayList<>();

        try (Connection conexao = Conexao.conectar();
             PreparedStatement ps = conexao.prepareStatement(sql)) {
            ps.setInt(1, vendaId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    VendaStatusHistorico item = new VendaStatusHistorico();
                    item.setId(rs.getInt("id"));
                    item.setVendaId(rs.getInt("venda_id"));
                    item.setStatusAnterior(rs.getString("status_anterior"));
                    item.setStatusNovo(rs.getString("status_novo"));
                    item.setDataHora(rs.getObject("data_hora", LocalDateTime.class));
                    item.setObservacao(rs.getString("observacao"));
                    historico.add(item);
                }
            }
        }

        return historico;
    }

    private Venda mapearVenda(ResultSet rs) throws SQLException {
        Venda venda = new Venda();
        venda.setId(rs.getInt("id"));
        venda.setDataHora(rs.getObject("data_hora", LocalDateTime.class));
        venda.setUsuarioId(rs.getInt("usuario_id"));
        venda.setUsuarioNome(rs.getString("usuario_nome"));
        venda.setUsuarioEmail(rs.getString("usuario_email"));
        venda.setStatus(rs.getString("status"));
        try {
            venda.setPixToken(rs.getString("pix_token"));
        } catch (SQLException e) {
            venda.setPixToken(null);
        }
        venda.setTotal(rs.getBigDecimal("total"));
        return venda;
    }

    private String normalizarStatus(String status) {
        if (status == null) {
            return "PENDENTE";
        }

        return switch (status) {
            case "PAGO", "PROCESSANDO", "ENVIADO", "ENTREGUE", "CANCELADO" -> status;
            default -> "PENDENTE";
        };
    }

    private String nomeMesCurto(int mes) {
        return switch (Month.of(mes)) {
            case JANUARY -> "Jan";
            case FEBRUARY -> "Fev";
            case MARCH -> "Mar";
            case APRIL -> "Abr";
            case MAY -> "Mai";
            case JUNE -> "Jun";
            case JULY -> "Jul";
            case AUGUST -> "Ago";
            case SEPTEMBER -> "Set";
            case OCTOBER -> "Out";
            case NOVEMBER -> "Nov";
            case DECEMBER -> "Dez";
        };
    }

    private String criarSnapshotProduto(Produto produto, int quantidadeComprada) {
        return """
                <section class="snapshot-produto snapshot-produto-completo">
                  <nav>Inicio &gt; Produtos &gt; %s &gt; %s</nav>
                  <div class="snapshot-produto-principal">
                    <div class="snapshot-produto-imagem">%s</div>
                    <div>
                      <span>%s</span>
                      <h4>%s</h4>
                      <p>Estoque no momento: %d</p>
                      <strong>R$ %s</strong>
                      <p>%s</p>
                      <p>Quantidade comprada: %d</p>
                    </div>
                  </div>
                  <div class="snapshot-produto-informacoes">
                    <h5>Informacoes tecnicas</h5>
                    <p><strong>Categoria:</strong> %s</p>
                    <p><strong>Preco no momento da venda:</strong> R$ %s</p>
                    <p><strong>Especificacoes:</strong><br>%s</p>
                  </div>
                </section>
                """.formatted(
                html(produto.getCategoriaDescricao()),
                html(produto.getDescricao()),
                produto.getImagemPrincipal() == null || produto.getImagemPrincipal().isBlank()
                        ? "<div>Imagem nao registrada</div>"
                        : "<img src=\"" + html(produto.getImagemPrincipal()) + "\" alt=\"" + html(produto.getDescricao()) + "\">",
                html(produto.getCategoriaDescricao()),
                html(produto.getDescricao()),
                produto.getQuantidade(),
                produto.getPreco(),
                html(produto.getResumo()),
                quantidadeComprada,
                html(produto.getCategoriaDescricao()),
                produto.getPreco(),
                html(produto.getEspecificacoes()).replace("\n", "<br>")
        );
    }

    private String html(String valor) {
        if (valor == null) {
            return "";
        }
        return valor
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;");
    }
}
