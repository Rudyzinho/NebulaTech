<%@page import="model.VendaProduto"%>
<%@page import="model.Venda"%>
<%@page import="dao.VendaDAO"%>
<%@page import="java.net.URLEncoder"%>
<%@page import="java.nio.charset.StandardCharsets"%>
<%@page import="java.text.NumberFormat"%>
<%@page import="java.util.Locale"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    int vendaId = Integer.parseInt(request.getParameter("vendaId"));
    String token = request.getParameter("token");
    Venda venda = new VendaDAO().buscarPorIdToken(vendaId, token);
    NumberFormat moeda = NumberFormat.getCurrencyInstance(new Locale("pt", "BR"));
    String baseUrl = request.getScheme() + "://" + request.getServerName() + ":" + request.getServerPort() + request.getContextPath();
    String confirmarUrl = baseUrl + "/confirmar-pix?vendaId=" + vendaId + "&token=" + token;
    String qrUrl = "https://api.qrserver.com/v1/create-qr-code/?size=260x260&data=" + URLEncoder.encode(confirmarUrl, StandardCharsets.UTF_8);
%>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>NebulaTech | Pagamento PIX</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=20260531-2" />
</head>
<body data-page="pagamento">
  <%@ include file="/WEB-INF/jspf/header.jspf" %>

  <main class="page-center">
    <section class="payment-layout">
      <% if (venda == null) { %>
        <div class="box">
          <h2>Pagamento nao encontrado</h2>
          <p class="message">O pedido informado nao existe ou o token PIX esta invalido.</p>
          <a href="index.jsp" class="btn btn-primary">Voltar para a loja</a>
        </div>
      <% } else { %>
        <div class="box payment-card">
          <span class="tag">PIX simulado</span>
          <h2>Pedido #<%= venda.getId() %></h2>
          <p>Escaneie o QR Code com o celular para simular o pagamento.</p>

          <div class="qr-box">
            <img src="<%= qrUrl %>" alt="QR Code PIX simulado" />
          </div>

          <div class="payment-status" data-payment-status data-venda-id="<%= venda.getId() %>" data-token="<%= token %>">
            Status atual: <strong id="pagamento-status-texto"><%= venda.getStatus() %></strong>
          </div>

          <a class="btn btn-outline w-full" href="<%= confirmarUrl %>" target="_blank">Simular leitura do QR Code</a>
        </div>

        <div class="box payment-summary">
          <h3>Resumo do pedido</h3>
          <p><strong>Total:</strong> <%= moeda.format(venda.getTotal()) %></p>
          <ul class="order-items">
            <% for (VendaProduto item : venda.getItens()) { %>
              <li><%= item.getQuantidade() %>x <%= item.getProdutoDescricao() %></li>
            <% } %>
          </ul>
          <p class="muted">Quando o QR Code for aberto no celular, o pedido muda automaticamente para PAGO.</p>
        </div>
      <% } %>
    </section>
  </main>

  <script src="${pageContext.request.contextPath}/js/script.js?v=20260531-4"></script>
</body>
</html>
