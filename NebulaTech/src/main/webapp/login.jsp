<%@page import="model.Usuario"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogado");
    String ultimoLogin = "";
    if (request.getCookies() != null) {
        for (jakarta.servlet.http.Cookie cookie : request.getCookies()) {
            if ("nebulatech_ultimo_login".equals(cookie.getName())) {
                ultimoLogin = cookie.getValue();
                break;
            }
        }
    }
    String erro = (String) request.getAttribute("erro");
    if (erro == null) {
        erro = (String) session.getAttribute("erro");
        session.removeAttribute("erro");
    }
    String sucesso = (String) session.getAttribute("sucesso");
    session.removeAttribute("sucesso");
%>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>NebulaTech | Login</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=20260531-2" />
</head>
<body data-page="login">
  <%@ include file="/WEB-INF/jspf/header.jspf" %>

  <main class="page-center">
    <section class="auth-section">
      <div class="section-head center">
        <h2>Entrar</h2>
        <p>Acesse sua conta de cliente ou administrador.</p>
      </div>

      <div class="box auth-box">
        <form id="form-login" action="login" method="post">
          <div class="field">
            <label for="emailLogin">E-mail ou login</label>
            <input type="text" id="emailLogin" name="email" value="<%= ultimoLogin %>" placeholder="Digite seu e-mail ou login" required />
          </div>

          <div class="field">
            <label for="senhaUsuario">Senha</label>
            <input type="password" id="senhaUsuario" name="senha" placeholder="Digite sua senha" required />
          </div>

          <button type="submit" class="btn btn-primary w-full">Entrar</button>
          <% if (erro != null) { %><p class="message"><%= erro %></p><% } %>
          <% if (sucesso != null) { %><p class="message message-success"><%= sucesso %></p><% } %>
        </form>

        <div class="auth-links">
          <p>Nao possui conta?</p>
          <a href="cadastro.jsp" class="btn btn-outline">Criar cadastro</a>
        </div>
      </div>
    </section>
  </main>

  <footer class="footer">
    <p>NebulaTech</p>
    <p>Projeto academico de e-commerce | Programacao para Web I</p>
  </footer>

  <script src="${pageContext.request.contextPath}/js/script.js?v=20260531-4"></script>
</body>
</html>
