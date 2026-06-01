package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.UUID;

@WebServlet("/admin/upload-imagem-produto")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,
        maxFileSize = 1024 * 1024 * 5,
        maxRequestSize = 1024 * 1024 * 30
)
public class AdminUploadImagemServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");

        Part arquivo = request.getPart("imagem");
        if (arquivo == null || arquivo.getSize() == 0 || !ehImagem(obterNomeArquivo(arquivo), arquivo.getContentType())) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"erro\":\"Arquivo de imagem invalido.\"}");
            return;
        }

        String pastaRelativa = "uploads/produtos";
        String pastaReal = request.getServletContext().getRealPath("/" + pastaRelativa);
        Path pasta = Paths.get(pastaReal);
        Files.createDirectories(pasta);

        String nomeOriginal = obterNomeArquivo(arquivo);
        String nomeSeguro = UUID.randomUUID() + obterExtensao(nomeOriginal);
        Path destino = pasta.resolve(nomeSeguro);
        arquivo.write(destino.toString());

        response.getWriter().write("{\"url\":\"" + pastaRelativa + "/" + nomeSeguro + "\"}");
    }

    private String obterNomeArquivo(Part parte) {
        String contentDisposition = parte.getHeader("content-disposition");
        if (contentDisposition == null) {
            return "";
        }

        for (String item : contentDisposition.split(";")) {
            if (item.trim().startsWith("filename")) {
                return item.substring(item.indexOf("=") + 1).trim().replace("\"", "");
            }
        }

        return "";
    }

    private boolean ehImagem(String nomeArquivo, String contentType) {
        String nome = nomeArquivo.toLowerCase();
        boolean extensaoOk = nome.endsWith(".jpg")
                || nome.endsWith(".jpeg")
                || nome.endsWith(".png")
                || nome.endsWith(".webp")
                || nome.endsWith(".gif");
        boolean tipoOk = contentType != null && contentType.startsWith("image/");
        return extensaoOk && tipoOk;
    }

    private String obterExtensao(String nomeArquivo) {
        int ponto = nomeArquivo.lastIndexOf(".");
        if (ponto < 0) {
            return ".jpg";
        }
        return nomeArquivo.substring(ponto).toLowerCase();
    }
}
