<%@page import="model.Usuario"%>
<%@page import="dao.UsuarioDAO"%>
<%@page import="java.util.List"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%!
    private String texto(String valor) {
        return valor == null ? "" : valor;
    }
%>
<%
    UsuarioDAO usuarioDAO = new UsuarioDAO();
    List<Usuario> usuarios = usuarioDAO.listarTodos();
    Usuario editando = null;
    if (request.getParameter("id") != null) {
        editando = usuarioDAO.buscarPorId(Integer.parseInt(request.getParameter("id")));
    }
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
  <title>NebulaTech | Usuarios</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=20260531-2" />
</head>
<body>
  <%@ include file="/WEB-INF/jspf/header.jspf" %>

  <main class="section">
    <div class="section-head">
      <h2>CRUD de usuarios</h2>
      <p>Gerencie clientes e administradores.</p>
    </div>

    <% if (erro != null) { %><p class="message"><%= erro %></p><% } %>
    <% if (sucesso != null) { %><p class="message message-success"><%= sucesso %></p><% } %>

    <div class="box admin-form">
      <h3><%= editando == null ? "Novo usuario" : "Editar usuario" %></h3>
      <form action="usuarios" method="post">
        <input type="hidden" name="acao" value="<%= editando == null ? "inserir" : "atualizar" %>" />
        <input type="hidden" name="id" value="<%= editando == null ? 0 : editando.getId() %>" />

        <div class="form-grid">
          <div class="field"><label for="nome">Nome</label><input id="nome" name="nome" value="<%= editando == null ? "" : texto(editando.getNome()) %>" required /></div>
          <div class="field"><label for="sobrenome">Sobrenome</label><input id="sobrenome" name="sobrenome" value="<%= editando == null ? "" : texto(editando.getSobrenome()) %>" /></div>
          <div class="field"><label for="email">E-mail</label><input id="email" name="email" type="email" value="<%= editando == null ? "" : texto(editando.getEmail()) %>" required /></div>
          <div class="field"><label for="login">Login</label><input id="login" name="login" value="<%= editando == null ? "" : texto(editando.getLogin()) %>" /></div>
          <div class="field field-full"><label for="endereco">Endereco</label><input id="endereco" name="endereco" value="<%= editando == null ? "" : texto(editando.getEndereco()) %>" required /></div>
          <div class="field"><label for="telefone">Telefone</label><input id="telefone" name="telefone" value="<%= editando == null ? "" : texto(editando.getTelefone()) %>" /></div>
          <div class="field"><label for="senha">Senha</label><input id="senha" name="senha" value="<%= editando == null ? "" : texto(editando.getSenha()) %>" required /></div>
          <div class="field checkbox-admin">
            <label class="checkbox-line">
              <input type="checkbox" name="administrador" value="true" <%= editando != null && editando.isAdministrador() ? "checked" : "" %> />
              <span>Administrador</span>
            </label>
          </div>
        </div>

        <button class="btn btn-primary" type="submit">Salvar usuario</button>
        <% if (editando != null) { %><a class="btn btn-outline" href="usuarios.jsp">Cancelar edicao</a><% } %>
      </form>
    </div>

    <div class="box table-box">
      <h3>Usuarios cadastrados</h3>
      <table class="admin-table">
        <thead>
          <tr><th>ID</th><th>Nome</th><th>E-mail</th><th>Login</th><th>Admin</th><th>Acoes</th></tr>
        </thead>
        <tbody>
          <% for (Usuario usuario : usuarios) { %>
            <tr>
              <td><%= usuario.getId() %></td>
              <td><%= texto(usuario.getNome()) %> <%= texto(usuario.getSobrenome()) %></td>
              <td><%= texto(usuario.getEmail()) %></td>
              <td><%= texto(usuario.getLogin()) %></td>
              <td><%= usuario.isAdministrador() ? "Sim" : "Nao" %></td>
              <td class="actions-cell">
                <a class="btn btn-outline" href="usuarios.jsp?id=<%= usuario.getId() %>">Editar</a>
                <form action="usuarios" method="post">
                  <input type="hidden" name="acao" value="excluir" />
                  <input type="hidden" name="id" value="<%= usuario.getId() %>" />
                  <button class="btn btn-danger" type="submit">Excluir</button>
                </form>
              </td>
            </tr>
          <% } %>
        </tbody>
      </table>
    </div>
  </main>
</body>
</html>
