package model;

import java.math.BigDecimal;

public class VendaProduto {
    private int vendaId;
    private int produtoId;
    private String produtoDescricao;
    private String produtoResumo;
    private String produtoCategoria;
    private String produtoEspecificacoes;
    private String produtoImagemUrl;
    private String produtoSnapshotHtml;
    private Integer produtoEstoqueSnapshot;
    private BigDecimal preco;
    private int quantidade;

    public int getVendaId() {
        return vendaId;
    }

    public void setVendaId(int vendaId) {
        this.vendaId = vendaId;
    }

    public int getProdutoId() {
        return produtoId;
    }

    public void setProdutoId(int produtoId) {
        this.produtoId = produtoId;
    }

    public String getProdutoDescricao() {
        return produtoDescricao;
    }

    public void setProdutoDescricao(String produtoDescricao) {
        this.produtoDescricao = produtoDescricao;
    }

    public String getProdutoResumo() {
        return produtoResumo;
    }

    public void setProdutoResumo(String produtoResumo) {
        this.produtoResumo = produtoResumo;
    }

    public String getProdutoCategoria() {
        return produtoCategoria;
    }

    public void setProdutoCategoria(String produtoCategoria) {
        this.produtoCategoria = produtoCategoria;
    }

    public String getProdutoEspecificacoes() {
        return produtoEspecificacoes;
    }

    public void setProdutoEspecificacoes(String produtoEspecificacoes) {
        this.produtoEspecificacoes = produtoEspecificacoes;
    }

    public String getProdutoImagemUrl() {
        return produtoImagemUrl;
    }

    public void setProdutoImagemUrl(String produtoImagemUrl) {
        this.produtoImagemUrl = produtoImagemUrl;
    }

    public String getProdutoSnapshotHtml() {
        return produtoSnapshotHtml;
    }

    public void setProdutoSnapshotHtml(String produtoSnapshotHtml) {
        this.produtoSnapshotHtml = produtoSnapshotHtml;
    }

    public Integer getProdutoEstoqueSnapshot() {
        return produtoEstoqueSnapshot;
    }

    public void setProdutoEstoqueSnapshot(Integer produtoEstoqueSnapshot) {
        this.produtoEstoqueSnapshot = produtoEstoqueSnapshot;
    }

    public BigDecimal getPreco() {
        return preco;
    }

    public void setPreco(BigDecimal preco) {
        this.preco = preco;
    }

    public int getQuantidade() {
        return quantidade;
    }

    public void setQuantidade(int quantidade) {
        this.quantidade = quantidade;
    }
}
