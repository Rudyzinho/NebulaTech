<%@page import="model.Usuario"%>
<%@page import="model.Categoria"%>
<%@page import="model.Produto"%>
<%@page import="model.ProdutoImagem"%>
<%@page import="dao.CategoriaDAO"%>
<%@page import="dao.ProdutoDAO"%>
<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.text.NumberFormat"%>
<%@page import="java.util.Locale"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%!
    private String texto(String valor) {
        return valor == null ? "" : valor;
    }

    private int inteiro(String valor) {
        try {
            return Integer.parseInt(valor);
        } catch (Exception e) {
            return 0;
        }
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
    List<Produto> produtos = new ArrayList<>();
    List<Categoria> categorias = new ArrayList<>();
    String busca = request.getParameter("busca") == null ? "" : request.getParameter("busca").trim();
    int categoriaId = inteiro(request.getParameter("categoriaId"));
    String erroBanco = null;
    try {
        categorias = new CategoriaDAO().listarTodas();
        produtos = new ProdutoDAO().pesquisarEmEstoque(busca, categoriaId);
    } catch (Exception e) {
        erroBanco = "Nao foi possivel conectar ao PostgreSQL. Confira usuario, senha e nome do banco em Conexao.java ou nas variaveis NEBULATECH_DB_URL, NEBULATECH_DB_USUARIO e NEBULATECH_DB_SENHA.";
    }
    NumberFormat moeda = NumberFormat.getCurrencyInstance(new Locale("pt", "BR"));
    String erro = (String) session.getAttribute("erro");
    String sucesso = (String) session.getAttribute("sucesso");
    session.removeAttribute("erro");
    session.removeAttribute("sucesso");
%>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>NebulaTech | Inicio</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=20260617-1" />
</head>
<body data-page="home">
  <%@ include file="/WEB-INF/jspf/header.jspf" %>

  <main>
    <section class="hero">
      <div class="hero-content">
        <span class="tag">E-commerce de tecnologia</span>
        <h2>Monte seu setup com uma identidade propria</h2>
        <p>
          Hardware, perifericos e acessorios em um catalogo com busca,
          carrinho, pagamentos e acompanhamento de pedidos.
        </p>
        <a href="#produtos" class="btn btn-primary">Ver produtos</a>
      </div>

      <div class="hero-panel">
        <div class="panel-card">
          <h3>O que voce encontra aqui</h3>
          <ul>
            <li>Placas de video</li>
            <li>Processadores</li>
            <li>Memorias e SSDs</li>
            <li>Perifericos e monitores</li>
          </ul>
        </div>
      </div>
    </section>

    <section id="produtos" class="section">
      <div class="section-head marketplace-head">
        <h2>Catalogo de produtos</h2>
        <p>Encontre componentes e perifericos disponiveis no estoque.</p>
      </div>

      <form class="catalog-filter box" method="get" action="index.jsp#produtos">
        <div class="field">
          <label for="busca">Buscar produto</label>
          <input id="busca" name="busca" value="<%= texto(busca) %>" placeholder="Ex: mouse gamer, ssd 1tb, monitor" />
        </div>
        <div class="field">
          <label for="categoriaId">Categoria</label>
          <select id="categoriaId" name="categoriaId">
            <option value="0">Todas as categorias</option>
            <% for (Categoria categoria : categorias) { %>
              <option value="<%= categoria.getId() %>" <%= categoriaId == categoria.getId() ? "selected" : "" %>><%= categoria.getDescricao() %></option>
            <% } %>
          </select>
        </div>
        <div class="filter-actions">
          <button class="btn btn-primary" type="submit">Buscar</button>
          <a class="btn btn-outline" href="index.jsp#produtos">Limpar</a>
        </div>
      </form>

      <% if (erro != null) { %><p class="message"><%= erro %></p><% } %>
      <% if (sucesso != null) { %><p class="message message-success"><%= sucesso %></p><% } %>

      <div class="products-grid">
        <% if (erroBanco != null) { %>
          <div class="box">
            <p class="message"><%= erroBanco %></p>
          </div>
        <% } else if (produtos.isEmpty()) { %>
          <div class="box">
            <p>Nenhum produto encontrado no momento.</p>
          </div>
        <% } %>

        <% for (Produto produto : produtos) { %>
          <%
              ProdutoImagem imagemPrincipal = produto.getImagemPrincipalObjeto();
              String imagem = imagemSrc(produto.getImagemPrincipal(), request.getContextPath());
          %>
          <article class="product-card">
            <a class="product-link" href="produto?id=<%= produto.getId() %>">
              <div class="product-visual">
                <% if (!imagem.isEmpty()) { %>
                  <img src="<%= imagem %>" style="object-position: <%= imagemPrincipal == null ? "50% 50%" : imagemPrincipal.getObjectPosition() %>; transform-origin: <%= imagemPrincipal == null ? "50% 50%" : imagemPrincipal.getObjectPosition() %>; transform: <%= imagemPrincipal == null ? "scale(1)" : imagemPrincipal.getTransform() %>" alt="<%= produto.getDescricao() %>" />
                <% } else { %>
                  <div class="product-no-image">Imagem nao cadastrada</div>
                <% } %>
              </div>
              <div class="product-content">
                <h3><%= produto.getDescricao() %></h3>
                <% if (!texto(produto.getResumo()).isBlank()) { %>
                  <p class="marketplace-summary"><%= texto(produto.getResumo()) %></p>
                <% } %>
                <div class="price"><%= moeda.format(produto.getPreco()) %> <small>no Pix</small></div>
                <p class="marketplace-stock"><%= produto.getQuantidade() > 0 ? produto.getQuantidade() + " em estoque" : "Sem estoque" %></p>
              </div>
            </a>
            <form class="product-card-actions" action="carrinho" method="post">
              <input type="hidden" name="acao" value="adicionar" />
              <input type="hidden" name="produtoId" value="<%= produto.getId() %>" />
              <input type="hidden" name="quantidade" value="1" />
              <input type="hidden" name="destino" value="inicio" />
              <button class="btn btn-primary w-full" type="submit" <%= produto.getQuantidade() <= 0 ? "disabled" : "" %>>
                Adicionar ao carrinho
              </button>
            </form>
          </article>
        <% } %>
      </div>
    </section>
  </main>

  <footer class="footer">
    <p>NebulaTech</p>
    <p>Projeto academico de e-commerce | Programacao para Web I</p>
  </footer>

  <script src="${pageContext.request.contextPath}/js/script.js?v=20260617-1"></script>
</body>
</html>
