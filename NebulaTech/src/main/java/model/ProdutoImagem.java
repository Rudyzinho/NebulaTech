package model;

public class ProdutoImagem {
    private String url;
    private int posicaoX = 50;
    private int posicaoY = 50;
    private int zoom = 100;

    public ProdutoImagem() {
    }

    public ProdutoImagem(String url, int posicaoX, int posicaoY) {
        this.url = url;
        this.posicaoX = posicaoX;
        this.posicaoY = posicaoY;
    }

    public ProdutoImagem(String url, int posicaoX, int posicaoY, int zoom) {
        this.url = url;
        this.posicaoX = posicaoX;
        this.posicaoY = posicaoY;
        setZoom(zoom);
    }

    public String getUrl() {
        return url;
    }

    public void setUrl(String url) {
        this.url = url;
    }

    public int getPosicaoX() {
        return posicaoX;
    }

    public void setPosicaoX(int posicaoX) {
        this.posicaoX = limitar(posicaoX);
    }

    public int getPosicaoY() {
        return posicaoY;
    }

    public void setPosicaoY(int posicaoY) {
        this.posicaoY = limitar(posicaoY);
    }

    public String getObjectPosition() {
        return posicaoX + "% " + posicaoY + "%";
    }

    public int getZoom() {
        return zoom;
    }

    public void setZoom(int zoom) {
        this.zoom = Math.max(100, Math.min(300, zoom));
    }

    public String getTransform() {
        return "scale(" + (zoom / 100.0) + ")";
    }

    private int limitar(int valor) {
        return Math.max(0, Math.min(100, valor));
    }
}
