package controller;

import dao.VendaDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import model.Venda;

@WebServlet("/pagamento-status")
public class PagamentoStatusServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");

        try {
            int vendaId = Integer.parseInt(request.getParameter("vendaId"));
            String token = request.getParameter("token");
            Venda venda = new VendaDAO().buscarPorIdToken(vendaId, token);

            if (venda == null) {
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                response.getWriter().write("{\"erro\":\"Pedido nao encontrado.\"}");
                return;
            }

            response.getWriter().write("{\"status\":\"" + venda.getStatus() + "\"}");
        } catch (Exception e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"erro\":\"Nao foi possivel consultar pagamento.\"}");
        }
    }
}
