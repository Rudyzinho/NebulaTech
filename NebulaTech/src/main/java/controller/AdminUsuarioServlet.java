package controller;

import dao.UsuarioDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import model.Usuario;

@WebServlet("/admin/usuarios")
public class AdminUsuarioServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String acao = request.getParameter("acao");
        UsuarioDAO dao = new UsuarioDAO();

        try {
            if ("excluir".equals(acao)) {
                dao.excluir(parseInt(request.getParameter("id")));
                request.getSession().setAttribute("sucesso", "Usuario excluido com sucesso.");
            } else {
                Usuario usuario = montarUsuario(request);
                if ("atualizar".equals(acao)) {
                    dao.atualizar(usuario);
                    request.getSession().setAttribute("sucesso", "Usuario atualizado com sucesso.");
                } else {
                    dao.inserir(usuario);
                    request.getSession().setAttribute("sucesso", "Usuario cadastrado com sucesso.");
                }
            }
        } catch (Exception e) {
            request.getSession().setAttribute("erro", "Erro ao salvar usuario: " + e.getMessage());
        }

        response.sendRedirect("usuarios.jsp");
    }

    private Usuario montarUsuario(HttpServletRequest request) {
        Usuario usuario = new Usuario();
        usuario.setId(parseInt(request.getParameter("id")));
        usuario.setNome(request.getParameter("nome"));
        usuario.setSobrenome(request.getParameter("sobrenome"));
        usuario.setEndereco(request.getParameter("endereco"));
        usuario.setEmail(request.getParameter("email"));
        usuario.setLogin(request.getParameter("login"));
        usuario.setSenha(request.getParameter("senha"));
        usuario.setTelefone(request.getParameter("telefone"));
        usuario.setAdministrador("true".equals(request.getParameter("administrador")));
        return usuario;
    }

    private int parseInt(String valor) {
        try {
            return Integer.parseInt(valor);
        } catch (Exception e) {
            return 0;
        }
    }
}
