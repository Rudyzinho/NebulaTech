package controller;

import dao.UsuarioDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import model.Usuario;

@WebServlet("/minha-conta")
public class MinhaContaServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Usuario usuarioLogado = (Usuario) request.getSession().getAttribute("usuarioLogado");
        if (usuarioLogado == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        request.getRequestDispatcher("minha-conta.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        Usuario usuarioLogado = (Usuario) request.getSession().getAttribute("usuarioLogado");
        if (usuarioLogado == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String acao = request.getParameter("acao");
        UsuarioDAO dao = new UsuarioDAO();

        try {
            if ("excluir".equals(acao)) {
                dao.excluirClienteMantendoHistorico(usuarioLogado.getId());
                request.getSession().invalidate();
                response.sendRedirect("index.jsp?contaExcluida=true");
                return;
            }

            Usuario usuarioAtualizado = montarUsuario(request, usuarioLogado);
            dao.atualizar(usuarioAtualizado);
            request.getSession().setAttribute("usuarioLogado", usuarioAtualizado);
            request.getSession().setAttribute("sucesso", "Dados atualizados com sucesso.");
        } catch (Exception e) {
            request.getSession().setAttribute("erro", "Nao foi possivel atualizar sua conta: " + e.getMessage());
        }

        response.sendRedirect("minha-conta.jsp");
    }

    private Usuario montarUsuario(HttpServletRequest request, Usuario usuarioLogado) {
        Usuario usuario = new Usuario();
        usuario.setId(usuarioLogado.getId());
        usuario.setNome(request.getParameter("nome"));
        usuario.setSobrenome(request.getParameter("sobrenome"));
        usuario.setEndereco(request.getParameter("endereco"));
        usuario.setEmail(request.getParameter("email"));
        usuario.setLogin(request.getParameter("login"));
        usuario.setTelefone(request.getParameter("telefone"));
        usuario.setAdministrador(usuarioLogado.isAdministrador());

        String novaSenha = request.getParameter("senha");
        if (novaSenha == null || novaSenha.isBlank()) {
            usuario.setSenha(usuarioLogado.getSenha());
        } else {
            usuario.setSenha(novaSenha);
        }

        return usuario;
    }
}
