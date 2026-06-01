<%@page import="model.VendaProduto"%>
<%@page import="model.VendaStatusHistorico"%>
<%@page import="model.Venda"%>
<%@page import="dao.VendaDAO"%>
<%@page import="java.util.List"%>
<%@page import="java.text.NumberFormat"%>
<%@page import="java.time.format.DateTimeFormatter"%>
<%@page import="java.util.Locale"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%!
    private String texto(String valor) {
        return valor == null ? "" : valor;
    }

    private String selected(String atual, String valor) {
        return valor.equals(atual) ? "selected" : "";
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
    VendaDAO vendaDAO = new VendaDAO();
    List<Venda> vendas = vendaDAO.listarTodas();
    NumberFormat moeda = NumberFormat.getCurrencyInstance(new Locale("pt", "BR"));
    DateTimeFormatter dataHora = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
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
  <title>NebulaTech | Pedidos</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=20260601-4" />
</head>
<body>
  <%@ include file="/WEB-INF/jspf/header.jspf" %>

  <main class="section">
    <div class="section-head">
      <h2>Gerenciamento de pedidos</h2>
      <p>Acompanhe compras, itens comprados, cliente e status operacional.</p>
    </div>

    <% if (erro != null) { %><p class="message"><%= erro %></p><% } %>
    <% if (sucesso != null) { %><p class="message message-success"><%= sucesso %></p><% } %>

    <div class="box table-box">
      <table class="admin-table orders-table">
        <thead>
          <tr>
            <th>Pedido</th>
            <th>Cliente</th>
            <th>Itens</th>
            <th>Total</th>
            <th>Status</th>
            <th>Relatorio</th>
            <th>Atualizar</th>
            <th>Remover</th>
          </tr>
        </thead>
        <tbody>
          <% if (vendas.isEmpty()) { %>
            <tr><td colspan="8">Nenhum pedido registrado ainda.</td></tr>
          <% } %>
          <% for (Venda venda : vendas) { %>
            <tr>
              <td>
                <strong>#<%= venda.getId() %></strong><br>
                <span class="muted"><%= venda.getDataHora().format(dataHora) %></span>
              </td>
              <td>
                <%= texto(venda.getUsuarioNome()) %><br>
                <span class="muted"><%= texto(venda.getUsuarioEmail()) %></span>
              </td>
              <td>
                <ul class="order-items">
                  <% for (VendaProduto item : venda.getItens()) { %>
                    <li><%= item.getQuantidade() %>x <%= texto(item.getProdutoDescricao()) %></li>
                  <% } %>
                </ul>
              </td>
              <td><strong><%= moeda.format(venda.getTotal()) %></strong></td>
              <td><span class="status-badge status-<%= texto(venda.getStatus()).toLowerCase() %>"><%= venda.getStatus() %></span></td>
              <td><button class="btn btn-outline" type="button" data-open-order="pedido-<%= venda.getId() %>">Ver detalhes</button></td>
              <td>
                <form action="pedidos" method="post" class="inline-form">
                  <input type="hidden" name="acao" value="status" />
                  <input type="hidden" name="id" value="<%= venda.getId() %>" />
                  <select name="status">
                    <option value="PENDENTE" <%= selected(venda.getStatus(), "PENDENTE") %>>Pendente</option>
                    <option value="PAGO" <%= selected(venda.getStatus(), "PAGO") %>>Pago</option>
                    <option value="PROCESSANDO" <%= selected(venda.getStatus(), "PROCESSANDO") %>>Processando</option>
                    <option value="ENVIADO" <%= selected(venda.getStatus(), "ENVIADO") %>>Enviado</option>
                    <option value="ENTREGUE" <%= selected(venda.getStatus(), "ENTREGUE") %>>Entregue</option>
                    <option value="CANCELADO" <%= selected(venda.getStatus(), "CANCELADO") %>>Cancelado</option>
                  </select>
                  <button class="btn btn-primary" type="submit">Salvar</button>
                </form>
              </td>
              <td>
                <form action="pedidos" method="post" data-confirm-title="Remover pedido?" data-confirm-message="Esta acao remove o pedido e seus itens do gerenciamento administrativo. Use somente para corrigir registros cadastrados por engano." data-confirm-button="Remover pedido">
                  <input type="hidden" name="acao" value="excluir" />
                  <input type="hidden" name="id" value="<%= venda.getId() %>" />
                  <button class="btn btn-danger" type="submit">Remover</button>
                </form>
              </td>
            </tr>
          <% } %>
        </tbody>
      </table>
    </div>

    <% for (Venda venda : vendas) { %>
      <div id="pedido-<%= venda.getId() %>" class="modal-overlay order-report-overlay hidden" data-order-report>
        <section class="modal-box order-report-box">
          <div class="order-report-head">
            <div>
              <span class="danger-eyebrow order-eyebrow">Relatorio do pedido</span>
              <h3>Pedido #<%= venda.getId() %></h3>
              <p><%= venda.getDataHora().format(dataHora) %></p>
            </div>
            <button class="btn btn-outline" type="button" data-close-order>Fechar</button>
          </div>

          <div class="order-summary-grid">
            <div>
              <span>Cliente</span>
              <strong><%= texto(venda.getUsuarioNome()) %></strong>
              <small><%= texto(venda.getUsuarioEmail()) %></small>
            </div>
            <div>
              <span>Status</span>
              <strong><%= texto(venda.getStatus()) %></strong>
            </div>
            <div>
              <span>Total</span>
              <strong><%= moeda.format(venda.getTotal()) %></strong>
            </div>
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

                      <div class="snapshot-disabled-actions">
                        <button class="btn btn-primary" type="button" disabled>Adicionar ao carrinho</button>
                        <button class="btn btn-accent" type="button" disabled>Comprar agora</button>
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
                    <p class="muted">Registro preservado com os dados salvos na finalizacao da compra.</p>
                  </section>
                </div>
              </article>
            <% } %>
          </div>

          <section class="order-history-box">
            <h4>Linha do tempo do pedido</h4>
            <% if (venda.getHistoricoStatus().isEmpty()) { %>
              <p class="muted">Nenhuma alteracao de status registrada.</p>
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
    <% } %>
  </main>

  <script src="${pageContext.request.contextPath}/js/script.js?v=20260601-4"></script>
</body>
</html>
