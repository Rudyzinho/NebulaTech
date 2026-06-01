<%@page import="model.Venda"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    Venda venda = (Venda) request.getAttribute("venda");
    String erro = (String) request.getAttribute("erro");
%>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>NebulaTech | PIX Confirmado</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=20260531-2" />
</head>
<body>
  <main class="page-center">
    <section class="box payment-card">
      <% if (erro != null || venda == null) { %>
        <h2>Pagamento nao confirmado</h2>
        <p class="message"><%= erro == null ? "Pedido nao encontrado." : erro %></p>
      <% } else { %>
        <span class="tag">PIX simulado</span>
        <h2>Pagamento aprovado</h2>
        <p>Pedido #<%= venda.getId() %> pago com sucesso.</p>
        <p class="message-success">Voce ja pode voltar para a loja ou acompanhar o pedido.</p>
      <% } %>
    </section>
  </main>
</body>
</html>
