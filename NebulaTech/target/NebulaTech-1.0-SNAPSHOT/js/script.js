function configurarCadastro() {
  const form = document.getElementById("form-cadastro");
  if (!form) return;

  form.addEventListener("submit", function (event) {
    const email = document.getElementById("email")?.value.trim();
    const confirmarEmail = document.getElementById("confirmarEmail")?.value.trim();
    const senha = document.getElementById("novaSenha")?.value.trim();
    const confirmarSenha = document.getElementById("confirmarSenha")?.value.trim();

    if (email !== confirmarEmail) {
      event.preventDefault();
      mostrarModalConfirmacao({
        etiqueta: "Validacao",
        titulo: "E-mails diferentes",
        mensagem: "Os e-mails informados nao coincidem. Confira os campos antes de continuar.",
        confirmar: "Entendi",
        apenasConfirmar: true
      });
      return;
    }

    if (senha.length < 4) {
      event.preventDefault();
      mostrarModalConfirmacao({
        etiqueta: "Validacao",
        titulo: "Senha muito curta",
        mensagem: "A senha deve ter pelo menos 4 caracteres.",
        confirmar: "Entendi",
        apenasConfirmar: true
      });
      return;
    }

    if (senha !== confirmarSenha) {
      event.preventDefault();
      mostrarModalConfirmacao({
        etiqueta: "Validacao",
        titulo: "Senhas diferentes",
        mensagem: "As senhas informadas nao coincidem. Digite novamente para confirmar.",
        confirmar: "Entendi",
        apenasConfirmar: true
      });
    }
  });
}

function mostrarModalConfirmacao(opcoes) {
  return new Promise((resolve) => {
    const overlay = document.createElement("div");
    overlay.className = "modal-overlay";
    overlay.innerHTML = `
      <div class="modal-box force-delete-box confirm-modal-box" role="dialog" aria-modal="true">
        <span class="danger-eyebrow">${opcoes.etiqueta || "Confirmacao"}</span>
        <h3>${opcoes.titulo || "Confirmar acao?"}</h3>
        <p>${opcoes.mensagem || "Deseja continuar com esta acao?"}</p>
        <div class="force-delete-actions">
          <button class="btn btn-outline" type="button" data-confirm-cancel>Cancelar</button>
          <button class="btn btn-danger btn-danger-strong" type="button" data-confirm-ok>${opcoes.confirmar || "Confirmar"}</button>
        </div>
      </div>
    `;

    document.body.appendChild(overlay);
    const cancelar = overlay.querySelector("[data-confirm-cancel]");
    const confirmar = overlay.querySelector("[data-confirm-ok]");

    function fechar(resultado) {
      document.removeEventListener("keydown", fecharComEsc);
      overlay.remove();
      resolve(resultado);
    }

    function fecharComEsc(event) {
      if (event.key === "Escape") {
        fechar(false);
      }
    }

    if (opcoes.apenasConfirmar) {
      cancelar?.remove();
    }

    cancelar?.addEventListener("click", () => fechar(false));
    confirmar?.addEventListener("click", () => fechar(true));
    overlay.addEventListener("click", (event) => {
      if (event.target === overlay) {
        fechar(false);
      }
    });
    document.addEventListener("keydown", fecharComEsc);
  });
}

function confirmarExclusoes() {
  document.querySelectorAll("form").forEach((form) => {
    const acao = form.querySelector('input[name="acao"][value="excluir"]');
    if (!acao) return;

    form.addEventListener("submit", async function (event) {
      if (form.dataset.confirmado === "true") {
        delete form.dataset.confirmado;
        return;
      }

      event.preventDefault();
      const confirmou = await mostrarModalConfirmacao({
        etiqueta: "Exclusao",
        titulo: form.dataset.confirmTitle || "Excluir registro?",
        mensagem: form.dataset.confirmMessage || "Esta acao remove o registro selecionado. Se houver dependencias, o sistema vai avisar antes de continuar.",
        confirmar: form.dataset.confirmButton || "Excluir"
      });

      if (confirmou) {
        form.dataset.confirmado = "true";
        form.requestSubmit();
      }
    });
  });
}

function configurarCarrosselProduto() {
  document.querySelectorAll("[data-carousel]").forEach((carousel) => {
    const imagens = Array.from(carousel.querySelectorAll(".carousel-image"));
    const thumbs = Array.from(carousel.querySelectorAll(".carousel-thumb"));
    const anterior = carousel.querySelector(".carousel-prev");
    const proxima = carousel.querySelector(".carousel-next");
    const contador = carousel.querySelector(".carousel-counter");
    let atual = 0;

    if (imagens.length <= 1) return;

    function mostrar(indice) {
      atual = (indice + imagens.length) % imagens.length;

      imagens.forEach((imagem, i) => imagem.classList.toggle("active", i === atual));
      thumbs.forEach((thumb, i) => thumb.classList.toggle("active", i === atual));

      if (contador) {
        contador.textContent = `${atual + 1} / ${imagens.length}`;
      }
    }

    if (anterior) {
      anterior.addEventListener("click", () => mostrar(atual - 1));
    }

    if (proxima) {
      proxima.addEventListener("click", () => mostrar(atual + 1));
    }

    thumbs.forEach((thumb) => {
      thumb.addEventListener("click", () => mostrar(Number(thumb.dataset.index)));
    });
  });
}

function configurarImagemCompletaProduto() {
  const modal = document.getElementById("product-image-modal");
  const imagemModal = document.getElementById("product-image-modal-img");
  const fechar = document.getElementById("product-image-modal-close");
  if (!modal || !imagemModal) return;

  document.querySelectorAll(".carousel-image").forEach((imagem) => {
    imagem.title = "Clique para ver a imagem completa";
    imagem.addEventListener("click", () => {
      imagemModal.src = imagem.dataset.fullSrc || imagem.src;
      modal.classList.remove("hidden");
    });
  });

  fechar?.addEventListener("click", () => modal.classList.add("hidden"));
  modal.addEventListener("click", (event) => {
    if (event.target === modal) {
      modal.classList.add("hidden");
    }
  });
}

function configurarQuantidadeProduto() {
  document.querySelectorAll("[data-quantity-stepper]").forEach((stepper) => {
    const input = stepper.querySelector("input");
    const diminuir = stepper.querySelector("[data-qty-minus]");
    const aumentar = stepper.querySelector("[data-qty-plus]");
    if (!input || !diminuir || !aumentar) return;

    const minimo = Number(input.min || 1);
    const maximo = Number(input.max || 999);

    function limitar(valor) {
      return Math.min(Math.max(valor, minimo), maximo);
    }

    function atualizar(valor) {
      input.value = limitar(valor);
      diminuir.disabled = Number(input.value) <= minimo;
      aumentar.disabled = Number(input.value) >= maximo;
    }

    diminuir.addEventListener("click", () => atualizar(Number(input.value || minimo) - 1));
    aumentar.addEventListener("click", () => atualizar(Number(input.value || minimo) + 1));
    atualizar(Number(input.value || minimo));
  });
}

function configurarCarrinhoAutomatico() {
  document.querySelectorAll("[data-auto-cart-form]").forEach((form) => {
    const input = form.querySelector("[data-auto-cart-input]");
    if (!input) return;

    let temporizador;

    function limitar() {
      const minimo = Number(input.min || 1);
      const maximo = Number(input.max || minimo);
      let valor = Number(input.value || minimo);

      if (Number.isNaN(valor)) {
        valor = minimo;
      }

      input.value = Math.max(minimo, Math.min(valor, maximo));
    }

    function enviar() {
      limitar();
      clearTimeout(temporizador);
      temporizador = setTimeout(() => {
        form.requestSubmit();
      }, 450);
    }

    input.addEventListener("input", enviar);
    input.addEventListener("change", enviar);
  });
}

async function carregarDashboardVendas() {
  const canvas = document.getElementById("grafico-vendas");
  if (!canvas) return;

  try {
    const params = obterParametrosDashboard();
    const resposta = await fetch(`${window.location.origin}${window.location.pathname.replace(/\/admin\/.*$/, "")}/admin/vendas-dados?${params.toString()}`, {
      cache: "no-store"
    });
    const dados = await resposta.json();

    desenharGraficoVendas(canvas, dados.dias || []);
    atualizarStatusDashboard(dados);
    atualizarDetalheVendas(dados.dias || []);
  } catch (erro) {
    const atualizacao = document.getElementById("dashboard-atualizacao");
    if (atualizacao) {
      atualizacao.textContent = "Falha ao atualizar";
    }
  }
}

function desenharGraficoVendas(canvas, dias) {
  const ctx = canvas.getContext("2d");
  const largura = canvas.width;
  const altura = canvas.height;
  const margem = 42;
  const maximo = Math.max(1, ...dias.map((dia) => dia.total));

  ctx.clearRect(0, 0, largura, altura);
  ctx.fillStyle = "#10101a";
  ctx.fillRect(0, 0, largura, altura);

  ctx.strokeStyle = "rgba(255,255,255,0.1)";
  ctx.lineWidth = 1;
  for (let i = 0; i <= 4; i++) {
    const y = margem + ((altura - margem * 2) / 4) * i;
    ctx.beginPath();
    ctx.moveTo(margem, y);
    ctx.lineTo(largura - margem, y);
    ctx.stroke();
  }

  const passo = (largura - margem * 2) / Math.max(dias.length - 1, 1);
  const pontos = dias.map((dia, index) => {
    const x = margem + passo * index;
    const y = altura - margem - (dia.total / maximo) * (altura - margem * 2);
    return { x, y, ...dia };
  });

  ctx.strokeStyle = "#16c4d9";
  ctx.lineWidth = 3;
  ctx.beginPath();
  pontos.forEach((ponto, index) => {
    if (index === 0) {
      ctx.moveTo(ponto.x, ponto.y);
    } else {
      ctx.lineTo(ponto.x, ponto.y);
    }
  });
  ctx.stroke();

  pontos.forEach((ponto) => {
    ctx.fillStyle = "#6d5efc";
    ctx.beginPath();
    ctx.arc(ponto.x, ponto.y, 5, 0, Math.PI * 2);
    ctx.fill();

    ctx.fillStyle = "#f4f7fb";
    ctx.font = "13px Segoe UI, Arial";
    ctx.textAlign = "center";
    ctx.fillText(ponto.total, ponto.x, ponto.y - 12);

    ctx.fillStyle = "#a8b0c7";
    ctx.fillText(ponto.label, ponto.x, altura - 14);
  });
}

function atualizarStatusDashboard(dados) {
  const status = dados.status || {};
  const mapa = {
    "stat-total": dados.totalPedidos || 0,
    "stat-pendente": status.PENDENTE || 0,
    "stat-pago": status.PAGO || 0,
    "stat-processando": status.PROCESSANDO || 0,
    "stat-enviado": status.ENVIADO || 0,
    "stat-entregue": status.ENTREGUE || 0,
    "stat-cancelado": status.CANCELADO || 0
  };

  Object.entries(mapa).forEach(([id, valor]) => {
    const elemento = document.getElementById(id);
    if (elemento) {
      elemento.textContent = valor;
    }
  });

  const atualizacao = document.getElementById("dashboard-atualizacao");
  if (atualizacao) {
    atualizacao.textContent = `Atualizado ${new Date().toLocaleTimeString("pt-BR", { hour: "2-digit", minute: "2-digit", second: "2-digit" })}`;
  }

  const periodoTexto = document.getElementById("dashboard-periodo-texto");
  if (periodoTexto && dados.descricao) {
    periodoTexto.textContent = dados.descricao;
  }
}

function obterParametrosDashboard() {
  const escala = document.getElementById("dashboard-escala")?.value || "dia";
  const data = document.getElementById("dashboard-data")?.value || "";
  const mes = document.getElementById("dashboard-mes")?.value || "";
  const ano = document.getElementById("dashboard-ano")?.value || "";
  const params = new URLSearchParams();

  params.set("escala", escala);
  if (data) params.set("data", data);
  if (mes) params.set("mes", mes);
  if (ano) params.set("ano", ano);

  return params;
}

function configurarControlesDashboard() {
  const escala = document.getElementById("dashboard-escala");
  const data = document.getElementById("dashboard-data");
  const mes = document.getElementById("dashboard-mes");
  const ano = document.getElementById("dashboard-ano");

  if (!escala) return;

  function atualizarVisibilidade() {
    const valor = escala.value;
    if (data) data.style.display = valor === "dia" ? "" : "none";
    if (mes) mes.style.display = valor === "mes" ? "" : "none";
    if (ano) ano.style.display = valor === "mes" || valor === "ano" ? "" : "none";
  }

  [escala, data, mes, ano].forEach((controle) => {
    controle?.addEventListener("change", () => {
      atualizarVisibilidade();
      carregarDashboardVendas();
    });
  });

  atualizarVisibilidade();
}

function configurarGaleriaProdutoAdmin() {
  const manager = document.querySelector(".gallery-manager");
  const lista = document.getElementById("gallery-preview-list");
  const dados = document.getElementById("galeria-dados");
  const input = document.getElementById("galeria-upload");
  const botao = document.getElementById("adicionar-imagens-galeria");
  const modal = document.getElementById("gallery-crop-modal");
  const preview = document.getElementById("crop-preview-image");
  const foco = document.getElementById("crop-focus-dot");
  const cropPreview = document.querySelector(".crop-preview");
  const cropX = document.getElementById("crop-x");
  const cropY = document.getElementById("crop-y");
  const cropZoom = document.getElementById("crop-zoom");
  const salvar = document.getElementById("salvar-recorte-galeria");
  const fechar = document.getElementById("fechar-recorte-galeria");
  let itemEditando = null;
  let arrastando = null;

  if (!manager || !lista || !dados || !input || !botao) return;

  function srcCompleto(url) {
    if (url.startsWith("http://") || url.startsWith("https://") || url.startsWith("/")) return url;
    return `${window.location.origin}${window.location.pathname.replace(/\/admin\/.*$/, "")}/${url}`;
  }

  function sincronizar() {
    const linhas = Array.from(lista.querySelectorAll(".gallery-preview-item")).map((item) => {
      return `${item.dataset.url}|${item.dataset.x || 50}|${item.dataset.y || 50}|${item.dataset.zoom || 100}`;
    });
    dados.value = linhas.join("\n");
  }

  function criarItem(url, x = 50, y = 50) {
    const item = document.createElement("article");
    item.className = "gallery-preview-item";
    item.draggable = true;
    item.dataset.url = url;
    item.dataset.x = x;
    item.dataset.y = y;
    item.dataset.zoom = 100;
    item.innerHTML = `
      <img src="${srcCompleto(url)}" style="object-position: ${x}% ${y}%; transform-origin: ${x}% ${y}%; transform: scale(1)" alt="Imagem do produto" />
      <div class="gallery-preview-actions">
        <button type="button" class="gallery-remove" aria-label="Remover imagem">X</button>
        <button type="button" class="gallery-edit" aria-label="Editar enquadramento">Ajustar</button>
      </div>
    `;
    lista.appendChild(item);
    sincronizar();
  }

  botao.addEventListener("click", () => input.click());

  input.addEventListener("change", async () => {
    const arquivos = Array.from(input.files || []);
    for (const arquivo of arquivos) {
      const formData = new FormData();
      formData.append("imagem", arquivo);

      const resposta = await fetch(manager.dataset.uploadUrl, {
        method: "POST",
        body: formData
      });
      const resultado = await resposta.json();
      if (resultado.url) {
        criarItem(resultado.url);
      }
    }
    input.value = "";
  });

  lista.addEventListener("click", (event) => {
    const remover = event.target.closest(".gallery-remove");
    const editar = event.target.closest(".gallery-edit");
    const item = event.target.closest(".gallery-preview-item");
    const imagemClicada = event.target.closest(".gallery-preview-item img");

    if (remover && item) {
      item.remove();
      sincronizar();
      return;
    }

    if ((editar || imagemClicada) && item && modal && preview && cropX && cropY && cropZoom) {
      itemEditando = item;
      cropX.value = item.dataset.x || 50;
      cropY.value = item.dataset.y || 50;
      cropZoom.value = item.dataset.zoom || 100;
      preview.src = srcCompleto(item.dataset.url);
      atualizarPreviewRecorte();
      modal.classList.remove("hidden");
    }
  });

  function atualizarPreviewRecorte() {
    if (!preview || !cropX || !cropY) return;
    preview.style.objectPosition = `${cropX.value}% ${cropY.value}%`;
    preview.style.transformOrigin = `${cropX.value}% ${cropY.value}%`;
    preview.style.transform = `scale(${Number(cropZoom?.value || 100) / 100})`;
    if (foco) {
      foco.style.left = `${cropX.value}%`;
      foco.style.top = `${cropY.value}%`;
    }

    if (itemEditando) {
      const imagemMiniatura = itemEditando.querySelector("img");
      if (imagemMiniatura) {
        imagemMiniatura.style.objectPosition = `${cropX.value}% ${cropY.value}%`;
        imagemMiniatura.style.transformOrigin = `${cropX.value}% ${cropY.value}%`;
        imagemMiniatura.style.transform = `scale(${Number(cropZoom?.value || 100) / 100})`;
      }
    }
  }

  [cropX, cropY, cropZoom].forEach((controle) => {
    controle?.addEventListener("input", () => {
      atualizarPreviewRecorte();
    });
  });

  let arrastandoRecorte = false;

  cropPreview?.addEventListener("pointerdown", (event) => {
    arrastandoRecorte = true;
    cropPreview.setPointerCapture(event.pointerId);
  });

  cropPreview?.addEventListener("pointermove", (event) => {
    if (!arrastandoRecorte || !cropX || !cropY) return;
    const box = cropPreview.getBoundingClientRect();
    const x = Math.max(0, Math.min(100, ((event.clientX - box.left) / box.width) * 100));
    const y = Math.max(0, Math.min(100, ((event.clientY - box.top) / box.height) * 100));
    cropX.value = Math.round(x);
    cropY.value = Math.round(y);
    atualizarPreviewRecorte();
  });

  cropPreview?.addEventListener("pointerup", () => {
    arrastandoRecorte = false;
  });

  cropPreview?.addEventListener("wheel", (event) => {
    if (!cropZoom) return;
    event.preventDefault();
    const delta = event.deltaY > 0 ? -10 : 10;
    cropZoom.value = Math.max(100, Math.min(300, Number(cropZoom.value) + delta));
    atualizarPreviewRecorte();
  });

  salvar?.addEventListener("click", () => {
    if (!itemEditando) return;
    itemEditando.dataset.x = cropX.value;
    itemEditando.dataset.y = cropY.value;
    itemEditando.dataset.zoom = cropZoom?.value || 100;
    const imagem = itemEditando.querySelector("img");
    if (imagem) imagem.style.objectPosition = `${cropX.value}% ${cropY.value}%`;
    if (imagem) imagem.style.transformOrigin = `${cropX.value}% ${cropY.value}%`;
    if (imagem) imagem.style.transform = `scale(${Number(cropZoom?.value || 100) / 100})`;
    modal.classList.add("hidden");
    sincronizar();
  });

  fechar?.addEventListener("click", () => modal?.classList.add("hidden"));

  lista.addEventListener("dragstart", (event) => {
    arrastando = event.target.closest(".gallery-preview-item");
  });

  lista.addEventListener("dragover", (event) => {
    event.preventDefault();
    const alvo = event.target.closest(".gallery-preview-item");
    if (!arrastando || !alvo || arrastando === alvo) return;

    const box = alvo.getBoundingClientRect();
    const depois = event.clientX > box.left + box.width / 2;
    lista.insertBefore(arrastando, depois ? alvo.nextSibling : alvo);
  });

  lista.addEventListener("dragend", () => {
    arrastando = null;
    sincronizar();
  });

  sincronizar();
}

function atualizarDetalheVendas(dias) {
  const container = document.getElementById("detalhe-vendas");
  if (!container) return;

  container.innerHTML = "";

  dias.forEach((dia) => {
    const item = document.createElement("div");
    item.className = "chart-detail-item";
    item.innerHTML = `
      <span>${dia.label}</span>
      <strong>${dia.total}</strong>
    `;
    container.appendChild(item);
  });
}

async function acompanharPagamentoPix() {
  const bloco = document.querySelector("[data-payment-status]");
  if (!bloco) return;

  const vendaId = bloco.dataset.vendaId;
  const token = bloco.dataset.token;
  const texto = document.getElementById("pagamento-status-texto");

  async function consultar() {
    try {
      const resposta = await fetch(`pagamento-status?vendaId=${encodeURIComponent(vendaId)}&token=${encodeURIComponent(token)}`, {
        cache: "no-store"
      });
      const dados = await resposta.json();

      if (texto && dados.status) {
        texto.textContent = dados.status;
      }

      bloco.classList.toggle("payment-paid", dados.status === "PAGO");

      if (dados.status === "PAGO") {
        bloco.innerHTML = 'Status atual: <strong>PAGO</strong><p class="message-success">Pagamento confirmado. Pedido atualizado com sucesso.</p>';
        return true;
      }
    } catch (erro) {
      if (texto) {
        texto.textContent = "Erro ao consultar";
      }
    }

    return false;
  }

  const pago = await consultar();
  if (!pago) {
    const intervalo = setInterval(async () => {
      const confirmado = await consultar();
      if (confirmado) {
        clearInterval(intervalo);
      }
    }, 5000);
  }
}

function configurarRelatoriosPedidos() {
  document.querySelectorAll("[data-open-order]").forEach((botao) => {
    botao.addEventListener("click", () => {
      const modal = document.getElementById(botao.dataset.openOrder);
      modal?.classList.remove("hidden");
    });
  });

  document.querySelectorAll("[data-order-report]").forEach((modal) => {
    modal.querySelector("[data-close-order]")?.addEventListener("click", () => {
      modal.classList.add("hidden");
    });

    modal.addEventListener("click", (event) => {
      if (event.target === modal) {
        modal.classList.add("hidden");
      }
    });
  });
}

configurarCadastro();
confirmarExclusoes();
configurarCarrosselProduto();
configurarImagemCompletaProduto();
configurarQuantidadeProduto();
configurarCarrinhoAutomatico();
configurarControlesDashboard();
configurarGaleriaProdutoAdmin();
carregarDashboardVendas();
acompanharPagamentoPix();
configurarRelatoriosPedidos();

if (document.getElementById("grafico-vendas")) {
  setInterval(carregarDashboardVendas, 20000);
}
