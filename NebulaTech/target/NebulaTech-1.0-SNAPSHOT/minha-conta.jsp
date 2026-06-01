<%@page import="model.Usuario"%>
<%@page import="model.Venda"%>
<%@page import="model.VendaProduto"%>
<%@page import="model.VendaStatusHistorico"%>
<%@page import="dao.VendaDAO"%>
<%@page import="java.text.NumberFormat"%>
<%@page import="java.time.format.DateTimeFormatter"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Locale"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%!
    private String texto(String valor) {
        return valor == null ? "" : valor;
    }

    private String especificacoesHtml(String valor) {
        if (valor == null || valor.isBlank()) {
            return "<span class=\"muted\">Sem especificacoes registradas no momento da venda.</span>";
        }
        StringBuilder html = new StringBuilder("<ul class=\"order-spec-list\">");
        for (String linha : valor.split("\\r?\\n")) {
            if (!linha.trim().isEmpty()) {
                html.append("<li>").append(linha.trim()).append("</li>");
            }
        }
        html.append("</ul>");
        return html.toString();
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
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogado");
    if (usuario == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    String erro = (String) session.getAttribute("erro");
    String sucesso = (String) session.getAttribute("sucesso");
    session.removeAttribute("erro");
    session.removeAttribute("sucesso");
    List<Venda> minhasCompras = new VendaDAO().listarPorUsuario(usuario.getId());
    NumberFormat moeda = NumberFormat.getCurrencyInstance(new Locale("pt", "BR"));
    DateTimeFormatter dataHora = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
%>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>NebulaTech | Minha conta</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=20260601-4" />
</head>
<body data-page="minha-conta">
  <%@ include file="/WEB-INF/jspf/header.jspf" %>

  <main class="section account-page">
    <div class="section-head">
      <h2>Minha conta</h2>
      <p>Acompanhe suas compras e abra os dados pessoais apenas quando precisar alterar algo.</p>
    </div>

    <% if (erro != null) { %><p class="message"><%= erro %></p><% } %>
    <% if (sucesso != null) { %><p class="message message-success"><%= sucesso %></p><% } %>

    <details class="account-settings-collapse">
      <summary>
        <span>
          <strong>Gerenciar dados pessoais</strong>
          <small>Alterar cadastro, senha ou excluir conta</small>
        </span>
        <span class="meta-badge">Abrir</span>
      </summary>

      <div class="account-layout">
      <section class="box account-card">
        <div class="account-card-head">
          <div>
          <span class="account-eyebrow"><%= usuario.isAdministrador() ? "Administrador" : "Cliente" %></span>
            <h3>Dados pessoais</h3>
          </div>
          <span class="account-id">ID #<%= usuario.getId() %></span>
        </div>

        <form action="minha-conta" method="post">
          <input type="hidden" name="acao" value="atualizar" />

          <div class="form-grid">
            <div class="field">
              <label for="nome">Nome</label>
              <input id="nome" name="nome" value="<%= texto(usuario.getNome()) %>" required />
            </div>

            <div class="field">
              <label for="sobrenome">Sobrenome</label>
              <input id="sobrenome" name="sobrenome" value="<%= texto(usuario.getSobrenome()) %>" />
            </div>

            <div class="field">
              <label for="email">E-mail</label>
              <input id="email" name="email" type="email" value="<%= texto(usuario.getEmail()) %>" required />
            </div>

            <div class="field">
              <label for="login">Login</label>
              <input id="login" name="login" value="<%= texto(usuario.getLogin()) %>" />
            </div>

            <div class="field">
              <label for="telefone">Telefone</label>
              <input id="telefone" name="telefone" value="<%= texto(usuario.getTelefone()) %>" />
            </div>

            <div class="field">
              <label for="senha">Nova senha</label>
              <input id="senha" name="senha" type="password" placeholder="Deixe em branco para manter a atual" />
            </div>

            <div class="field field-full">
              <label for="endereco">Endereco</label>
              <input id="endereco" name="endereco" value="<%= texto(usuario.getEndereco()) %>" required />
            </div>
          </div>

          <div class="account-actions">
            <button class="btn btn-primary" type="submit">Salvar alteracoes</button>
            <a class="btn btn-outline" href="<%= usuario.isAdministrador() ? "admin/painel.jsp" : "index.jsp" %>"><%= usuario.isAdministrador() ? "Voltar ao painel" : "Voltar para loja" %></a>
          </div>
        </form>
      </section>

      <aside class="box account-danger">
        <h3>Excluir cadastro</h3>
        <p>
          Esta acao remove seu usuario do sistema e encerra sua sessao.
          Compras ja finalizadas continuam salvas para controle da loja.
        </p>

        <form action="minha-conta" method="post" data-confirm-title="Excluir cadastro?" data-confirm-message="Esta acao remove seu usuario do sistema e encerra sua sessao. Compras ja finalizadas continuam salvas para controle da loja." data-confirm-button="Excluir cadastro">
          <input type="hidden" name="acao" value="excluir" />
          <button class="btn btn-danger" type="submit">Excluir minha conta</button>
        </form>
      </aside>
      </div>
    </details>

    <section class="box account-orders">
      <div class="account-card-head">
        <div>
          <span class="account-eyebrow">Historico</span>
          <h3>Minhas compras</h3>
        </div>
        <span class="account-id"><%= minhasCompras.size() %> pedido(s)</span>
      </div>

      <% if (usuario.isAdministrador()) { %>
        <p class="muted">Administradores visualizam os pedidos completos pela area administrativa.</p>
        <a class="btn btn-primary" href="admin/pedidos.jsp">Abrir gerenciamento de pedidos</a>
      <% } else if (minhasCompras.isEmpty()) { %>
        <p class="muted">Voce ainda nao possui compras finalizadas.</p>
      <% } else { %>
        <table class="admin-table orders-table">
          <thead>
            <tr>
              <th>Pedido</th>
              <th>Itens</th>
              <th>Total</th>
              <th>Status</th>
              <th>Detalhes</th>
            </tr>
          </thead>
          <tbody>
            <%
              int numeroCompraCliente = 1;
              for (Venda venda : minhasCompras) {
            %>
              <tr>
                <td>
                  <strong>Pedido #<%= numeroCompraCliente %></strong><br>
                  <span class="muted"><%= venda.getDataHora().format(dataHora) %></span>
                </td>
                <td>
                  <ul class="order-items">
                    <% for (VendaProduto item : venda.getItens()) { %>
                      <li><%= item.getQuantidade() %>x <%= texto(item.getProdutoDescricao()) %></li>
                    <% } %>
                  </ul>
                </td>
                <td><strong><%= moeda.format(venda.getTotal()) %></strong></td>
                <td><span class="status-badge status-<%= texto(venda.getStatus()).toLowerCase() %>"><%= texto(venda.getStatus()) %></span></td>
                <td><button class="btn btn-outline" type="button" data-open-order="cliente-pedido-<%= numeroCompraCliente %>">Ver compra</button></td>
              </tr>
            <%
                numeroCompraCliente++;
              }
            %>
          </tbody>
        </table>
      <% } %>
    </section>

    <%
      int numeroModalCliente = 1;
      for (Venda venda : minhasCompras) {
    %>
      <div id="cliente-pedido-<%= numeroModalCliente %>" class="modal-overlay order-report-overlay hidden" data-order-report>
        <section class="modal-box order-report-box">
          <div class="order-report-head">
            <div>
              <span class="danger-eyebrow order-eyebrow">Detalhes da compra</span>
              <h3>Pedido #<%= numeroModalCliente %></h3>
              <p><%= venda.getDataHora().format(dataHora) %></p>
            </div>
            <button class="btn btn-outline" type="button" data-close-order>Fechar</button>
          </div>

          <div class="order-summary-grid">
            <div><span>Status atual</span><strong><%= texto(venda.getStatus()) %></strong></div>
            <div><span>Total</span><strong><%= moeda.format(venda.getTotal()) %></strong></div>
            <div><span>Itens</span><strong><%= venda.getItens().size() %></strong></div>
          </div>

          <div class="order-report-items">
            <% for (VendaProduto item : venda.getItens()) { %>
              <%
                String categoriaSnapshot = texto(item.getProdutoCategoria()).isBlank() ? "Sem categoria no momento da venda" : texto(item.getProdutoCategoria());
                String estoqueSnapshot = item.getProdutoEstoqueSnapshot() == null ? "Nao registrado" : item.getProdutoEstoqueSnapshot() + " unidades";
                String imagemSnapshot = imagemSrc(item.getProdutoImagemUrl(), request);
              %>
              <article class="order-report-item order-product-page-snapshot">
                <nav class="snapshot-product-breadcrumb">
                  <span>Inicio</span>
                  <span>Produtos</span>
                  <span><%= categoriaSnapshot %></span>
                  <strong><%= texto(item.getProdutoDescricao()) %></strong>
                </nav>

                <div class="snapshot-product-shell">
                  <div class="snapshot-product-detail-grid">
                    <div class="snapshot-product-gallery-full">
                      <% if (!imagemSnapshot.isBlank()) { %>
                        <img src="<%= imagemSnapshot %>" alt="<%= texto(item.getProdutoDescricao()) %>" />
                      <% } else { %>
                        <div class="snapshot-no-image">Imagem nao registrada no momento da venda</div>
                      <% } %>
                    </div>

                    <div class="snapshot-product-panel-full">
                      <span class="product-category"><%= categoriaSnapshot %></span>
                      <h2><%= texto(item.getProdutoDescricao()) %></h2>
                      <div class="product-meta">
                        <span class="meta-badge">Estoque no momento: <%= estoqueSnapshot %></span>
                        <span class="meta-badge">Comprado: <%= item.getQuantidade() %> un.</span>
                      </div>
                      <div class="price"><%= moeda.format(item.getPreco()) %></div>
                      <p class="product-description"><%= texto(item.getProdutoResumo()) %></p>

                      <div class="snapshot-purchase-strip">
                        <span>Quantidade</span>
                        <div class="quantity-control snapshot-quantity-control" aria-label="Quantidade comprada">
                          <button type="button" disabled>-</button>
                          <strong><%= item.getQuantidade() %></strong>
                          <button type="button" disabled>+</button>
                        </div>
                      </div>
                    </div>
                  </div>
                </div>

                <div class="snapshot-product-info-box">
                  <section class="technical-info snapshot-technical-info">
                    <h3><span>!</span> Informacoes tecnicas</h3>
                    <div class="technical-group">
                      <h4>Especificacoes tecnicas</h4>
                      <%= especificacoesHtml(item.getProdutoEspecificacoes()) %>
                    </div>
                  </section>

                  <section class="product-long-description snapshot-long-description">
                    <h3>Descricao do produto</h3>
                    <h4><%= texto(item.getProdutoDescricao()) %></h4>
                    <p><%= texto(item.getProdutoResumo()) %></p>
                  </section>
                </div>
              </article>
            <% } %>
          </div>

          <section class="order-history-box">
            <h4>Atualizacoes do pedido</h4>
            <% if (venda.getHistoricoStatus().isEmpty()) { %>
              <p class="muted">Nenhuma atualizacao registrada.</p>
            <% } else { %>
              <ol class="order-history-list">
                <% for (VendaStatusHistorico historico : venda.getHistoricoStatus()) { %>
                  <li>
                    <strong><%= texto(historico.getStatusNovo()) %></strong>
                    <span><%= historico.getDataHora().format(dataHora) %></span>
                    <p>
                      <%= historico.getStatusAnterior() == null ? "Status inicial do pedido." : "Alterado de " + texto(historico.getStatusAnterior()) + " para " + texto(historico.getStatusNovo()) + "." %>
                      <%= texto(historico.getObservacao()) %>
                    </p>
                  </li>
                <% } %>
              </ol>
            <% } %>
          </section>
        </section>
      </div>
    <%
        numeroModalCliente++;
      }
    %>
  </main>

  <footer class="footer">
    <p>NebulaTech</p>
    <p>Projeto academico de e-commerce | Programacao para Web I</p>
  </footer>

  <script src="${pageContext.request.contextPath}/js/script.js?v=20260601-4"></script>
</body>
</html>
