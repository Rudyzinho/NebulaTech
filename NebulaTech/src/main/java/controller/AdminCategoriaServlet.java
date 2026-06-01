package controller;

import dao.CategoriaDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import model.Categoria;

@WebServlet("/admin/categorias")
public class AdminCategoriaServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String acao = request.getParameter("acao");
        CategoriaDAO dao = new CategoriaDAO();

        try {
            if ("excluir".equals(acao)) {
                int id = parseInt(request.getParameter("id"));
                Categoria categoria = dao.buscarPorId(id);
                if (dao.possuiProdutos(id)) {
                    request.getSession().setAttribute("erro", "Nao foi possivel excluir esta categoria porque existem produtos ligados a ela. Voce pode cancelar ou forcar a exclusao para deixar esses produtos sem categoria.");
                    request.getSession().setAttribute("forcarExclusaoCategoriaId", id);
                    request.getSession().setAttribute("forcarExclusaoCategoriaNome", categoria == null ? "Categoria selecionada" : categoria.getDescricao());
                    response.sendRedirect("categorias.jsp");
                    return;
                }

                dao.excluir(id);
                request.getSession().setAttribute("sucesso", "Categoria excluida com sucesso.");
            } else if ("excluirForcado".equals(acao)) {
                dao.excluirForcado(parseInt(request.getParameter("id")));
                request.getSession().setAttribute("sucesso", "Categoria excluida de forma forcada. Os produtos ligados a ela ficaram sem categoria.");
            } else {
                Categoria categoria = new Categoria();
                categoria.setId(parseInt(request.getParameter("id")));
                categoria.setDescricao(request.getParameter("descricao"));

                if ("atualizar".equals(acao)) {
                    dao.atualizar(categoria);
                    request.getSession().setAttribute("sucesso", "Categoria atualizada com sucesso.");
                } else {
                    dao.inserir(categoria);
                    request.getSession().setAttribute("sucesso", "Categoria cadastrada com sucesso.");
                }
            }
        } catch (Exception e) {
            request.getSession().setAttribute("erro", "Erro ao salvar categoria: " + e.getMessage());
        }

        response.sendRedirect("categorias.jsp");
    }

    private int parseInt(String valor) {
        try {
            return Integer.parseInt(valor);
        } catch (Exception e) {
            return 0;
        }
    }
}
