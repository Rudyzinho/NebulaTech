package controller;

import dao.VendaDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/admin/pedidos")
public class AdminPedidoServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        try {
            int vendaId = Integer.parseInt(request.getParameter("id"));
            String acao = request.getParameter("acao");
            VendaDAO dao = new VendaDAO();

            if ("excluir".equals(acao)) {
                dao.excluir(vendaId);
                request.getSession().setAttribute("sucesso", "Pedido removido com sucesso.");
            } else {
                String status = request.getParameter("status");
                dao.atualizarStatus(vendaId, status);
                request.getSession().setAttribute("sucesso", "Status do pedido atualizado com sucesso.");
            }
        } catch (Exception e) {
            request.getSession().setAttribute("erro", "Nao foi possivel processar o pedido: " + e.getMessage());
        }

        response.sendRedirect("pedidos.jsp");
    }
}
