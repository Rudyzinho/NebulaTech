package model;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

public class Produto {
    private int id;
    private String descricao;
    private String resumo;
    private String especificacoes;
    private BigDecimal preco;
    private String foto;
    private String icone;
    private int quantidade;
    private int categoriaId;
    private String categoriaDescricao;
    private boolean ativo = true;
    private List<ProdutoImagem> galeria = new ArrayList<>();

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getDescricao() {
        return descricao;
    }

    public void setDescricao(String descricao) {
        this.descricao = descricao;
    }

    public String getResumo() {
        return resumo;
    }

    public void setResumo(String resumo) {
        this.resumo = resumo;
    }

    public String getEspecificacoes() {
        return especificacoes;
    }

    public void setEspecificacoes(String especificacoes) {
        this.especificacoes = especificacoes;
    }

    public BigDecimal getPreco() {
        return preco;
    }

    public void setPreco(BigDecimal preco) {
        this.preco = preco;
    }

    public String getFoto() {
        return foto;
    }

    public void setFoto(String foto) {
        this.foto = foto;
    }

    public String getIcone() {
        return icone;
    }

    public void setIcone(String icone) {
        this.icone = icone;
    }

    public int getQuantidade() {
        return quantidade;
    }

    public void setQuantidade(int quantidade) {
        this.quantidade = quantidade;
    }

    public int getCategoriaId() {
        return categoriaId;
    }

    public void setCategoriaId(int categoriaId) {
        this.categoriaId = categoriaId;
    }

    public String getCategoriaDescricao() {
        return categoriaDescricao;
    }

    public void setCategoriaDescricao(String categoriaDescricao) {
        this.categoriaDescricao = categoriaDescricao;
    }

    public boolean isAtivo() {
        return ativo;
    }

    public void setAtivo(boolean ativo) {
        this.ativo = ativo;
    }

    public List<String> getImagens() {
        List<String> imagens = new ArrayList<>();
        for (ProdutoImagem imagem : galeria) {
            imagens.add(imagem.getUrl());
        }
        return imagens;
    }

    public void setImagens(List<String> imagens) {
        this.galeria = new ArrayList<>();
        if (imagens == null) {
            return;
        }
        for (String imagem : imagens) {
            this.galeria.add(new ProdutoImagem(imagem, 50, 50));
        }
    }

    public List<ProdutoImagem> getGaleria() {
        return galeria;
    }

    public void setGaleria(List<ProdutoImagem> galeria) {
        this.galeria = galeria == null ? new ArrayList<>() : galeria;
    }

    public String getImagemPrincipal() {
        if (galeria != null && !galeria.isEmpty()) {
            return galeria.get(0).getUrl();
        }
        return null;
    }

    public ProdutoImagem getImagemPrincipalObjeto() {
        if (galeria != null && !galeria.isEmpty()) {
            return galeria.get(0);
        }
        return null;
    }
}
