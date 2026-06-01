<%@page import="model.Usuario"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogado");
    String erro = (String) request.getAttribute("erro");
%>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>NebulaTech | Cadastro</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=20260531-2" />
</head>
<body data-page="cadastro">
  <%@ include file="/WEB-INF/jspf/header.jspf" %>

  <main class="register-page">
    <section class="register-wrapper">
      <div class="register-side">
        <span class="register-badge">Cadastro</span>
        <h2>Crie sua conta na NebulaTech</h2>
        <p>
          Cadastre-se para acessar sua area de cliente, acompanhar pedidos
          e finalizar compras com mais rapidez.
        </p>

        <div class="register-benefits">
          <div class="benefit-item"><span>OK</span><p>Gerencie seus pedidos e compras futuras</p></div>
          <div class="benefit-item"><span>OK</span><p>Adicione produtos ao carrinho e conclua compras</p></div>
          <div class="benefit-item"><span>OK</span><p>Acompanhe o status e o historico das compras</p></div>
        </div>
      </div>

      <div class="register-card">
        <div class="register-header">
          <h3>Crie sua conta pessoal</h3>
          <p>Preencha os dados abaixo para realizar seu cadastro.</p>
        </div>

        <form id="form-cadastro" action="cadastro" method="post">
          <div class="register-grid">
            <div class="field">
              <label for="nome">Nome</label>
              <input type="text" id="nome" name="nome" placeholder="Digite seu nome" required />
            </div>

            <div class="field">
              <label for="sobrenome">Sobrenome</label>
              <input type="text" id="sobrenome" name="sobrenome" placeholder="Digite seu sobrenome" />
            </div>

            <div class="field">
              <label for="email">E-mail</label>
              <input type="email" id="email" name="email" placeholder="Digite seu e-mail" required />
            </div>

            <div class="field">
              <label for="confirmarEmail">Confirmar e-mail</label>
              <input type="email" id="confirmarEmail" name="confirmarEmail" placeholder="Digite novamente o e-mail" required />
            </div>

            <div class="field field-full">
              <label for="endereco">Endereco</label>
              <input type="text" id="endereco" name="endereco" placeholder="Digite seu endereco completo" required />
            </div>

            <div class="field">
              <label for="telefone">Celular</label>
              <input type="text" id="telefone" name="telefone" placeholder="(00) 00000-0000" />
            </div>

            <div class="field field-empty"></div>

            <div class="password-row">
              <div class="field password-field">
                <label for="novaSenha">Senha</label>
                <input type="password" id="novaSenha" name="senha" placeholder="Digite sua senha" required />
                <small class="field-tip">Use pelo menos 4 caracteres.</small>
              </div>

              <div class="field password-field">
                <label for="confirmarSenha">Confirmar senha</label>
                <input type="password" id="confirmarSenha" name="confirmarSenha" placeholder="Digite novamente a senha" required />
                <small class="field-tip field-tip-hidden"> </small>
              </div>
            </div>
          </div>

          <div class="register-options">
            <label class="checkbox-line">
              <input type="checkbox" id="novidades" checked />
              <span>Desejo receber novidades e atualizacoes da loja</span>
            </label>
          </div>

          <div class="register-terms">
            Ao criar sua conta, voce declara que leu e aceita os
            <a href="#">Termos de uso</a> e a
            <a href="#">Politica de privacidade</a>.
          </div>

          <button type="submit" class="btn-register">CRIAR CONTA</button>
          <% if (erro != null) { %><p class="message"><%= erro %></p><% } %>
        </form>

        <div class="register-footer">
          <span>Ja possui conta?</span>
          <a href="login.jsp">Entrar agora</a>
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
