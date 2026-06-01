package controller;

import dao.VendaDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import model.Venda;

@WebServlet("/confirmar-pix")
public class ConfirmarPixServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int vendaId = Integer.parseInt(request.getParameter("vendaId"));
            String token = request.getParameter("token");
            VendaDAO dao = new VendaDAO();
            dao.confirmarPagamentoPix(vendaId, token);
            Venda venda = dao.buscarPorIdToken(vendaId, token);

            request.setAttribute("venda", venda);
            request.getRequestDispatcher("pix-confirmado.jsp").forward(request, response);
        } catch (Exception e) {
            request.setAttribute("erro", "Nao foi possivel confirmar o pagamento PIX.");
            request.getRequestDispatcher("pix-confirmado.jsp").forward(request, response);
        }
    }
}
