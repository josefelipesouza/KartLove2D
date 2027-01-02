local function removerFundoPreto(imageData, limite)
    limite = limite or 0.04 -- tolerância para preto puro / compressão (escala 0..1)
    local w, h = imageData:getWidth(), imageData:getHeight()
    local visitados = {}
    local fila = {}
    local inicio, fim = 1, 0

    local function ehPreto(x, y)
        local r, g, b, a = imageData:getPixel(x, y)
        return a > 0 and r <= limite and g <= limite and b <= limite
    end

    local function empilhar(x, y)
        local idx = y * w + x
        if not visitados[idx] and ehPreto(x, y) then
            visitados[idx] = true
            fim = fim + 1
            fila[fim] = idx
        end
    end

    -- Inicia a limpeza apenas pela borda superior (onde fica o céu preto)
    for x = 0, w - 1 do
        empilhar(x, 0)
    end

    while inicio <= fim do
        local idx = fila[inicio]
        inicio = inicio + 1
        local y = math.floor(idx / w)
        local x = idx % w

        local r, g, b = imageData:getPixel(x, y)
        imageData:setPixel(x, y, r, g, b, 0)

        if x > 0     then empilhar(x - 1, y) end
        if x < w - 1 then empilhar(x + 1, y) end
        if y > 0     then empilhar(x, y - 1) end
        if y < h - 1 then empilhar(x, y + 1) end
    end
end
-- Cria uma tabela que cuncionará como a classe FundoCiclico
local FundoCiclico = {}

--permite que instancias criadas herdem os métodos desta tabela
FundoCiclico.__index = FundoCiclico

-- Construtor da classe : recebe a lista de imagens, a altura da faixa e a proporção  de n
function FundoCiclico.new(ListaCaminhoImagens, AlturaFaixaCeu, ProporcaoMistura)
    --Atalho local para modulo graphics do love2d
    local gr = love.graphics
    --Cria o novo objeto (instancia) vinculado à classe FundoCiclico
    local self = setmetatable({}, FundoCiclico)

    --Define a altura do horizonte em pixels (usa 220 como padrão se não for informado)
    self.AlturaFaixa = AlturaFaixaCeu or 220
    -- inicia a tabela que guadará as imagens carregadas na memória
    self.ListaFundos = {}
    -- guarda a largura proporcional de cada fundo na altura do horizonte
    self.LargurasSegmento = {}

    local larguraTotal = 0
    -- Percorre cada caminho de arquivo recebido na lista
    for indice, CaminhoArquivo in ipairs(ListaCaminhoImagens) do
        --Carrega a imagem do dico para a memória de video
        local imgData = love.image.newImageData(CaminhoArquivo)
        removerFundoPreto(imgData, 0.04)
        local ImagemFundo = gr.newImage(imgData)
        --Aplica filtro pixelado  ("nearest") para que a imagem não fique borrada ao ser redimensionada
        ImagemFundo:setFilter("nearest", "nearest")
        --Guarda a imagem carregada na tabela de fundos da instancia
        self.ListaFundos[indice] = ImagemFundo

        -- Mantém a proporção original de cada fundo (sem esmagar ou esticar horizontalmente)
        local proporcaoImg = ImagemFundo:getWidth() / math.max(1, ImagemFundo:getHeight())
        local segW = math.max(64, math.floor(self.AlturaFaixa * proporcaoImg))
        self.LargurasSegmento[indice] = segW
        larguraTotal = larguraTotal + segW
    end

    -- Proporção curta de transição entre um fundo e o próximo (0.0 a 0.25)
    self.ProporcaoMistura = math.min(math.max(ProporcaoMistura or 0.08, 0), 0.25)
    self.LarguraTotalPanorama = larguraTotal

    -- Define uma "tela invisivel " (canvas) com o tamanho total do panorama para pré-renderizar tudo de uma unica vez
    self.CanvasPanorama = gr.newCanvas(self.LarguraTotalPanorama, self.AlturaFaixa)
    self.CanvasPanorama:setFilter("nearest", "nearest")
    -- Chama o metodo interno que desenha e mistura as imagens dentro do canvas
    self:_MontarPanorama()
    -- Retorna a instancia criada
    return self
end

-- Método privado reponsavel por costurar as imagens lado a lado com transição suave dentro do canvas
function FundoCiclico:_MontarPanorama()
    --Atalho local para modulo graphics do love2d
    local gr = love.graphics
    --Guarda quantidade total de imagens de fundo
    local QuantidadeFundos = #self.ListaFundos
    --Salva qual canvas estava ativo antes(geralmente tela principal para restaurá-lo no fina)
    local CanvasAnterior = gr.getCanvas()

    --Redireciona todos os próximos comandos de desenho para dentro do nosso canvas panorâmico
    gr.setCanvas(self.CanvasPanorama)
    -- limpa o canvas pintando tudo de preto sólido antes de começar
    gr.clear(0, 0, 0, 0)

    local PosicaoInicialX = 0
    --Percorre cada uma das imagens para posicioná-las cada uma ao seu respectivo quadrante
    for indice = 1, QuantidadeFundos do
        --pega a imagem do quadrante atual
        local ImagemAtual = self.ListaFundos[indice]
        --Pega a próxima imagem (se estiver na última , o operador % faz com que volte para a primeira)
        local indiceProx = (indice % QuantidadeFundos) + 1
        local ProximaImagem = self.ListaFundos[indiceProx]

        local segW = self.LargurasSegmento[indice]
        local proxSegW = self.LargurasSegmento[indiceProx]

        -- Calcula o fator de escala mantendo a proporção original de cada fundo
        local EscalaAtualX = segW / ImagemAtual:getWidth()
        local EscalaAtualY = self.AlturaFaixa / ImagemAtual:getHeight()

        -- Garante que a cor de desneho esteja branca e 100% opaca
        gr.setColor(1, 1, 1, 1)
        -- desenha a imagem principal em seu respectivo quadrante dentro do canvas
        gr.draw(ImagemAtual, PosicaoInicialX, 0, 0, EscalaAtualX, EscalaAtualY)

        -- verifica se há largura de mistura configurada para fazer o efeito de fusão (crossfade)
        local larguraMistura = math.floor(segW * self.ProporcaoMistura)
        if larguraMistura > 0 then
            -- Faixa curta reduz "fantasmas" e o pedaço de mar a sobressair na base
            local costuraX = PosicaoInicialX + segW
            local metade = math.max(4, math.floor(larguraMistura * 0.35))
            local inicioX = costuraX - metade
            local fimX = costuraX + metade

            local EscalaProximaX = proxSegW / ProximaImagem:getWidth()
            local EscalaProximaY = self.AlturaFaixa / ProximaImagem:getHeight()

            -- 1. Redesenha a borda direita do fundo atual com leve compensação de tom
            local passo = 2
            for x = inicioX, fimX - 1, passo do
                local wFatia = math.min(passo, fimX - x)
                local t = (x - inicioX) / math.max(1, (fimX - inicioX) - 1) -- 0 -> 1

                -- Suaviza a curva de mistura (smoothstep) para evitar degrau brusco
                local s = t * t * (3 - 2 * t)

                -- Leve equilíbrio de tom entre o lado escuro (ex.: fundo-rio-4) e o claro (ex.: fundo-rio-1)
                local brilhoAtual = 1.0 - 0.12 * s
                local brilhoProx  = 0.92 + 0.08 * s

                gr.setScissor(x, 0, wFatia, self.AlturaFaixa)

                -- Base do segmento atual atenuada
                gr.setColor(brilhoAtual, brilhoAtual, brilhoAtual, 1 - s)
                gr.draw(ImagemAtual, PosicaoInicialX, 0, 0, EscalaAtualX, EscalaAtualY)

                -- Entrada do próximo segmento alinhada na costura
                gr.setColor(brilhoProx, brilhoProx, brilhoProx, s)
                gr.draw(ProximaImagem, costuraX - metade, 0, 0, EscalaProximaX, EscalaProximaY)
            end

            -- desativa o recorte de desenho (Scissor) para que os próximos desenhos funcionem na área inteira
            gr.setScissor()
        end

        PosicaoInicialX = PosicaoInicialX + segW
    end

    -- Reseta a cor de desenho para o branco padrão
    gr.setColor(1, 1, 1, 1)
    -- Restaura o alvo de renderização anterior (volta a desenhar na tela principal do jogo)
    gr.setCanvas(CanvasAnterior)
end

-- Método chamada a cada frame no love.draw() para exibir o céu girando conforme o angulo da camera
function FundoCiclico:draw(AnguloCamera, LarguraTela, AlturaHorizonteY)
    --Atalho local para modulo graphics do love2d
    local gr = love.graphics
    --Guarda a largura total do panorama em uma variável para facilitar a leitura
    local LarguraTotal = self.LarguraTotalPanorama
    -- calcula o esticamento vertical necessário para o fundo encostar exatamente na linha do AlturaHorizonte
    local EscalaVertical = AlturaHorizonteY / self.AlturaFaixa

    -- converte angulo da camera (em radianos) para um valor normalizado entre 0.0 e 1.0 (0.0 = 0 graus, 1.0 = 360 graus)
    local ProgressoRotacao = ((AnguloCamera / (2 * math.pi)) % 1 + 1) % 1
    --calcula o deslocamento horizontal negativo para mover o fundo na direção oposta ao giro da camera
    local DeslocamentoOffSetX = -math.floor(ProgressoRotacao * LarguraTotal)

    local inicioCopia = math.floor((-DeslocamentoOffSetX) / LarguraTotal) - 1
    local fimCopia = math.ceil((LarguraTela - DeslocamentoOffSetX) / LarguraTotal) + 1

    -- Desenha cópias lado a lado para criar um loop infinito de rotação contínua
    for IndiceCopia = inicioCopia, fimCopia do
        --calcula a posição na tela onde está copia do panorama será desenhada
        local PosicaoDesenhoX = DeslocamentoOffSetX + (IndiceCopia * LarguraTotal)
        --Otimização: só desenha a cópia se alguma parte dela estiver visível dentro da largura da tela
        if PosicaoDesenhoX + LarguraTotal >= 0 and PosicaoDesenhoX <= LarguraTela then
            --Desenha o canvas pré-redenrizado na tela na posição e escala calculados
            gr.draw(self.CanvasPanorama, PosicaoDesenhoX, 0, 0, 1, EscalaVertical)
        end
    end
end

return FundoCiclico