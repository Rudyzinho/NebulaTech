package controller;

import dao.ProdutoDAO;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.LinkedHashMap;
import java.util.Map;
import model.Produto;

@WebServlet("/carrinho")
public class CarrinhoServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        request.setCharacterEncoding("UTF-8");

        String acao = request.getParameter("acao");
        String destino = request.getParameter("destino");
        int produtoId = parseInt(request.getParameter("produtoId"), 0);
        int quantidade = parseInt(request.getParameter("quantidade"), 1);

        Map<Integer, Integer> carrinho = obterCarrinho(request);

        try {
            Produto produto = produtoId > 0 ? new ProdutoDAO().buscarPorId(produtoId) : null;
            int estoque = produto == null ? 0 : Math.max(produto.getQuantidade(), 0);

            if ("adicionar".equals(acao) && produtoId > 0 && produto != null) {
                int atual = carrinho.getOrDefault(produtoId, 0);
                int novaQuantidade = limitarQuantidade(atual + Math.max(quantidade, 1), estoque);
                if (novaQuantidade > 0) {
                    carrinho.put(produtoId, novaQuantidade);
                    request.getSession().setAttribute("sucesso", "Produto adicionado ao carrinho.");
                } else {
                    request.getSession().setAttribute("erro", "Produto sem estoque disponivel.");
                }
            } else if ("atualizar".equals(acao) && produtoId > 0) {
                if (quantidade <= 0 || estoque <= 0) {
                    carrinho.remove(produtoId);
                } else {
                    carrinho.put(produtoId, limitarQuantidade(quantidade, estoque));
                }
            } else if ("remover".equals(acao) && produtoId > 0) {
                carrinho.remove(produtoId);
            }
        } catch (Exception e) {
            request.getSession().setAttribute("erro", "Nao foi possivel atualizar o carrinho.");
        }

        if ("produto".equals(destino) && produtoId > 0) {
            response.sendRedirect(request.getContextPath() + "/produto.jsp?id=" + produtoId);
        } else if ("inicio".equals(destino)) {
            response.sendRedirect(request.getContextPath() + "/index.jsp#produtos");
        } else {
            response.sendRedirect(request.getContextPath() + "/carrinho.jsp");
        }
    }

    @SuppressWarnings("unchecked")
    private Map<Integer, Integer> obterCarrinho(HttpServletRequest request) {
        Object valor = request.getSession().getAttribute("carrinho");
        if (valor instanceof Map<?, ?>) {
            return (Map<Integer, Integer>) valor;
        }

        Map<Integer, Integer> carrinho = new LinkedHashMap<>();
        request.getSession().setAttribute("carrinho", carrinho);
        return carrinho;
    }

    private int parseInt(String valor, int padrao) {
        try {
            return Integer.parseInt(valor);
        } catch (Exception e) {
            return padrao;
        }
    }

    private int limitarQuantidade(int quantidade, int estoque) {
        if (estoque <= 0) {
            return 0;
        }
        return Math.max(1, Math.min(quantidade, estoque));
    }
}
