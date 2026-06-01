package controller;

import dao.VendaDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.LocalDate;
import java.time.YearMonth;
import java.util.Map;

@WebServlet("/admin/vendas-dados")
public class AdminVendasDadosServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");

        try {
            VendaDAO dao = new VendaDAO();
            String escala = parseEscala(request.getParameter("escala"));
            LocalDate hoje = LocalDate.now();
            int ano = parseInt(request.getParameter("ano"), hoje.getYear());
            int mes = parseInt(request.getParameter("mes"), hoje.getMonthValue());
            LocalDate data = parseData(request.getParameter("data"), hoje);
            Map<String, Integer> vendas = carregarVendas(dao, escala, data, ano, mes);
            Map<String, Integer> status = dao.contarPorStatus();
            int totalPedidos = dao.contarTotalPedidos();

            StringBuilder json = new StringBuilder();
            json.append("{");
            json.append("\"escala\":\"").append(escala).append("\",");
            json.append("\"descricao\":\"").append(descricao(escala, data, ano, mes)).append("\",");
            json.append("\"totalPedidos\":").append(totalPedidos).append(",");
            json.append("\"dias\":[");

            int i = 0;
            for (Map.Entry<String, Integer> entry : vendas.entrySet()) {
                if (i++ > 0) {
                    json.append(",");
                }
                json.append("{\"label\":\"")
                        .append(entry.getKey())
                        .append("\",\"total\":")
                        .append(entry.getValue())
                        .append("}");
            }

            json.append("],\"status\":{");
            i = 0;
            for (Map.Entry<String, Integer> entry : status.entrySet()) {
                if (i++ > 0) {
                    json.append(",");
                }
                json.append("\"")
                        .append(entry.getKey())
                        .append("\":")
                        .append(entry.getValue());
            }
            json.append("}}");

            response.getWriter().write(json.toString());
        } catch (Exception e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"erro\":\"Nao foi possivel carregar dados de vendas.\"}");
        }
    }

    private Map<String, Integer> carregarVendas(VendaDAO dao, String escala, LocalDate data, int ano, int mes) throws Exception {
        return switch (escala) {
            case "dia" -> dao.contarVendasPorHora(data);
            case "mes" -> dao.contarVendasPorDiaDoMes(ano, validarMes(mes));
            case "ano" -> dao.contarVendasPorMesDoAno(ano);
            case "sempre" -> dao.contarVendasPorAnoDesdeInicio();
            default -> dao.contarVendasPorHora(data);
        };
    }

    private String descricao(String escala, LocalDate data, int ano, int mes) {
        return switch (escala) {
            case "dia" -> "Vendas por hora em " + data;
            case "mes" -> "Vendas por dia em " + String.format("%02d/%04d", validarMes(mes), ano);
            case "ano" -> "Vendas por mes em " + ano;
            case "sempre" -> "Vendas por ano desde o inicio do site";
            default -> "Vendas";
        };
    }

    private String parseEscala(String valor) {
        if ("mes".equals(valor) || "ano".equals(valor) || "sempre".equals(valor)) {
            return valor;
        }
        return "dia";
    }

    private LocalDate parseData(String valor, LocalDate padrao) {
        try {
            return LocalDate.parse(valor);
        } catch (Exception e) {
            return padrao;
        }
    }

    private int parseInt(String valor, int padrao) {
        try {
            return Integer.parseInt(valor);
        } catch (Exception e) {
            return padrao;
        }
    }

    private int validarMes(int mes) {
        return Math.max(1, Math.min(12, mes));
    }
}
