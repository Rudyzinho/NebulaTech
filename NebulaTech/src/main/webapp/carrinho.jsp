<%@page import="model.Usuario"%>
<%@page import="model.Produto"%>
<%@page import="dao.ProdutoDAO"%>
<%@page import="java.util.Map"%>
<%@page import="java.math.BigDecimal"%>
<%@page import="java.text.NumberFormat"%>
<%@page import="java.util.Locale"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogado");
    String erro = (String) session.getAttribute("erro");
    String sucesso = (String) session.getAttribute("sucesso");
    session.removeAttribute("erro");
    session.removeAttribute("sucesso");

    @SuppressWarnings("unchecked")
    Map<Integer, Integer> carrinho = (Map<Integer, Integer>) session.getAttribute("carrinho");
    ProdutoDAO produtoDAO = new ProdutoDAO();
    NumberFormat moeda = NumberFormat.getCurrencyInstance(new Locale("pt", "BR"));
    BigDecimal total = BigDecimal.ZERO;
%>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>NebulaTech | Carrinho</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=20260601-3" />
</head>
<body data-page="carrinho">
  <%@ include file="/WEB-INF/jspf/header.jspf" %>

  <main class="page-cart">
    <section class="section">
      <div class="section-head">
        <h2>Seu carrinho</h2>
        <p>Revise os itens antes de finalizar a compra.</p>
      </div>

      <div class="box">
        <div class="user-status">
          <% if (usuario == null) { %>
            Voce nao esta logado. Para finalizar a compra, sera necessario entrar no sistema.
          <% } else { %>
            Logado como: <strong><%= usuario.getNome() %></strong> (<%= usuario.getEmail() %>)
          <% } %>
        </div>

        <% if (erro != null) { %><p class="message"><%= erro %></p><% } %>
        <% if (sucesso != null) { %><p class="message message-success"><%= sucesso %></p><% } %>

        <% if (carrinho == null || carrinho.isEmpty()) { %>
          <p>Seu carrinho esta vazio no momento.</p>
          <div class="cart-summary">
            <a class="btn btn-primary" href="index.jsp#produtos">Continuar comprando</a>
          </div>
        <% } else { %>
          <% for (Map.Entry<Integer, Integer> item : carrinho.entrySet()) {
              Produto produto = produtoDAO.buscarPorId(item.getKey());
              if (produto == null) {
                  continue;
              }
              int quantidadeExibida = Math.max(1, Math.min(item.getValue(), produto.getQuantidade()));
              BigDecimal subtotal = produto.getPreco().multiply(BigDecimal.valueOf(quantidadeExibida));
              total = total.add(subtotal);
          %>
            <div class="cart-item">
              <div class="cart-info">
                <strong><%= produto.getDescricao() %></strong>
                <p>Preco unitario: <%= moeda.format(produto.getPreco()) %></p>
                <p>Subtotal: <%= moeda.format(subtotal) %></p>
              </div>

              <div class="cart-actions">
                <form action="carrinho" method="post" class="inline-form" data-auto-cart-form>
                  <input type="hidden" name="acao" value="atualizar" />
                  <input type="hidden" name="produtoId" value="<%= produto.getId() %>" />
                  <label for="qtd-<%= produto.getId() %>">Qtd:</label>
                  <input id="qtd-<%= produto.getId() %>" type="number" min="1" max="<%= produto.getQuantidade() %>" name="quantidade" value="<%= quantidadeExibida %>" data-auto-cart-input />
                  <span class="cart-stock-note">max. <%= produto.getQuantidade() %></span>
                </form>
                <form action="carrinho" method="post">
                  <input type="hidden" name="acao" value="remover" />
                  <input type="hidden" name="produtoId" value="<%= produto.getId() %>" />
                  <button class="btn btn-danger" type="submit">Remover</button>
                </form>
              </div>
            </div>
          <% } %>

          <div class="cart-summary">
            <h3>Total: <%= moeda.format(total) %></h3>
            <div class="cart-summary-actions">
              <a class="btn btn-outline" href="index.jsp#produtos">Continuar comprando</a>
              <form action="finalizar-compra" method="post">
                <button class="btn btn-accent" type="submit">Finalizar compra</button>
              </form>
            </div>
          </div>
        <% } %>
      </div>
    </section>
  </main>

  <footer class="footer">
    <p>NebulaTech</p>
    <p>Projeto academico de e-commerce | Programacao para Web I</p>
  </footer>

  <script src="${pageContext.request.contextPath}/js/script.js?v=20260601-3"></script>
</body>
</html>
