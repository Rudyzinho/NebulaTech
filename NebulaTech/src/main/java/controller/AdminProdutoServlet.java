package controller;

import dao.ProdutoDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import model.Produto;
import model.ProdutoImagem;

@WebServlet("/admin/produtos")
public class AdminProdutoServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String acao = request.getParameter("acao");
        ProdutoDAO dao = new ProdutoDAO();

        try {
            if ("excluir".equals(acao)) {
                int id = parseInt(request.getParameter("id"));
                dao.excluir(id);
                request.getSession().setAttribute("sucesso", "Produto excluido com sucesso. Vendas antigas continuam preservadas pelo snapshot.");
            } else if ("excluirForcado".equals(acao)) {
                dao.excluirForcado(parseInt(request.getParameter("id")));
                request.getSession().setAttribute("sucesso", "Produto excluido. O historico das vendas foi preservado pelo snapshot salvo em venda_produto.");
            } else {
                Produto produto = montarProduto(request);
                if ("atualizar".equals(acao)) {
                    dao.atualizar(produto);
                    request.getSession().setAttribute("sucesso", "Produto atualizado com sucesso.");
                } else {
                    dao.inserir(produto);
                    request.getSession().setAttribute("sucesso", "Produto cadastrado com sucesso.");
                }
            }
        } catch (Exception e) {
            request.getSession().setAttribute("erro", "Erro ao salvar produto: " + e.getMessage());
        }

        response.sendRedirect("produtos.jsp");
    }

    private Produto montarProduto(HttpServletRequest request) {
        Produto produto = new Produto();
        produto.setId(parseInt(request.getParameter("id")));
        produto.setDescricao(request.getParameter("descricao"));
        produto.setResumo(request.getParameter("resumo"));
        produto.setEspecificacoes(request.getParameter("especificacoes"));
        produto.setPreco(new BigDecimal(request.getParameter("preco").replace(",", ".")));
        produto.setFoto(null);
        produto.setIcone(null);
        produto.setQuantidade(parseInt(request.getParameter("quantidade")));
        produto.setCategoriaId(parseInt(request.getParameter("categoriaId")));
        produto.setGaleria(montarGaleria(request.getParameter("galeriaDados")));
        return produto;
    }

    private List<ProdutoImagem> montarGaleria(String texto) {
        List<ProdutoImagem> imagens = new ArrayList<>();
        if (texto == null || texto.isBlank()) {
            return imagens;
        }

        String[] linhas = texto.split("\\r?\\n");
        for (String linha : linhas) {
            if (linha.trim().isEmpty()) {
                continue;
            }

            String[] partes = linha.split("\\|");
            String url = partes[0].trim();
            int posicaoX = partes.length > 1 ? parseInt(partes[1]) : 50;
            int posicaoY = partes.length > 2 ? parseInt(partes[2]) : 50;
            int zoom = partes.length > 3 ? parseInt(partes[3]) : 100;
            imagens.add(new ProdutoImagem(url, posicaoX, posicaoY, zoom));
        }

        return imagens;
    }

    private int parseInt(String valor) {
        try {
            return Integer.parseInt(valor);
        } catch (Exception e) {
            return 0;
        }
    }
}
