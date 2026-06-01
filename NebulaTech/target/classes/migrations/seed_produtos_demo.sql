INSERT INTO categoria (descricao)
SELECT 'Placa de Video'
WHERE NOT EXISTS (SELECT 1 FROM categoria WHERE descricao = 'Placa de Video');

INSERT INTO categoria (descricao)
SELECT 'Processador'
WHERE NOT EXISTS (SELECT 1 FROM categoria WHERE descricao = 'Processador');

INSERT INTO categoria (descricao)
SELECT 'Armazenamento'
WHERE NOT EXISTS (SELECT 1 FROM categoria WHERE descricao = 'Armazenamento');

INSERT INTO categoria (descricao)
SELECT 'Memoria'
WHERE NOT EXISTS (SELECT 1 FROM categoria WHERE descricao = 'Memoria');

INSERT INTO categoria (descricao)
SELECT 'Periferico'
WHERE NOT EXISTS (SELECT 1 FROM categoria WHERE descricao = 'Periferico');

INSERT INTO categoria (descricao)
SELECT 'Monitor'
WHERE NOT EXISTS (SELECT 1 FROM categoria WHERE descricao = 'Monitor');

INSERT INTO produto (descricao, resumo, especificacoes, preco, foto, icone, quantidade, categoria_id, ativo)
SELECT 'Placa de Video Nebula RTX 4060 Eclipse 8GB',
       'Placa de video para jogos em Full HD e Quad HD, com alto desempenho grafico, boa eficiencia energetica e suporte a recursos modernos de renderizacao.',
       'Memoria: 8 GB GDDR6
Interface: PCI Express 4.0
Resolucao recomendada: Full HD e Quad HD
Conectores: HDMI e DisplayPort
Sistema de refrigeracao: Dual fan
Fonte recomendada: 550 W
Garantia: 12 meses',
       2199.90, '', '', 8, (SELECT id FROM categoria WHERE descricao = 'Placa de Video'), true
WHERE NOT EXISTS (SELECT 1 FROM produto WHERE descricao = 'Placa de Video Nebula RTX 4060 Eclipse 8GB');

UPDATE produto
SET resumo = 'Placa de video para jogos em Full HD e Quad HD, com alto desempenho grafico, boa eficiencia energetica e suporte a recursos modernos de renderizacao.',
    especificacoes = 'Memoria: 8 GB GDDR6
Interface: PCI Express 4.0
Resolucao recomendada: Full HD e Quad HD
Conectores: HDMI e DisplayPort
Sistema de refrigeracao: Dual fan
Fonte recomendada: 550 W
Garantia: 12 meses',
    preco = 2199.90,
    quantidade = CASE WHEN quantidade <= 0 THEN 8 ELSE quantidade END,
    categoria_id = (SELECT id FROM categoria WHERE descricao = 'Placa de Video'),
    ativo = true
WHERE descricao = 'Placa de Video Nebula RTX 4060 Eclipse 8GB';

INSERT INTO produto_imagem (produto_id, url, ordem, posicao_x, posicao_y, zoom)
SELECT p.id, imagem.url, imagem.ordem, imagem.posicao_x, imagem.posicao_y, imagem.zoom
FROM produto p
CROSS JOIN (VALUES
    ('https://images.unsplash.com/photo-1591488320449-011701bb6704?auto=format&fit=crop&w=1100&q=85', 1, 50, 50, 100),
    ('https://images.unsplash.com/photo-1587202372775-e229f172b9d7?auto=format&fit=crop&w=1100&q=85', 2, 50, 50, 105),
    ('https://images.unsplash.com/photo-1624705002806-5d72df19c3ad?auto=format&fit=crop&w=1100&q=85', 3, 50, 50, 100)
) AS imagem(url, ordem, posicao_x, posicao_y, zoom)
WHERE p.descricao = 'Placa de Video Nebula RTX 4060 Eclipse 8GB'
  AND NOT EXISTS (SELECT 1 FROM produto_imagem pi WHERE pi.produto_id = p.id AND pi.url = imagem.url);

INSERT INTO produto (descricao, resumo, especificacoes, preco, foto, icone, quantidade, categoria_id, ativo)
SELECT 'Mouse Gamer Nebula Strike M7 RGB',
       'Mouse gamer com sensor preciso, iluminacao RGB e pegada ergonomica para jogos competitivos.',
       'Sensor: 12000 DPI
Conexao: USB-C
Botoes programaveis: 7
Iluminacao: RGB
Peso: 82 g
Cabo: 1,8 m reforcado
Garantia: 12 meses',
       149.90, '', '', 25, (SELECT id FROM categoria WHERE descricao = 'Periferico'), true
WHERE NOT EXISTS (SELECT 1 FROM produto WHERE descricao = 'Mouse Gamer Nebula Strike M7 RGB');

INSERT INTO produto_imagem (produto_id, url, ordem, posicao_x, posicao_y, zoom)
SELECT p.id, imagem.url, imagem.ordem, imagem.posicao_x, imagem.posicao_y, imagem.zoom
FROM produto p
CROSS JOIN (VALUES
    ('https://images.unsplash.com/photo-1527864550417-7fd91fc51a46?auto=format&fit=crop&w=1100&q=85', 1, 50, 50, 100),
    ('https://images.unsplash.com/photo-1615663245857-ac93bb7c39e7?auto=format&fit=crop&w=1100&q=85', 2, 50, 50, 110)
) AS imagem(url, ordem, posicao_x, posicao_y, zoom)
WHERE p.descricao = 'Mouse Gamer Nebula Strike M7 RGB'
  AND NOT EXISTS (SELECT 1 FROM produto_imagem pi WHERE pi.produto_id = p.id AND pi.url = imagem.url);

INSERT INTO produto (descricao, resumo, especificacoes, preco, foto, icone, quantidade, categoria_id, ativo)
SELECT 'Teclado Mecanico Nebula Forge K87',
       'Teclado mecanico compacto com switches tateis, iluminacao por tecla e construcao reforcada.',
       'Layout: ABNT2 compacto
Switches: Tactile brown
Iluminacao: RGB por tecla
Conexao: USB-C removivel
Anti-ghosting: Sim
Material: Base reforcada
Garantia: 12 meses',
       329.90, '', '', 14, (SELECT id FROM categoria WHERE descricao = 'Periferico'), true
WHERE NOT EXISTS (SELECT 1 FROM produto WHERE descricao = 'Teclado Mecanico Nebula Forge K87');

INSERT INTO produto_imagem (produto_id, url, ordem, posicao_x, posicao_y, zoom)
SELECT p.id, imagem.url, imagem.ordem, imagem.posicao_x, imagem.posicao_y, imagem.zoom
FROM produto p
CROSS JOIN (VALUES
    ('https://images.unsplash.com/photo-1618384887929-16ec33fab9ef?auto=format&fit=crop&w=1100&q=85', 1, 50, 50, 100),
    ('https://images.unsplash.com/photo-1587829741301-dc798b83add3?auto=format&fit=crop&w=1100&q=85', 2, 50, 50, 100)
) AS imagem(url, ordem, posicao_x, posicao_y, zoom)
WHERE p.descricao = 'Teclado Mecanico Nebula Forge K87'
  AND NOT EXISTS (SELECT 1 FROM produto_imagem pi WHERE pi.produto_id = p.id AND pi.url = imagem.url);

INSERT INTO produto (descricao, resumo, especificacoes, preco, foto, icone, quantidade, categoria_id, ativo)
SELECT 'Monitor Nebula Vision 27 QHD 165Hz',
       'Monitor de 27 polegadas com resolucao QHD, alta taxa de atualizacao e painel ideal para jogos e produtividade.',
       'Tamanho: 27 polegadas
Resolucao: 2560x1440 QHD
Taxa de atualizacao: 165 Hz
Tempo de resposta: 1 ms
Painel: IPS
Conexoes: HDMI e DisplayPort
Garantia: 12 meses',
       1399.90, '', '', 9, (SELECT id FROM categoria WHERE descricao = 'Monitor'), true
WHERE NOT EXISTS (SELECT 1 FROM produto WHERE descricao = 'Monitor Nebula Vision 27 QHD 165Hz');

INSERT INTO produto_imagem (produto_id, url, ordem, posicao_x, posicao_y, zoom)
SELECT p.id, imagem.url, imagem.ordem, imagem.posicao_x, imagem.posicao_y, imagem.zoom
FROM produto p
CROSS JOIN (VALUES
    ('https://images.unsplash.com/photo-1527443224154-c4a3942d3acf?auto=format&fit=crop&w=1100&q=85', 1, 50, 50, 100),
    ('https://images.unsplash.com/photo-1547082299-de196ea013d6?auto=format&fit=crop&w=1100&q=85', 2, 50, 50, 100)
) AS imagem(url, ordem, posicao_x, posicao_y, zoom)
WHERE p.descricao = 'Monitor Nebula Vision 27 QHD 165Hz'
  AND NOT EXISTS (SELECT 1 FROM produto_imagem pi WHERE pi.produto_id = p.id AND pi.url = imagem.url);

INSERT INTO produto (descricao, resumo, especificacoes, preco, foto, icone, quantidade, categoria_id, ativo)
SELECT 'Headset Nebula Echo H3 Wireless',
       'Headset sem fio com som imersivo, microfone removivel e bateria de longa duracao.',
       'Conexao: Wireless 2.4 GHz
Autonomia: Ate 35 horas
Microfone: Removivel com reducao de ruido
Drivers: 50 mm
Compatibilidade: PC e consoles
Carregamento: USB-C
Garantia: 12 meses',
       389.90, '', '', 18, (SELECT id FROM categoria WHERE descricao = 'Periferico'), true
WHERE NOT EXISTS (SELECT 1 FROM produto WHERE descricao = 'Headset Nebula Echo H3 Wireless');

INSERT INTO produto_imagem (produto_id, url, ordem, posicao_x, posicao_y, zoom)
SELECT p.id, imagem.url, imagem.ordem, imagem.posicao_x, imagem.posicao_y, imagem.zoom
FROM produto p
CROSS JOIN (VALUES
    ('https://images.unsplash.com/photo-1599669454699-248893623440?auto=format&fit=crop&w=1100&q=85', 1, 50, 50, 100),
    ('https://images.unsplash.com/photo-1618366712010-f4ae9c647dcb?auto=format&fit=crop&w=1100&q=85', 2, 50, 50, 100)
) AS imagem(url, ordem, posicao_x, posicao_y, zoom)
WHERE p.descricao = 'Headset Nebula Echo H3 Wireless'
  AND NOT EXISTS (SELECT 1 FROM produto_imagem pi WHERE pi.produto_id = p.id AND pi.url = imagem.url);

INSERT INTO produto (descricao, resumo, especificacoes, preco, foto, icone, quantidade, categoria_id, ativo)
SELECT 'Memoria Nebula Fury 16GB DDR5 5600MHz',
       'Modulo de memoria DDR5 para computadores modernos, com alta frequencia e baixa latencia.',
       'Capacidade: 16 GB
Tipo: DDR5
Frequencia: 5600 MHz
Latencia: CL36
Perfil: XMP/EXPO
Dissipador: Aluminio
Garantia: 12 meses',
       429.90, '', '', 22, (SELECT id FROM categoria WHERE descricao = 'Memoria'), true
WHERE NOT EXISTS (SELECT 1 FROM produto WHERE descricao = 'Memoria Nebula Fury 16GB DDR5 5600MHz');

INSERT INTO produto_imagem (produto_id, url, ordem, posicao_x, posicao_y, zoom)
SELECT p.id, imagem.url, imagem.ordem, imagem.posicao_x, imagem.posicao_y, imagem.zoom
FROM produto p
CROSS JOIN (VALUES
    ('https://images.unsplash.com/photo-1562976540-1502c2145186?auto=format&fit=crop&w=1100&q=85', 1, 50, 50, 100),
    ('https://images.unsplash.com/photo-1555617981-dac3880eac6e?auto=format&fit=crop&w=1100&q=85', 2, 50, 50, 100)
) AS imagem(url, ordem, posicao_x, posicao_y, zoom)
WHERE p.descricao = 'Memoria Nebula Fury 16GB DDR5 5600MHz'
  AND NOT EXISTS (SELECT 1 FROM produto_imagem pi WHERE pi.produto_id = p.id AND pi.url = imagem.url);

INSERT INTO produto (descricao, resumo, especificacoes, preco, foto, icone, quantidade, categoria_id, ativo)
SELECT 'SSD Nebula NVMe Pro 2TB',
       'SSD NVMe de alta velocidade para jogos, criacao de conteudo e carregamento rapido de programas.',
       'Capacidade: 2 TB
Interface: PCIe 4.0 NVMe
Leitura sequencial: Ate 7000 MB/s
Gravacao sequencial: Ate 5200 MB/s
Formato: M.2 2280
Dissipador: Incluso
Garantia: 12 meses',
       899.90, '', '', 12, (SELECT id FROM categoria WHERE descricao = 'Armazenamento'), true
WHERE NOT EXISTS (SELECT 1 FROM produto WHERE descricao = 'SSD Nebula NVMe Pro 2TB');

INSERT INTO produto_imagem (produto_id, url, ordem, posicao_x, posicao_y, zoom)
SELECT p.id, imagem.url, imagem.ordem, imagem.posicao_x, imagem.posicao_y, imagem.zoom
FROM produto p
CROSS JOIN (VALUES
    ('https://images.unsplash.com/photo-1628557044797-f21a177c37ec?auto=format&fit=crop&w=1100&q=85', 1, 50, 50, 100),
    ('https://images.unsplash.com/photo-1597872200969-2b65d56bd16b?auto=format&fit=crop&w=1100&q=85', 2, 50, 50, 100)
) AS imagem(url, ordem, posicao_x, posicao_y, zoom)
WHERE p.descricao = 'SSD Nebula NVMe Pro 2TB'
  AND NOT EXISTS (SELECT 1 FROM produto_imagem pi WHERE pi.produto_id = p.id AND pi.url = imagem.url);

INSERT INTO produto (descricao, resumo, especificacoes, preco, foto, icone, quantidade, categoria_id, ativo)
SELECT 'Processador Nebula Core X9 12-Core',
       'Processador de 12 nucleos para jogos, streaming, edicao e multitarefa pesada.',
       'Nucleos: 12
Threads: 24
Clock boost: Ate 5.2 GHz
Cache: 64 MB
Socket: AM5
Consumo: 105 W
Garantia: 12 meses',
       1899.90, '', '', 7, (SELECT id FROM categoria WHERE descricao = 'Processador'), true
WHERE NOT EXISTS (SELECT 1 FROM produto WHERE descricao = 'Processador Nebula Core X9 12-Core');

INSERT INTO produto_imagem (produto_id, url, ordem, posicao_x, posicao_y, zoom)
SELECT p.id, imagem.url, imagem.ordem, imagem.posicao_x, imagem.posicao_y, imagem.zoom
FROM produto p
CROSS JOIN (VALUES
    ('https://images.unsplash.com/photo-1591799264318-7e6ef8ddb7ea?auto=format&fit=crop&w=1100&q=85', 1, 50, 50, 100),
    ('https://images.unsplash.com/photo-1562408590-e32931084e23?auto=format&fit=crop&w=1100&q=85', 2, 50, 50, 100)
) AS imagem(url, ordem, posicao_x, posicao_y, zoom)
WHERE p.descricao = 'Processador Nebula Core X9 12-Core'
  AND NOT EXISTS (SELECT 1 FROM produto_imagem pi WHERE pi.produto_id = p.id AND pi.url = imagem.url);

INSERT INTO produto (descricao, resumo, especificacoes, preco, foto, icone, quantidade, categoria_id, ativo)
SELECT 'Webcam Nebula Cam Full HD C920',
       'Webcam Full HD para chamadas, aulas, streaming e reunioes com imagem limpa.',
       'Resolucao: 1080p a 30 fps
Foco: Automatico
Microfone: Duplo integrado
Campo de visao: 78 graus
Conexao: USB
Fixacao: Clipe universal
Garantia: 12 meses',
       259.90, '', '', 20, (SELECT id FROM categoria WHERE descricao = 'Periferico'), true
WHERE NOT EXISTS (SELECT 1 FROM produto WHERE descricao = 'Webcam Nebula Cam Full HD C920');

INSERT INTO produto_imagem (produto_id, url, ordem, posicao_x, posicao_y, zoom)
SELECT p.id, imagem.url, imagem.ordem, imagem.posicao_x, imagem.posicao_y, imagem.zoom
FROM produto p
CROSS JOIN (VALUES
    ('https://images.unsplash.com/photo-1587826080692-f439cd0b70da?auto=format&fit=crop&w=1100&q=85', 1, 50, 50, 100),
    ('https://images.unsplash.com/photo-1611532736597-de2d4265fba3?auto=format&fit=crop&w=1100&q=85', 2, 50, 50, 100)
) AS imagem(url, ordem, posicao_x, posicao_y, zoom)
WHERE p.descricao = 'Webcam Nebula Cam Full HD C920'
  AND NOT EXISTS (SELECT 1 FROM produto_imagem pi WHERE pi.produto_id = p.id AND pi.url = imagem.url);

INSERT INTO produto (descricao, resumo, especificacoes, preco, foto, icone, quantidade, categoria_id, ativo)
SELECT 'Cadeira Gamer Nebula Grid Comfort',
       'Cadeira gamer com estrutura reforcada, apoio lombar e ajustes para longas horas de uso.',
       'Material: Couro sintetico
Reclinacao: Ate 150 graus
Peso suportado: Ate 120 kg
Bracos: Ajustaveis
Base: Metal reforcado
Rodas: Nylon silencioso
Garantia: 12 meses',
       899.90, '', '', 6, (SELECT id FROM categoria WHERE descricao = 'Periferico'), true
WHERE NOT EXISTS (SELECT 1 FROM produto WHERE descricao = 'Cadeira Gamer Nebula Grid Comfort');

INSERT INTO produto_imagem (produto_id, url, ordem, posicao_x, posicao_y, zoom)
SELECT p.id, imagem.url, imagem.ordem, imagem.posicao_x, imagem.posicao_y, imagem.zoom
FROM produto p
CROSS JOIN (VALUES
    ('https://images.unsplash.com/photo-1612011213721-3936d387f318?auto=format&fit=crop&w=1100&q=85', 1, 50, 50, 100),
    ('https://images.unsplash.com/photo-1616627561950-9f746e330187?auto=format&fit=crop&w=1100&q=85', 2, 50, 50, 100)
) AS imagem(url, ordem, posicao_x, posicao_y, zoom)
WHERE p.descricao = 'Cadeira Gamer Nebula Grid Comfort'
  AND NOT EXISTS (SELECT 1 FROM produto_imagem pi WHERE pi.produto_id = p.id AND pi.url = imagem.url);
