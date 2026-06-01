<%@page import="model.Usuario"%>
<%@page import="model.Produto"%>
<%@page import="model.ProdutoImagem"%>
<%@page import="dao.ProdutoDAO"%>
<%@page import="java.text.NumberFormat"%>
<%@page import="java.util.Locale"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%!
    private String texto(String valor) {
        return valor == null ? "" : valor;
    }

    private String imagemSrc(String valor, String contexto) {
        if (valor == null || valor.isBlank()) {
            return "";
        }
        if (valor.startsWith("http://") || valor.startsWith("https://") || valor.startsWith("/")) {
            return valor;
        }
        return contexto + "/" + valor;
    }
%>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogado");
    Produto produto = (Produto) request.getAttribute("produto");
    if (produto == null && request.getParameter("id") != null) {
        try {
            produto = new ProdutoDAO().buscarPorId(Integer.parseInt(request.getParameter("id")));
        } catch (Exception e) {
            produto = null;
        }
    }
    NumberFormat moeda = NumberFormat.getCurrencyInstance(new Locale("pt", "BR"));
    String sucesso = (String) session.getAttribute("sucesso");
    if (sucesso != null) {
        session.removeAttribute("sucesso");
    }
%>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>NebulaTech | Produto</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=20260601-4" />
</head>
<body data-page="produto">
  <%@ include file="/WEB-INF/jspf/header.jspf" %>

  <main class="page-product">
    <section class="section">
      <% if (produto != null) { %>
        <nav class="product-breadcrumb" aria-label="Caminho do produto">
          <a href="index.jsp">Inicio</a>
          <span>></span>
          <a href="index.jsp#produtos">Produtos</a>
          <span>></span>
          <a href="index.jsp?categoriaId=<%= produto.getCategoriaId() %>#produtos"><%= texto(produto.getCategoriaDescricao()).isEmpty() ? "Tecnologia" : texto(produto.getCategoriaDescricao()) %></a>
          <span>></span>
          <strong><%= produto.getDescricao() %></strong>
        </nav>
      <% } %>

      <div class="product-detail-box">
        <% if (produto == null) { %>
          <h2>Produto nao encontrado</h2>
          <p class="product-description">O item solicitado nao existe ou foi removido.</p>
          <a href="index.jsp" class="btn btn-primary">Voltar para a loja</a>
        <% } else { %>
          <%
              java.util.List<ProdutoImagem> imagens = produto.getGaleria();
              String imagemPrincipal = imagemSrc(produto.getImagemPrincipal(), request.getContextPath());
          %>
          <div class="product-detail-grid">
            <div class="product-gallery" data-carousel>
              <div class="product-detail-visual carousel-stage">
                <% if (!imagemPrincipal.isEmpty()) { %>
                  <% for (int i = 0; i < imagens.size(); i++) { %>
                    <img class="carousel-image <%= i == 0 ? "active" : "" %>" src="<%= imagemSrc(imagens.get(i).getUrl(), request.getContextPath()) %>" data-full-src="<%= imagemSrc(imagens.get(i).getUrl(), request.getContextPath()) %>" style="object-position: <%= imagens.get(i).getObjectPosition() %>; transform-origin: <%= imagens.get(i).getObjectPosition() %>; transform: <%= imagens.get(i).getTransform() %>" alt="<%= produto.getDescricao() %> imagem <%= i + 1 %>" />
                  <% } %>
                  <% if (imagens.isEmpty()) { %>
                    <img class="carousel-image active" src="<%= imagemPrincipal %>" alt="<%= produto.getDescricao() %>" />
                  <% } %>
                <% } else { %>
                  <div class="product-no-image">Imagem nao cadastrada</div>
                <% } %>
              </div>

              <% if (imagens.size() > 1) { %>
                <div class="carousel-controls">
                  <button class="btn btn-outline carousel-prev" type="button">Anterior</button>
                  <span class="carousel-counter">1 / <%= imagens.size() %></span>
                  <button class="btn btn-outline carousel-next" type="button">Proxima</button>
                </div>
                <div class="carousel-thumbs">
                  <% for (int i = 0; i < imagens.size(); i++) { %>
                    <button class="carousel-thumb <%= i == 0 ? "active" : "" %>" type="button" data-index="<%= i %>">
                      <img src="<%= imagemSrc(imagens.get(i).getUrl(), request.getContextPath()) %>" style="object-position: <%= imagens.get(i).getObjectPosition() %>; transform-origin: <%= imagens.get(i).getObjectPosition() %>; transform: <%= imagens.get(i).getTransform() %>" alt="Miniatura <%= i + 1 %>" />
                    </button>
                  <% } %>
                </div>
              <% } %>
            </div>

            <div class="product-detail-content">
              <span class="product-category"><%= texto(produto.getCategoriaDescricao()).isEmpty() ? "Tecnologia" : texto(produto.getCategoriaDescricao()) %></span>
              <h2><%= produto.getDescricao() %></h2>

              <div class="product-meta">
                <span class="meta-badge">Estoque: <%= produto.getQuantidade() %></span>
              </div>

              <div class="price"><%= moeda.format(produto.getPreco()) %></div>
              <p class="product-description"><%= texto(produto.getResumo()) %></p>

              <form action="carrinho" method="post">
                <input type="hidden" name="acao" value="adicionar" />
                <input type="hidden" name="produtoId" value="<%= produto.getId() %>" />
                <div class="quantity-control product-quantity-picker">
                  <label for="quantidade-produto">Quantidade</label>
                  <div class="quantity-stepper" data-quantity-stepper>
                    <button type="button" class="quantity-stepper-btn" data-qty-minus aria-label="Diminuir quantidade">-</button>
                    <input type="number" id="quantidade-produto" name="quantidade" min="1" max="<%= produto.getQuantidade() %>" value="1" readonly />
                    <button type="button" class="quantity-stepper-btn" data-qty-plus aria-label="Aumentar quantidade">+</button>
                  </div>
                </div>

                <div class="product-actions">
                  <button class="btn btn-primary" type="submit" name="destino" value="produto">Adicionar ao carrinho</button>
                  <button class="btn btn-accent" type="submit" name="destino" value="carrinho">Comprar agora</button>
                </div>
                <% if (sucesso != null) { %>
                  <p class="message-success product-feedback"><%= sucesso %></p>
                <% } %>
              </form>
            </div>
          </div>
        <% } %>
      </div>

      <% if (produto != null) { %>
        <div class="product-detail-box product-info-box">
          <section class="technical-info">
            <h3>Informacoes tecnicas</h3>

            <% if (!texto(produto.getEspecificacoes()).isBlank()) { %>
              <div class="technical-group">
                <h4>Especificacoes tecnicas</h4>
                <% for (String linha : texto(produto.getEspecificacoes()).split("\\r?\\n")) { %>
                  <% if (!linha.trim().isEmpty()) { %>
                    <%
                        String especificacao = linha.trim();
                        int separador = especificacao.indexOf(":");
                    %>
                    <% if (separador > 0) { %>
                      <p><strong><%= especificacao.substring(0, separador).trim() %>:</strong> <%= especificacao.substring(separador + 1).trim() %></p>
                    <% } else { %>
                      <p><%= especificacao %></p>
                    <% } %>
                  <% } %>
                <% } %>
              </div>
            <% } else { %>
              <p class="muted">Nenhuma especificacao tecnica cadastrada para este produto.</p>
            <% } %>
          </section>

          <section class="product-long-description">
            <h3>Descricao do produto</h3>
            <h4><%= produto.getDescricao() %></h4>
            <p><%= texto(produto.getResumo()).isBlank() ? "Produto cadastrado na loja NebulaTech." : texto(produto.getResumo()) %></p>
          </section>
        </div>
      <% } %>
    </section>
  </main>

  <footer class="footer">
    <p>NebulaTech</p>
    <p>Projeto academico de e-commerce | Programacao para Web I</p>
  </footer>

  <div id="product-image-modal" class="modal-overlay hidden">
    <div class="image-modal-box">
      <button class="image-modal-close" type="button" id="product-image-modal-close">Fechar</button>
      <img id="product-image-modal-img" src="" alt="Imagem completa do produto" />
    </div>
  </div>

  <script src="${pageContext.request.contextPath}/js/script.js?v=20260601-4"></script>
</body>
</html>
