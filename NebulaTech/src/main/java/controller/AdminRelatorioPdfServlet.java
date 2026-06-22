package controller;

import dao.VendaDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.math.BigDecimal;
import java.text.Normalizer;
import java.text.NumberFormat;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import model.Produto;
import model.Venda;
import model.VendaProduto;
import org.apache.pdfbox.pdmodel.PDDocument;
import org.apache.pdfbox.pdmodel.PDPage;
import org.apache.pdfbox.pdmodel.PDPageContentStream;
import org.apache.pdfbox.pdmodel.common.PDRectangle;
import org.apache.pdfbox.pdmodel.font.PDType1Font;
import org.apache.pdfbox.pdmodel.font.Standard14Fonts;

@WebServlet("/admin/relatorios-pdf")
public class AdminRelatorioPdfServlet extends HttpServlet {

    private static final float MARGEM = 46;
    private static final float LINHA = 16;
    private static final float LARGURA_UTIL = PDRectangle.A4.getWidth() - (MARGEM * 2);

    private final PDType1Font fonteNormal = new PDType1Font(Standard14Fonts.FontName.HELVETICA);
    private final PDType1Font fonteNegrito = new PDType1Font(Standard14Fonts.FontName.HELVETICA_BOLD);

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        LocalDate hoje = LocalDate.now();
        LocalDate inicio = lerData(request.getParameter("inicio"), hoje.withDayOfMonth(1));
        LocalDate fim = lerData(request.getParameter("fim"), hoje);

        if (fim.isBefore(inicio)) {
            LocalDate troca = inicio;
            inicio = fim;
            fim = troca;
        }

        try {
            VendaDAO vendaDAO = new VendaDAO();
            List<Map<String, Object>> comprasPorCliente = vendaDAO.relatorioComprasPorCliente(inicio, fim);
            List<Produto> produtosSemEstoque = vendaDAO.relatorioProdutosSemEstoque();
            Map<LocalDate, BigDecimal> valorPorDia = vendaDAO.relatorioValorRecebidoPorDia(inicio, fim);
            List<Venda> comprasDetalhadas = vendaDAO.relatorioComprasDetalhadas(inicio, fim);

            byte[] pdf = gerarPdf(inicio, fim, comprasPorCliente, produtosSemEstoque, valorPorDia, comprasDetalhadas);

            response.setContentType("application/pdf");
            response.setHeader("Content-Disposition", "attachment; filename=\"relatorio-gerencial-nebulatech.pdf\"");
            response.setContentLength(pdf.length);
            response.getOutputStream().write(pdf);
        } catch (Exception e) {
            request.getSession().setAttribute("erro", "Nao foi possivel gerar o PDF: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/admin/relatorios.jsp?inicio=" + inicio + "&fim=" + fim);
        }
    }

    private byte[] gerarPdf(LocalDate inicio,
                            LocalDate fim,
                            List<Map<String, Object>> comprasPorCliente,
                            List<Produto> produtosSemEstoque,
                            Map<LocalDate, BigDecimal> valorPorDia,
                            List<Venda> comprasDetalhadas) throws IOException {
        NumberFormat moeda = NumberFormat.getCurrencyInstance(new Locale("pt", "BR"));
        DateTimeFormatter dataBR = DateTimeFormatter.ofPattern("dd/MM/yyyy");
        DateTimeFormatter dataHoraBR = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
        int totalCompras = comprasPorCliente.stream()
                .map(linha -> linha.get("quantidade"))
                .filter(Number.class::isInstance)
                .map(Number.class::cast)
                .mapToInt(Number::intValue)
                .sum();
        BigDecimal totalRecebido = valorPorDia.values().stream()
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        String maiorCliente = comprasPorCliente.isEmpty()
                ? "Sem compras no periodo"
                : texto(comprasPorCliente.get(0).get("nome")) + " (" + texto(comprasPorCliente.get(0).get("quantidade")) + " compra(s))";

        try (PDDocument documento = new PDDocument()) {
            EscritorPdf escritor = new EscritorPdf(documento);

            escritor.titulo("NebulaTech");
            escritor.subtitulo("Relatorio gerencial de vendas e estoque");
            escritor.texto("Periodo analisado: " + inicio.format(dataBR) + " ate " + fim.format(dataBR));
            escritor.texto("Gerado em: " + LocalDateTime.now().format(dataHoraBR));
            escritor.linhaDivisoria();

            escritor.secao("Resumo executivo");
            escritor.texto("Este relatorio consolida os principais indicadores administrativos do e-commerce no periodo selecionado.");
            escritor.linhaTabela("Indicador", "Resultado", true);
            escritor.linhaTabela("Total de compras efetivadas", String.valueOf(totalCompras), false);
            escritor.linhaTabela("Valor recebido no periodo", moeda.format(totalRecebido), false);
            escritor.linhaTabela("Clientes com compra no periodo", String.valueOf(comprasPorCliente.size()), false);
            escritor.linhaTabela("Cliente com maior numero de compras", maiorCliente, false);
            escritor.linhaTabela("Produtos ativos sem estoque", String.valueOf(produtosSemEstoque.size()), false);
            escritor.espaco();

            escritor.secao("Compras detalhadas");
            if (comprasDetalhadas.isEmpty()) {
                escritor.texto("Nenhuma compra efetivada no periodo selecionado.");
            } else {
                escritor.texto("Listagem das compras efetivadas no periodo, com cliente, status, itens, quantidades e valores registrados no momento da venda.");
                for (Venda venda : comprasDetalhadas) {
                    escritor.compraCabecalho(
                            "Pedido #" + venda.getId(),
                            venda.getDataHora().format(dataHoraBR),
                            texto(venda.getUsuarioNome()),
                            texto(venda.getStatus()),
                            moeda.format(venda.getTotal())
                    );
                    escritor.linhaTabela3("Item", "Qtd.", "Subtotal", true);
                    for (VendaProduto item : venda.getItens()) {
                        BigDecimal subtotal = item.getPreco().multiply(BigDecimal.valueOf(item.getQuantidade()));
                        escritor.linhaTabela3(
                                item.getProdutoDescricao() + " | Unit.: " + moeda.format(item.getPreco()),
                                String.valueOf(item.getQuantidade()),
                                moeda.format(subtotal),
                                false
                        );
                    }
                    escritor.espacoPequeno();
                }
            }
            escritor.espaco();

            escritor.secao("Total de compras por cliente");
            if (comprasPorCliente.isEmpty()) {
                escritor.texto("Nenhuma compra encontrada no periodo.");
            } else {
                escritor.texto("Ranking dos clientes com compras efetivadas no periodo, desconsiderando pedidos cancelados.");
                escritor.linhaTabela("Cliente", "Compras efetivadas", true);
                for (Map<String, Object> linha : comprasPorCliente) {
                    escritor.linhaTabela(
                            texto(linha.get("nome")),
                            texto(linha.get("quantidade")),
                            false
                    );
                }
            }

            escritor.espaco();
            escritor.secao("Produtos faltando em estoque");
            if (produtosSemEstoque.isEmpty()) {
                escritor.texto("Nenhum produto faltando em estoque.");
            } else {
                escritor.texto("Produtos ativos com quantidade igual ou menor que zero. Estes itens precisam de reposicao ou revisao de cadastro.");
                escritor.linhaTabela("Produto e preco cadastrado", "Estoque", true);
                for (Produto produto : produtosSemEstoque) {
                    escritor.linhaTabela(
                            produto.getDescricao() + " - " + moeda.format(produto.getPreco()),
                            String.valueOf(produto.getQuantidade()),
                            false
                    );
                }
            }

            escritor.espaco();
            escritor.secao("Valor recebido por dia");
            if (valorPorDia.isEmpty()) {
                escritor.texto("Nenhum valor recebido no periodo.");
            } else {
                escritor.texto("Soma diaria dos pedidos nao cancelados. Use esta secao para acompanhar os dias com maior volume financeiro.");
                escritor.linhaTabela("Data", "Valor recebido", true);
                for (Map.Entry<LocalDate, BigDecimal> linha : valorPorDia.entrySet()) {
                    escritor.linhaTabela(
                            linha.getKey().format(dataBR),
                            moeda.format(linha.getValue()),
                            false
                    );
                }
            }

            escritor.fechar();
            return documentoToBytes(documento);
        }
    }

    private byte[] documentoToBytes(PDDocument documento) throws IOException {
        try (java.io.ByteArrayOutputStream saida = new java.io.ByteArrayOutputStream()) {
            documento.save(saida);
            return saida.toByteArray();
        }
    }

    private LocalDate lerData(String valor, LocalDate padrao) {
        try {
            if (valor != null && !valor.isBlank()) {
                return LocalDate.parse(valor);
            }
        } catch (Exception e) {
            return padrao;
        }
        return padrao;
    }

    private String texto(Object valor) {
        return valor == null ? "" : String.valueOf(valor);
    }

    private class EscritorPdf {
        private final PDDocument documento;
        private PDPage pagina;
        private PDPageContentStream stream;
        private float y;

        EscritorPdf(PDDocument documento) throws IOException {
            this.documento = documento;
            novaPagina();
        }

        void titulo(String texto) throws IOException {
            escrever(texto, fonteNegrito, 22, 0);
        }

        void subtitulo(String texto) throws IOException {
            escrever(texto, fonteNegrito, 14, 8);
        }

        void secao(String texto) throws IOException {
            garantirEspaco(34);
            escrever(texto, fonteNegrito, 13, 6);
        }

        void texto(String texto) throws IOException {
            for (String linha : quebrar(texto, fonteNormal, 10, LARGURA_UTIL)) {
                escrever(linha, fonteNormal, 10, 2);
            }
        }

        void linhaDivisoria() throws IOException {
            garantirEspaco(18);
            stream.setStrokingColor(22 / 255f, 196 / 255f, 217 / 255f);
            stream.setLineWidth(1.2f);
            stream.moveTo(MARGEM, y - 4);
            stream.lineTo(MARGEM + LARGURA_UTIL, y - 4);
            stream.stroke();
            y -= 18;
        }

        void linhaTabela(String coluna1, String coluna2, boolean cabecalho) throws IOException {
            PDType1Font fonte = cabecalho ? fonteNegrito : fonteNormal;
            int tamanho = cabecalho ? 9 : 8;
            float larguraColuna1 = LARGURA_UTIL * 0.68f;
            float larguraColuna2 = LARGURA_UTIL - larguraColuna1;
            List<String> linhas1 = quebrar(coluna1, fonte, tamanho, larguraColuna1 - 12);
            List<String> linhas2 = quebrar(coluna2, fonte, tamanho, larguraColuna2 - 12);
            float entreLinhas = 11;
            float altura = Math.max(22, (Math.max(linhas1.size(), linhas2.size()) * entreLinhas) + 10);

            garantirEspaco(altura + 6);

            desenharCelula(MARGEM, y - altura + 4, larguraColuna1, altura, cabecalho);
            desenharCelula(MARGEM + larguraColuna1, y - altura + 4, larguraColuna2, altura, cabecalho);

            escreverLinhas(MARGEM + 6, y - 9, linhas1, fonte, tamanho, entreLinhas);
            escreverLinhas(MARGEM + larguraColuna1 + 6, y - 9, linhas2, fonte, tamanho, entreLinhas);
            y -= altura;
        }

        void linhaTabela3(String coluna1, String coluna2, String coluna3, boolean cabecalho) throws IOException {
            PDType1Font fonte = cabecalho ? fonteNegrito : fonteNormal;
            int tamanho = cabecalho ? 8 : 7;
            float larguraColuna1 = LARGURA_UTIL * 0.72f;
            float larguraColuna2 = LARGURA_UTIL * 0.10f;
            float larguraColuna3 = LARGURA_UTIL - larguraColuna1 - larguraColuna2;
            List<String> linhas1 = quebrar(coluna1, fonte, tamanho, larguraColuna1 - 12);
            List<String> linhas2 = quebrar(coluna2, fonte, tamanho, larguraColuna2 - 12);
            List<String> linhas3 = quebrar(coluna3, fonte, tamanho, larguraColuna3 - 12);
            float entreLinhas = 10;
            float altura = Math.max(22, (Math.max(linhas1.size(), Math.max(linhas2.size(), linhas3.size())) * entreLinhas) + 10);

            garantirEspaco(altura + 6);

            desenharCelula(MARGEM, y - altura + 4, larguraColuna1, altura, cabecalho);
            desenharCelula(MARGEM + larguraColuna1, y - altura + 4, larguraColuna2, altura, cabecalho);
            desenharCelula(MARGEM + larguraColuna1 + larguraColuna2, y - altura + 4, larguraColuna3, altura, cabecalho);

            escreverLinhas(MARGEM + 6, y - 9, linhas1, fonte, tamanho, entreLinhas);
            escreverLinhas(MARGEM + larguraColuna1 + 6, y - 9, linhas2, fonte, tamanho, entreLinhas);
            escreverLinhas(MARGEM + larguraColuna1 + larguraColuna2 + 6, y - 9, linhas3, fonte, tamanho, entreLinhas);
            y -= altura;
        }

        void compraCabecalho(String pedido, String dataHora, String cliente, String status, String total) throws IOException {
            String linhaResumo = "Cliente: " + cliente + " | Status: " + status + " | Total: " + total;
            List<String> resumo = quebrar(linhaResumo, fonteNormal, 9, LARGURA_UTIL - 16);
            float altura = Math.max(48, (resumo.size() * 11) + 27);
            garantirEspaco(altura + 10);
            stream.setNonStrokingColor(242 / 255f, 244 / 255f, 247 / 255f);
            stream.addRect(MARGEM, y - altura, LARGURA_UTIL, altura);
            stream.fill();
            stream.setNonStrokingColor(0, 0, 0);
            escreverEm(MARGEM + 8, y - 14, pedido + " | " + dataHora, fonteNegrito, 10);
            escreverLinhas(MARGEM + 8, y - 30, resumo, fonteNormal, 9, 11);
            y -= altura + 8;
        }

        void espaco() {
            y -= 10;
        }

        void espacoPequeno() {
            y -= 5;
        }

        void fechar() throws IOException {
            if (stream != null) {
                stream.close();
            }
        }

        private void novaPagina() throws IOException {
            if (stream != null) {
                stream.close();
            }
            pagina = new PDPage(PDRectangle.A4);
            documento.addPage(pagina);
            stream = new PDPageContentStream(documento, pagina);
            y = pagina.getMediaBox().getHeight() - MARGEM;
        }

        private void garantirEspaco(float altura) throws IOException {
            if (y - altura < MARGEM) {
                novaPagina();
            }
        }

        private void escrever(String texto, PDType1Font fonte, int tamanho, int espacoDepois) throws IOException {
            garantirEspaco(LINHA + espacoDepois);
            escreverEm(MARGEM, y, texto, fonte, tamanho);
            y -= LINHA + espacoDepois;
        }

        private void desenharCelula(float x, float y, float largura, float altura, boolean cabecalho) throws IOException {
            if (cabecalho) {
                stream.setNonStrokingColor(232 / 255f, 238 / 255f, 247 / 255f);
                stream.addRect(x, y, largura, altura);
                stream.fill();
                stream.setNonStrokingColor(0, 0, 0);
            }
            stream.setStrokingColor(210 / 255f, 214 / 255f, 224 / 255f);
            stream.setLineWidth(0.7f);
            stream.addRect(x, y, largura, altura);
            stream.stroke();
        }

        private void escreverLinhas(float x, float yInicial, List<String> linhas, PDType1Font fonte, int tamanho, float entreLinhas) throws IOException {
            float linhaY = yInicial;
            for (String linha : linhas) {
                escreverEm(x, linhaY, linha, fonte, tamanho);
                linhaY -= entreLinhas;
            }
        }

        private void escreverEm(float x, float y, String texto, PDType1Font fonte, int tamanho) throws IOException {
            stream.beginText();
            stream.setFont(fonte, tamanho);
            stream.newLineAtOffset(x, y);
            stream.showText(limparTexto(texto));
            stream.endText();
        }

        private List<String> quebrar(String texto, PDType1Font fonte, int tamanho, float larguraMaxima) throws IOException {
            List<String> linhas = new ArrayList<>();
            String[] palavras = limparTexto(texto).split("\\s+");
            StringBuilder atual = new StringBuilder();

            for (String palavra : palavras) {
                String candidata = atual.isEmpty() ? palavra : atual + " " + palavra;
                float largura = fonte.getStringWidth(candidata) / 1000 * tamanho;
                if (largura > larguraMaxima && !atual.isEmpty()) {
                    linhas.add(atual.toString());
                    atual = new StringBuilder(palavra);
                } else {
                    atual = new StringBuilder(candidata);
                }
            }

            if (!atual.isEmpty()) {
                linhas.add(atual.toString());
            }
            return linhas;
        }

        private String limitar(String texto, int tamanho) {
            String limpo = limparTexto(texto);
            if (limpo.length() <= tamanho) {
                return limpo;
            }
            return limpo.substring(0, Math.max(0, tamanho - 3)) + "...";
        }

        private String limparTexto(String texto) {
            if (texto == null) {
                return "";
            }
            String limpo = texto.replace('\u00A0', ' ')
                    .replace("â€“", "-")
                    .replace("â€”", "-")
                    .replace("–", "-")
                    .replace("—", "-")
                    .replace("\n", " ")
                    .replace("\r", " ");
            limpo = Normalizer.normalize(limpo, Normalizer.Form.NFD)
                    .replaceAll("\\p{M}", "");
            return limpo.replaceAll("[^\\x20-\\x7E]", "?");
        }
    }
}

