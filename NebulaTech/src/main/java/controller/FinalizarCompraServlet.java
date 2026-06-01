package controller;

import dao.VendaDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.Map;
import model.Venda;
import model.Usuario;

@WebServlet("/finalizar-compra")
public class FinalizarCompraServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Usuario usuario = (Usuario) request.getSession().getAttribute("usuarioLogado");
        if (usuario == null) {
            request.getSession().setAttribute("erro", "Voce precisa fazer login para finalizar a compra.");
            response.sendRedirect("login.jsp");
            return;
        }

        @SuppressWarnings("unchecked")
        Map<Integer, Integer> carrinho = (Map<Integer, Integer>) request.getSession().getAttribute("carrinho");
        if (carrinho == null || carrinho.isEmpty()) {
            request.getSession().setAttribute("erro", "Adicione produtos antes de finalizar a compra.");
            response.sendRedirect("carrinho.jsp");
            return;
        }

        try {
            VendaDAO vendaDAO = new VendaDAO();
            int vendaId = vendaDAO.finalizarCompra(usuario, carrinho);
            Venda venda = vendaDAO.listarTodas().stream()
                    .filter(item -> item.getId() == vendaId)
                    .findFirst()
                    .orElse(null);
            carrinho.clear();
            if (venda == null || venda.getPixToken() == null) {
                request.getSession().setAttribute("sucesso", "Pedido criado. Numero " + vendaId + ".");
                response.sendRedirect("carrinho.jsp");
                return;
            }
            response.sendRedirect("pagamento.jsp?vendaId=" + vendaId + "&token=" + venda.getPixToken());
        } catch (Exception e) {
            request.getSession().setAttribute("erro", "Nao foi possivel finalizar a compra: " + e.getMessage());
            response.sendRedirect("carrinho.jsp");
        }
    }
}
