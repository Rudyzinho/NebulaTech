package controller;

import dao.UsuarioDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import model.Usuario;

@WebServlet("/cadastro")
public class CadastroUsuarioServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        String nome = request.getParameter("nome");
        String sobrenome = request.getParameter("sobrenome");
        String email = request.getParameter("email");
        String confirmarEmail = request.getParameter("confirmarEmail");
        String endereco = request.getParameter("endereco");
        String telefone = request.getParameter("telefone");
        String senha = request.getParameter("senha");
        String confirmarSenha = request.getParameter("confirmarSenha");

        if (vazio(nome) || vazio(email) || vazio(confirmarEmail) || vazio(endereco) || vazio(senha) || vazio(confirmarSenha)) {
            request.setAttribute("erro", "Preencha todos os campos obrigatorios.");
            request.getRequestDispatcher("cadastro.jsp").forward(request, response);
            return;
        }

        if (!email.equals(confirmarEmail)) {
            request.setAttribute("erro", "Os e-mails nao coincidem.");
            request.getRequestDispatcher("cadastro.jsp").forward(request, response);
            return;
        }

        if (!senha.equals(confirmarSenha)) {
            request.setAttribute("erro", "As senhas nao coincidem.");
            request.getRequestDispatcher("cadastro.jsp").forward(request, response);
            return;
        }

        Usuario usuario = new Usuario();
        usuario.setNome(nome);
        usuario.setSobrenome(sobrenome);
        usuario.setEmail(email);
        usuario.setLogin(email);
        usuario.setEndereco(endereco);
        usuario.setTelefone(telefone);
        usuario.setSenha(senha);
        usuario.setAdministrador(false);

        try {
            new UsuarioDAO().inserir(usuario);
            request.getSession().setAttribute("sucesso", "Cadastro realizado com sucesso. Faca login para continuar.");
            response.sendRedirect("login.jsp");
        } catch (Exception e) {
            request.setAttribute("erro", "Nao foi possivel cadastrar. Verifique se o e-mail ja existe.");
            request.getRequestDispatcher("cadastro.jsp").forward(request, response);
        }
    }

    private boolean vazio(String valor) {
        return valor == null || valor.trim().isEmpty();
    }
}
