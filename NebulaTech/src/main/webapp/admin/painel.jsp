<%@page import="model.Usuario"%>
<%@page import="dao.VendaDAO"%>
<%@page import="java.time.LocalDate"%>
<%@page import="java.util.Map"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogado");
    VendaDAO vendaDAO = new VendaDAO();
    Map<String, Integer> statusPedidos = vendaDAO.contarPorStatus();
    int totalPedidos = vendaDAO.contarTotalPedidos();
    LocalDate hoje = LocalDate.now();
%>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>NebulaTech | Painel Admin</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=20260601-1" />
</head>
<body>
  <%@ include file="/WEB-INF/jspf/header.jspf" %>

  <main class="section">
    <div class="section-head">
      <h2>Painel administrativo</h2>
      <p>Bem-vindo, <%= usuario.getNome() %>. Acompanhe pedidos e vendas em tempo real.</p>
    </div>

    <div class="dashboard-grid">
      <section class="box dashboard-chart">
        <div class="dashboard-head">
          <div>
            <h3>Historico de vendas</h3>
            <p id="dashboard-periodo-texto">Vendas por hora do dia selecionado.</p>
          </div>
          <div class="dashboard-tools">
            <label for="dashboard-escala">Ver por</label>
            <select id="dashboard-escala">
              <option value="dia">Dia / horarios</option>
              <option value="mes">Mes / dias</option>
              <option value="ano">Ano / meses</option>
              <option value="sempre">Desde sempre / anos</option>
            </select>
            <input id="dashboard-data" type="date" value="<%= hoje %>" />
            <select id="dashboard-mes">
              <option value="1" <%= hoje.getMonthValue() == 1 ? "selected" : "" %>>Janeiro</option>
              <option value="2" <%= hoje.getMonthValue() == 2 ? "selected" : "" %>>Fevereiro</option>
              <option value="3" <%= hoje.getMonthValue() == 3 ? "selected" : "" %>>Marco</option>
              <option value="4" <%= hoje.getMonthValue() == 4 ? "selected" : "" %>>Abril</option>
              <option value="5" <%= hoje.getMonthValue() == 5 ? "selected" : "" %>>Maio</option>
              <option value="6" <%= hoje.getMonthValue() == 6 ? "selected" : "" %>>Junho</option>
              <option value="7" <%= hoje.getMonthValue() == 7 ? "selected" : "" %>>Julho</option>
              <option value="8" <%= hoje.getMonthValue() == 8 ? "selected" : "" %>>Agosto</option>
              <option value="9" <%= hoje.getMonthValue() == 9 ? "selected" : "" %>>Setembro</option>
              <option value="10" <%= hoje.getMonthValue() == 10 ? "selected" : "" %>>Outubro</option>
              <option value="11" <%= hoje.getMonthValue() == 11 ? "selected" : "" %>>Novembro</option>
              <option value="12" <%= hoje.getMonthValue() == 12 ? "selected" : "" %>>Dezembro</option>
            </select>
            <input id="dashboard-ano" type="number" min="2000" max="2100" value="<%= hoje.getYear() %>" />
            <span id="dashboard-atualizacao" class="meta-badge">Atualizando...</span>
          </div>
        </div>
        <canvas id="grafico-vendas" width="900" height="320"></canvas>
        <div class="chart-detail">
          <h4>Detalhamento do periodo</h4>
          <div id="detalhe-vendas" class="chart-detail-grid"></div>
        </div>
      </section>

      <aside class="box dashboard-status">
        <h3>Status dos pedidos</h3>
        <div class="status-list">
          <div><span>Total</span><strong id="stat-total"><%= totalPedidos %></strong></div>
          <div><span>Pendente</span><strong id="stat-pendente"><%= statusPedidos.get("PENDENTE") %></strong></div>
          <div><span>Pago</span><strong id="stat-pago"><%= statusPedidos.get("PAGO") %></strong></div>
          <div><span>Processando</span><strong id="stat-processando"><%= statusPedidos.get("PROCESSANDO") %></strong></div>
          <div><span>Enviado</span><strong id="stat-enviado"><%= statusPedidos.get("ENVIADO") %></strong></div>
          <div><span>Entregue</span><strong id="stat-entregue"><%= statusPedidos.get("ENTREGUE") %></strong></div>
          <div><span>Cancelado</span><strong id="stat-cancelado"><%= statusPedidos.get("CANCELADO") %></strong></div>
        </div>
        <a class="btn btn-primary w-full" href="pedidos.jsp">Gerenciar pedidos</a>
      </aside>
    </div>

    <div class="admin-grid">
      <a class="box admin-card" href="produtos.jsp">
        <h3>Produtos</h3>
        <p>Cadastrar, editar e excluir produtos do catalogo.</p>
      </a>
      <a class="box admin-card" href="categorias.jsp">
        <h3>Categorias</h3>
        <p>Cadastrar categorias usadas no filtro da loja.</p>
      </a>
      <a class="box admin-card" href="pedidos.jsp">
        <h3>Pedidos</h3>
        <p>Acompanhar compras, itens e status de cada pedido.</p>
      </a>
      <a class="box admin-card" href="relatorios.jsp">
        <h3>Relatorios</h3>
        <p>Consultar compras por cliente, falta de estoque e valor recebido.</p>
      </a>
      <a class="box admin-card" href="usuarios.jsp">
        <h3>Usuarios</h3>
        <p>Gerenciar clientes e administradores.</p>
      </a>
    </div>
  </main>

  <script src="${pageContext.request.contextPath}/js/script.js?v=20260601-1"></script>
</body>
</html>
