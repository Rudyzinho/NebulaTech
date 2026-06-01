package model;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

public class Venda {
    private int id;
    private LocalDateTime dataHora;
    private int usuarioId;
    private String usuarioNome;
    private String usuarioEmail;
    private String status;
    private String pixToken;
    private BigDecimal total = BigDecimal.ZERO;
    private List<VendaProduto> itens = new ArrayList<>();
    private List<VendaStatusHistorico> historicoStatus = new ArrayList<>();

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public LocalDateTime getDataHora() {
        return dataHora;
    }

    public void setDataHora(LocalDateTime dataHora) {
        this.dataHora = dataHora;
    }

    public int getUsuarioId() {
        return usuarioId;
    }

    public void setUsuarioId(int usuarioId) {
        this.usuarioId = usuarioId;
    }

    public String getUsuarioNome() {
        return usuarioNome;
    }

    public void setUsuarioNome(String usuarioNome) {
        this.usuarioNome = usuarioNome;
    }

    public String getUsuarioEmail() {
        return usuarioEmail;
    }

    public void setUsuarioEmail(String usuarioEmail) {
        this.usuarioEmail = usuarioEmail;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public String getPixToken() {
        return pixToken;
    }

    public void setPixToken(String pixToken) {
        this.pixToken = pixToken;
    }

    public BigDecimal getTotal() {
        return total;
    }

    public void setTotal(BigDecimal total) {
        this.total = total;
    }

    public List<VendaProduto> getItens() {
        return itens;
    }

    public void setItens(List<VendaProduto> itens) {
        this.itens = itens == null ? new ArrayList<>() : itens;
    }

    public List<VendaStatusHistorico> getHistoricoStatus() {
        return historicoStatus;
    }

    public void setHistoricoStatus(List<VendaStatusHistorico> historicoStatus) {
        this.historicoStatus = historicoStatus == null ? new ArrayList<>() : historicoStatus;
    }
}
