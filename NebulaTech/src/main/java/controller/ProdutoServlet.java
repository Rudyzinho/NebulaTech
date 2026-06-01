package controller;

import dao.ProdutoDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/produto")
public class ProdutoServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            request.setAttribute("produto", new ProdutoDAO().buscarPorId(id));
            request.getRequestDispatcher("produto.jsp").forward(request, response);
        } catch (Exception e) {
            request.setAttribute("erro", "Produto nao encontrado.");
            request.getRequestDispatcher("produto.jsp").forward(request, response);
        }
    }
}
