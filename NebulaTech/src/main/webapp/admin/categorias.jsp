<%@page import="model.Categoria"%>
<%@page import="dao.CategoriaDAO"%>
<%@page import="java.util.List"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%!
    private String texto(String valor) {
        return valor == null ? "" : valor;
    }
%>
<%
    CategoriaDAO categoriaDAO = new CategoriaDAO();
    List<Categoria> categorias = categoriaDAO.listarTodas();
    Categoria editando = null;
    if (request.getParameter("id") != null) {
        editando = categoriaDAO.buscarPorId(Integer.parseInt(request.getParameter("id")));
    }
    String erro = (String) session.getAttribute("erro");
    String sucesso = (String) session.getAttribute("sucesso");
    Object forcarExclusaoCategoriaId = session.getAttribute("forcarExclusaoCategoriaId");
    String forcarExclusaoCategoriaNome = (String) session.getAttribute("forcarExclusaoCategoriaNome");
    session.removeAttribute("erro");
    session.removeAttribute("sucesso");
    session.removeAttribute("forcarExclusaoCategoriaId");
    session.removeAttribute("forcarExclusaoCategoriaNome");
%>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>NebulaTech | Categorias</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=20260531-2" />
</head>
<body>
  <%@ include file="/WEB-INF/jspf/header.jspf" %>

  <main class="section">
    <div class="section-head">
      <h2>CRUD de categorias</h2>
      <p>Cadastre categorias para organizar produtos e alimentar o filtro da loja.</p>
    </div>

    <% if (erro != null) { %><p class="message"><%= erro %></p><% } %>
    <% if (sucesso != null) { %><p class="message message-success"><%= sucesso %></p><% } %>

    <div class="box admin-form">
      <h3><%= editando == null ? "Nova categoria" : "Editar categoria" %></h3>
      <form action="categorias" method="post">
        <input type="hidden" name="acao" value="<%= editando == null ? "inserir" : "atualizar" %>" />
        <input type="hidden" name="id" value="<%= editando == null ? 0 : editando.getId() %>" />

        <div class="form-grid">
          <div class="field">
            <label for="descricao">Descricao</label>
            <input id="descricao" name="descricao" value="<%= editando == null ? "" : texto(editando.getDescricao()) %>" required />
          </div>
        </div>

        <button class="btn btn-primary" type="submit">Salvar categoria</button>
        <% if (editando != null) { %><a class="btn btn-outline" href="categorias.jsp">Cancelar edicao</a><% } %>
      </form>
    </div>

    <div class="box table-box">
      <h3>Categorias cadastradas</h3>
      <table class="admin-table">
        <thead>
          <tr><th>ID</th><th>Descricao</th><th>Acoes</th></tr>
        </thead>
        <tbody>
          <% for (Categoria categoria : categorias) { %>
            <tr>
              <td><%= categoria.getId() %></td>
              <td><%= categoria.getDescricao() %></td>
              <td class="actions-cell">
                <a class="btn btn-outline" href="categorias.jsp?id=<%= categoria.getId() %>">Editar</a>
                <form action="categorias" method="post" data-confirm-title="Excluir categoria?" data-confirm-message="A categoria sera removida se nao houver produtos vinculados. Se houver dependencias, o sistema vai oferecer a exclusao forcada." data-confirm-button="Excluir categoria">
                  <input type="hidden" name="acao" value="excluir" />
                  <input type="hidden" name="id" value="<%= categoria.getId() %>" />
                  <button class="btn btn-danger" type="submit">Excluir</button>
                </form>
              </td>
            </tr>
          <% } %>
        </tbody>
      </table>
    </div>
  </main>

  <% if (forcarExclusaoCategoriaId != null) { %>
    <div class="modal-overlay">
      <div class="modal-box force-delete-box">
        <span class="danger-eyebrow">Exclusao bloqueada</span>
        <h3>Forcar exclusao da categoria?</h3>
        <p>
          A categoria <strong><%= texto(forcarExclusaoCategoriaNome) %></strong> possui produtos vinculados.
          A exclusao forcada remove a categoria e deixa esses produtos como <strong>Sem categoria</strong>.
        </p>

        <div class="force-delete-actions">
          <a class="btn btn-outline" href="categorias.jsp">Cancelar</a>
          <form action="categorias" method="post">
            <input type="hidden" name="acao" value="excluirForcado" />
            <input type="hidden" name="id" value="<%= forcarExclusaoCategoriaId %>" />
            <button class="btn btn-danger btn-danger-strong" type="submit" style="background:#e11d48; border:1px solid #fb7185; color:#ffffff;">Forcar exclusao</button>
          </form>
        </div>
      </div>
    </div>
  <% } %>

  <script src="${pageContext.request.contextPath}/js/script.js?v=20260531-4"></script>
</body>
</html>
