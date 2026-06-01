<%@page import="model.Categoria"%>
<%@page import="model.Produto"%>
<%@page import="model.ProdutoImagem"%>
<%@page import="dao.CategoriaDAO"%>
<%@page import="dao.ProdutoDAO"%>
<%@page import="java.util.List"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%!
    private String texto(String valor) {
        return valor == null ? "" : valor;
    }

    private String galeriaDados(Produto produto) {
        if (produto == null || produto.getGaleria() == null || produto.getGaleria().isEmpty()) {
            return "";
        }
        StringBuilder dados = new StringBuilder();
        for (ProdutoImagem imagem : produto.getGaleria()) {
            dados.append(imagem.getUrl())
                    .append("|")
                    .append(imagem.getPosicaoX())
                    .append("|")
                    .append(imagem.getPosicaoY())
                    .append("|")
                    .append(imagem.getZoom())
                    .append("\n");
        }
        return dados.toString().trim();
    }

    private String imagemSrc(String imagem, HttpServletRequest request) {
        if (imagem == null || imagem.isBlank()) {
            return "";
        }
        if (imagem.startsWith("http://") || imagem.startsWith("https://") || imagem.startsWith("/")) {
            return imagem;
        }
        return request.getContextPath() + "/" + imagem;
    }
%>
<%
    ProdutoDAO produtoDAO = new ProdutoDAO();
    CategoriaDAO categoriaDAO = new CategoriaDAO();
    List<Produto> produtos = produtoDAO.listarTodos();
    List<Categoria> categorias = categoriaDAO.listarTodas();
    Produto editando = null;
    if (request.getParameter("id") != null) {
        editando = produtoDAO.buscarPorId(Integer.parseInt(request.getParameter("id")));
    }
    String erro = (String) session.getAttribute("erro");
    String sucesso = (String) session.getAttribute("sucesso");
    Object forcarExclusaoProdutoId = session.getAttribute("forcarExclusaoProdutoId");
    String forcarExclusaoProdutoNome = (String) session.getAttribute("forcarExclusaoProdutoNome");
    session.removeAttribute("erro");
    session.removeAttribute("sucesso");
    session.removeAttribute("forcarExclusaoProdutoId");
    session.removeAttribute("forcarExclusaoProdutoNome");
%>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>NebulaTech | Produtos</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=20260531-2" />
</head>
<body>
  <%@ include file="/WEB-INF/jspf/header.jspf" %>

  <main class="section">
    <div class="section-head">
      <h2>CRUD de produtos</h2>
      <p>Gerencie o catalogo exibido na pagina inicial.</p>
    </div>

    <% if (erro != null) { %><p class="message"><%= erro %></p><% } %>
    <% if (sucesso != null) { %><p class="message message-success"><%= sucesso %></p><% } %>

    <div class="box admin-form">
      <h3><%= editando == null ? "Novo produto" : "Editar produto" %></h3>
      <form action="produtos" method="post">
        <input type="hidden" name="acao" value="<%= editando == null ? "inserir" : "atualizar" %>" />
        <input type="hidden" name="id" value="<%= editando == null ? 0 : editando.getId() %>" />

        <div class="form-grid">
          <div class="field">
            <label for="descricao">Descricao</label>
            <input id="descricao" name="descricao" value="<%= editando == null ? "" : texto(editando.getDescricao()) %>" required />
          </div>
          <div class="field">
            <label for="preco">Preco</label>
            <input id="preco" name="preco" type="text" value="<%= editando == null ? "" : editando.getPreco() %>" required />
          </div>
          <div class="field">
            <label for="quantidade">Quantidade</label>
            <input id="quantidade" name="quantidade" type="number" min="0" value="<%= editando == null ? 0 : editando.getQuantidade() %>" required />
          </div>
          <div class="field">
            <label for="categoriaId">Categoria</label>
            <select id="categoriaId" name="categoriaId">
              <option value="0">Sem categoria</option>
              <% for (Categoria categoria : categorias) { %>
                <option value="<%= categoria.getId() %>" <%= editando != null && editando.getCategoriaId() == categoria.getId() ? "selected" : "" %>><%= categoria.getDescricao() %></option>
              <% } %>
            </select>
          </div>
          <div class="field field-full">
            <label>Galeria do produto</label>
            <input id="galeria-upload" type="file" accept="image/*" multiple hidden />
            <textarea id="galeria-dados" name="galeriaDados" hidden><%= galeriaDados(editando) %></textarea>

            <div class="gallery-manager" data-upload-url="${pageContext.request.contextPath}/admin/upload-imagem-produto">
              <div class="gallery-toolbar">
                <button class="btn btn-primary" type="button" id="adicionar-imagens-galeria">Adicionar imagens</button>
                <span class="field-tip">Arraste para ordenar. Clique na imagem para definir qual parte aparece para o cliente.</span>
              </div>

              <div id="gallery-preview-list" class="gallery-preview-list">
                <% if (editando != null && editando.getGaleria() != null) { %>
                  <% for (ProdutoImagem imagem : editando.getGaleria()) { %>
                    <article class="gallery-preview-item" draggable="true" data-url="<%= imagem.getUrl() %>" data-x="<%= imagem.getPosicaoX() %>" data-y="<%= imagem.getPosicaoY() %>" data-zoom="<%= imagem.getZoom() %>">
                      <img src="<%= imagemSrc(imagem.getUrl(), request) %>" style="object-position: <%= imagem.getObjectPosition() %>; transform-origin: <%= imagem.getObjectPosition() %>; transform: <%= imagem.getTransform() %>" alt="Imagem do produto" />
                      <div class="gallery-preview-actions">
                        <button type="button" class="gallery-remove" aria-label="Remover imagem">X</button>
                        <button type="button" class="gallery-edit" aria-label="Editar enquadramento">Ajustar</button>
                      </div>
                    </article>
                  <% } %>
                <% } %>
              </div>
            </div>
          </div>
          <div class="field field-full">
            <label for="resumo">Resumo</label>
            <textarea id="resumo" name="resumo"><%= editando == null ? "" : texto(editando.getResumo()) %></textarea>
          </div>
          <div class="field field-full">
            <label for="especificacoes">Especificacoes</label>
            <textarea id="especificacoes" name="especificacoes" placeholder="Use uma especificacao por linha. Ex:&#10;Memoria: 8 GB&#10;Conexao: USB-C&#10;Garantia: 12 meses"><%= editando == null ? "" : texto(editando.getEspecificacoes()) %></textarea>
          </div>
        </div>

        <button class="btn btn-primary" type="submit">Salvar produto</button>
        <% if (editando != null) { %><a class="btn btn-outline" href="produtos.jsp">Cancelar edicao</a><% } %>
      </form>
    </div>

    <div class="box table-box">
      <h3>Produtos cadastrados</h3>
      <table class="admin-table">
        <thead>
          <tr><th>ID</th><th>Descricao</th><th>Preco</th><th>Estoque</th><th>Categoria</th><th>Acoes</th></tr>
        </thead>
        <tbody>
          <% for (Produto produto : produtos) { %>
            <tr>
              <td><%= produto.getId() %></td>
              <td><%= produto.getDescricao() %></td>
              <td>R$ <%= produto.getPreco() %></td>
              <td><%= produto.getQuantidade() %></td>
              <td><%= texto(produto.getCategoriaDescricao()) %></td>
              <td class="actions-cell">
                <a class="btn btn-outline" href="produtos.jsp?id=<%= produto.getId() %>">Editar</a>
                <form action="produtos" method="post" data-confirm-title="Excluir produto?" data-confirm-message="O produto sera removido do catalogo. Vendas antigas continuam preservadas pelo snapshot salvo no historico." data-confirm-button="Excluir produto">
                  <input type="hidden" name="acao" value="excluir" />
                  <input type="hidden" name="id" value="<%= produto.getId() %>" />
                  <button class="btn btn-danger" type="submit">Excluir</button>
                </form>
              </td>
            </tr>
          <% } %>
        </tbody>
      </table>
    </div>
  </main>

  <% if (forcarExclusaoProdutoId != null) { %>
    <div class="modal-overlay">
      <div class="modal-box force-delete-box">
        <span class="danger-eyebrow">Exclusao bloqueada</span>
        <h3>Forcar exclusao do produto?</h3>
        <p>
          O produto <strong><%= texto(forcarExclusaoProdutoNome) %></strong> possui vinculo com venda.
          Como a venda guarda um snapshot do produto, a exclusao forcada remove o cadastro atual sem apagar o historico da compra.
        </p>

        <div class="force-delete-actions">
          <a class="btn btn-outline" href="produtos.jsp">Cancelar</a>
          <form action="produtos" method="post">
            <input type="hidden" name="acao" value="excluirForcado" />
            <input type="hidden" name="id" value="<%= forcarExclusaoProdutoId %>" />
            <button class="btn btn-danger btn-danger-strong" type="submit" style="background:#e11d48; border:1px solid #fb7185; color:#ffffff;">Forcar exclusao</button>
          </form>
        </div>
      </div>
    </div>
  <% } %>

  <div id="gallery-crop-modal" class="modal-overlay hidden">
    <div class="modal-box crop-modal-box">
      <h3>Enquadramento exibido ao cliente</h3>
      <p class="muted">A imagem original continua inteira. Este ajuste escolhe qual parte aparece no card, miniatura e carrossel.</p>
      <div class="crop-preview">
        <img id="crop-preview-image" src="" alt="Previa do recorte" />
        <div class="crop-guide"></div>
        <span class="crop-focus-dot" id="crop-focus-dot"></span>
      </div>
      <div class="field">
        <label for="crop-zoom">Zoom</label>
        <input id="crop-zoom" type="range" min="100" max="300" value="100" />
      </div>
      <div class="field">
        <label for="crop-x">Posicao horizontal</label>
        <input id="crop-x" type="range" min="0" max="100" value="50" />
      </div>
      <div class="field">
        <label for="crop-y">Posicao vertical</label>
        <input id="crop-y" type="range" min="0" max="100" value="50" />
      </div>
      <div class="product-actions">
        <button class="btn btn-primary" type="button" id="salvar-recorte-galeria">Aplicar</button>
        <button class="btn btn-outline" type="button" id="fechar-recorte-galeria">Cancelar</button>
      </div>
    </div>
  </div>

  <script src="${pageContext.request.contextPath}/js/script.js?v=20260531-4"></script>
</body>
</html>
