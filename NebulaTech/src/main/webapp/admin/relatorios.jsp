<%@page import="model.Produto"%>
<%@page import="dao.VendaDAO"%>
<%@page import="java.math.BigDecimal"%>
<%@page import="java.text.NumberFormat"%>
<%@page import="java.time.LocalDate"%>
<%@page import="java.time.format.DateTimeFormatter"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Locale"%>
<%@page import="java.util.Map"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String erro = (String) session.getAttribute("erro");
    String sucesso = (String) session.getAttribute("sucesso");
    session.removeAttribute("erro");
    session.removeAttribute("sucesso");

    LocalDate hoje = LocalDate.now();
    LocalDate inicio = hoje.withDayOfMonth(1);
    LocalDate fim = hoje;

    if (request.getParameter("inicio") != null && !request.getParameter("inicio").isBlank()) {
        try {
            inicio = LocalDate.parse(request.getParameter("inicio"));
        } catch (Exception e) {
            inicio = hoje.withDayOfMonth(1);
        }
    }
    if (request.getParameter("fim") != null && !request.getParameter("fim").isBlank()) {
        try {
            fim = LocalDate.parse(request.getParameter("fim"));
        } catch (Exception e) {
            fim = hoje;
        }
    }

    if (fim.isBefore(inicio)) {
        LocalDate troca = inicio;
        inicio = fim;
        fim = troca;
    }

    VendaDAO vendaDAO = new VendaDAO();
    List<Map<String, Object>> comprasPorCliente = vendaDAO.relatorioComprasPorCliente(inicio, fim);
    List<Produto> produtosSemEstoque = vendaDAO.relatorioProdutosSemEstoque();
    Map<LocalDate, BigDecimal> valorPorDia = vendaDAO.relatorioValorRecebidoPorDia(inicio, fim);
    NumberFormat moeda = NumberFormat.getCurrencyInstance(new Locale("pt", "BR"));
    DateTimeFormatter dataBR = DateTimeFormatter.ofPattern("dd/MM/yyyy");
%>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>NebulaTech | Relatorios</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=20260601-1" />
</head>
<body>
  <%@ include file="/WEB-INF/jspf/header.jspf" %>

  <main class="section">
    <div class="section-head">
      <h2>Relatorios gerenciais</h2>
      <p>Consultas administrativas exigidas pelo trabalho, filtradas por periodo quando aplicavel.</p>
    </div>

    <form class="box report-filter" method="get" action="relatorios.jsp">
      <div class="field">
        <label for="inicio">Inicio</label>
        <input id="inicio" name="inicio" type="date" value="<%= inicio %>" />
      </div>
      <div class="field">
        <label for="fim">Fim</label>
        <input id="fim" name="fim" type="date" value="<%= fim %>" />
      </div>
      <button class="btn btn-primary" type="submit">Atualizar relatorios</button>
      <button class="btn btn-accent" type="submit" formaction="${pageContext.request.contextPath}/admin/relatorios-pdf" formmethod="get">Baixar PDF</button>
    </form>

    <% if (erro != null) { %><p class="message"><%= erro %></p><% } %>
    <% if (sucesso != null) { %><p class="message message-success"><%= sucesso %></p><% } %>

    <section class="box report-box">
      <h3>Total de compras por cliente</h3>
      <p class="muted">Periodo de <%= inicio.format(dataBR) %> ate <%= fim.format(dataBR) %>, ordenado de quem mais comprou para quem menos comprou.</p>
      <table class="admin-table">
        <thead>
          <tr><th>ID cliente</th><th>Nome</th><th>Quantidade de compras</th></tr>
        </thead>
        <tbody>
          <% if (comprasPorCliente.isEmpty()) { %>
            <tr><td colspan="3">Nenhuma compra encontrada no periodo.</td></tr>
          <% } %>
          <% for (Map<String, Object> linha : comprasPorCliente) { %>
            <tr>
              <td><%= linha.get("id") == null ? "Removido" : linha.get("id") %></td>
              <td><%= linha.get("nome") %></td>
              <td><strong><%= linha.get("quantidade") %></strong></td>
            </tr>
          <% } %>
        </tbody>
      </table>
    </section>

    <section class="box report-box">
      <h3>Produtos faltando em estoque</h3>
      <p class="muted">Produtos ativos com quantidade igual ou menor que zero, ordenados pela descricao.</p>
      <table class="admin-table">
        <thead>
          <tr><th>ID</th><th>Descricao</th><th>Preco</th><th>Estoque</th></tr>
        </thead>
        <tbody>
          <% if (produtosSemEstoque.isEmpty()) { %>
            <tr><td colspan="4">Nenhum produto faltando em estoque.</td></tr>
          <% } %>
          <% for (Produto produto : produtosSemEstoque) { %>
            <tr>
              <td><%= produto.getId() %></td>
              <td><%= produto.getDescricao() %></td>
              <td><%= moeda.format(produto.getPreco()) %></td>
              <td><%= produto.getQuantidade() %></td>
            </tr>
          <% } %>
        </tbody>
      </table>
    </section>

    <section class="box report-box">
      <h3>Total de valor recebido por dia</h3>
      <p class="muted">Soma monetaria dos pedidos nao cancelados no periodo, ordenada por data ascendente.</p>
      <table class="admin-table">
        <thead>
          <tr><th>Data</th><th>Valor total recebido</th></tr>
        </thead>
        <tbody>
          <% if (valorPorDia.isEmpty()) { %>
            <tr><td colspan="2">Nenhum valor recebido no periodo.</td></tr>
          <% } %>
          <% for (Map.Entry<LocalDate, BigDecimal> linha : valorPorDia.entrySet()) { %>
            <tr>
              <td><%= linha.getKey().format(dataBR) %></td>
              <td><strong><%= moeda.format(linha.getValue()) %></strong></td>
            </tr>
          <% } %>
        </tbody>
      </table>
    </section>
  </main>

  <script src="${pageContext.request.contextPath}/js/script.js?v=20260601-1"></script>
</body>
</html>
