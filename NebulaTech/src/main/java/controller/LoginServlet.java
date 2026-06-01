package controller;

import dao.UsuarioDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import model.Usuario;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        String email = request.getParameter("email");
        String senha = request.getParameter("senha");

        try {
            Usuario usuario = new UsuarioDAO().autenticar(email, senha);
            if (usuario == null) {
                request.setAttribute("erro", "E-mail/login ou senha invalidos.");
                request.getRequestDispatcher("login.jsp").forward(request, response);
                return;
            }

            request.getSession().setAttribute("usuarioLogado", usuario);
            Cookie ultimoLogin = new Cookie("nebulatech_ultimo_login", usuario.getEmail());
            ultimoLogin.setMaxAge(60 * 60 * 24 * 30);
            ultimoLogin.setPath(request.getContextPath().isBlank() ? "/" : request.getContextPath());
            response.addCookie(ultimoLogin);

            if (usuario.isAdministrador()) {
                response.sendRedirect("admin/painel.jsp");
            } else {
                response.sendRedirect("minha-conta.jsp");
            }
        } catch (Exception e) {
            request.setAttribute("erro", "Erro ao realizar login.");
            request.getRequestDispatcher("login.jsp").forward(request, response);
        }
    }
}
