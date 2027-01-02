require "shader"
require "ClassPlayer"
local CyclicalBackGround = require "FundoCiclico"
local GridLargada = require "Tracks.pista1_grid"
local ceu
local canvasCeuEspelhado
local ultimoAnguloCam = nil
local offsetCeuPx = 0
local paralaxeCeu = 0.5


local gr = love.graphics
local Track
local backGroundFloor
local mode7Shader
local player

local HorizonBackGround

local cam = {
    x = 0.5,
    y = 0.85,
    angulo = 0,
    horizonte = 0.35,
    escala = 0.10,
    fov = 1.0,
    distAtras = 0.08
}

local gridLargada
local vagasDisponiveis = { 1, 2, 3, 4, 5, 6, 7, 8 }

local fonteTeste = gr.newFont("Fon/DS-DIGIT.TTF", 50)

function love.load()
    
    Track = gr.newImage("Tracks/pista-criativa-1.png")
    Track:setFilter("nearest", "nearest")

    backGroundFloor = gr.newImage("ExternalGroundBackground/floor1.jpg")
    backGroundFloor:setFilter("nearest", "nearest")
    backGroundFloor:setWrap("repeat", "repeat")

    SkyBackground = gr.newImage("SkyBackground/sky2.png")
    SkyBackground:setFilter("linear", "linear")

    HorizonBackGround = CyclicalBackGround.new({
        "HorizonBackGround/fundo-pista-1-1.png",
        "HorizonBackGround/fundo-pista-1-2.png",
        "HorizonBackGround/fundo-pista-1-3.png",
        "HorizonBackGround/fundo-pista-1-4.png",
    }, 240, 0.01)

    local w, h = SkyBackground:getDimensions() -- 750 x 300
    canvasCeuEspelhado = gr.newCanvas(w * 2, h)
    canvasCeuEspelhado:setFilter("linear", "linear")

    local canvasAnterior = gr.getCanvas()
    gr.setCanvas(canvasCeuEspelhado)
    gr.clear(0, 0, 0, 0)
    gr.setColor(1, 1, 1, 1)

    -- Metade 1: imagem original (0 .. 750)
    gr.draw(SkyBackground, 0, 0)
    -- Metade 2: imagem espelhada horizontalmente (750 .. 1500)
    gr.draw(SkyBackground, w * 2, 0, 0, -1, 1)

    gr.setCanvas(canvasAnterior)

    mode7Shader = gr.newShader(Shader)

    gridLargada = GridLargada.criarControle(GridLargada.Pista1.vagas)



    -- 1. Escolha manual da vaga do player (ex.: 1 = posição do P)
    local slotPlayer = 1
    local vagaPlayer = gridLargada:pegar(slotPlayer)

    local spriteKart = gr.newImage("SpritsCars/zeca.png")
    player = ClassPlayer:new({
        CoordX = vagaPlayer.x,
        CoordY = vagaPlayer.y,
        Angulo = vagaPlayer.angulo,
        SizeX = 0.04,
        SizeY = 0.04,
        Sprite = spriteKart,
        MaxSpeed = 0.11,
        Acceleration = 0.15,
        Deceleration = 0.18,
        TurnSpeed = 1.12
    })

    -- Sincroniza câmera logo no frame 1 para não começar "fora" da reta
    cam.angulo = player.Angulo
    player:AtualizarCamera(cam, 1 / 60)

    -- 2. Escolha explícita das vagas dos bots (ex.: lista de slots desejados)
    local slotsBots = { 2, 3, 4, 5, 6, 7, 8 }
    bots = {}

    --[[ implementação de exemplo para criar bots com base nas vagas disponíveis- feat
    for _, slot in ipairs(slotsBots) do
        local vagaBot = gridLargada:pegar(slot)
        local bot = ClassBot:new({ -- ou ClassActor enquanto não finaliza ClassBot
            CoordX = vagaBot.x,
            CoordY = vagaBot.y,
            Angulo = vagaBot.angulo,
            SlotLargada = slot
        })
        table.insert(bots, bot)
    end
    ]]
end

function love.update(dt)
    player:Update(dt)
    player:AtualizarCamera(cam, dt)

    if ultimoAnguloCam == nil then
        ultimoAnguloCam = cam.angulo
        return
    end

    local delta = cam.angulo - ultimoAnguloCam
    if delta > math.pi then
        delta = delta - 2 * math.pi
    elseif delta < -math.pi then
        delta = delta + 2 * math.pi
    end
    ultimoAnguloCam = cam.angulo

    if canvasCeuEspelhado then
        local larguraCiclo = canvasCeuEspelhado:getWidth() -- 1500
        offsetCeuPx = offsetCeuPx - (delta / (2 * math.pi)) * paralaxeCeu * larguraCiclo
        offsetCeuPx = offsetCeuPx % larguraCiclo
    end
end

function love.keypressed(key)
    if key == "escape" then
        love.event.quit()
    end
end

local function desenharSuavizacaoHorizonte(telaW, horizontePx, telaH)
    local alturaFaixa = math.max(12, math.floor(telaH * 0.04))
    local passos = 8

    for i = 0, passos - 1 do
        local t = i / passos
        local alpha = (1.0 - t) * 0.45
        local y = horizontePx + (i / passos) * alturaFaixa
        local h = (alturaFaixa / passos) + 1

        gr.setColor(0.95, 0.80, 0.48, alpha)
        gr.rectangle("fill", 0, y, telaW, h)
    end
    gr.setColor(1, 1, 1, 1)
end

function love.draw()

    local telaW, telaH = gr.getWidth(), gr.getHeight()
    local horizontePx = telaH * cam.horizonte

    if ultimoAnguloCam == nil then
        ultimoAnguloCam = cam.angulo
    end

    local delta = cam.angulo - ultimoAnguloCam
    if delta > math.pi then
        delta = delta - 2 * math.pi
    elseif delta < -math.pi then
        delta = delta + 2 * math.pi
    end
    ultimoAnguloCam = cam.angulo

    gr.clear(0.95, 0.9, 0.5)

    -- 0. Céu 750x300 espelhado com delta contínuo
-- 0. Céu 750x300 espelhado (sem calcular delta aqui)
    local larguraCiclo = canvasCeuEspelhado:getWidth() -- 1500
    local escalaCeuY = horizontePx / canvasCeuEspelhado:getHeight()
    local escalaCeuX = escalaCeuY
    local larguraDesenhada = larguraCiclo * escalaCeuX

    local offsetDesenhado = (offsetCeuPx / larguraCiclo) * larguraDesenhada
    local xInicial = offsetDesenhado - larguraDesenhada

    gr.setColor(1, 1, 1, 1)
    for x = xInicial, telaW + larguraDesenhada, larguraDesenhada do
        gr.draw(canvasCeuEspelhado, x, 0, 0, escalaCeuX, escalaCeuY)
    end

    -- 1. Horizonte do Rio girando com cam.angulo
    HorizonBackGround:draw(cam.angulo, telaW, horizontePx)

    mode7Shader:send("camPos", { cam.x, cam.y })
    mode7Shader:send("camAngulo", cam.angulo)
    mode7Shader:send("horizonte", cam.horizonte)
    mode7Shader:send("escala", cam.escala)
    mode7Shader:send("fov", cam.fov)
    mode7Shader:send("fundoFora", backGroundFloor)

    gr.setShader(mode7Shader)
    gr.draw(Track, 0, 0, 0, telaW / Track:getWidth(), telaH / Track:getHeight())
    gr.setShader()

    -- Suavização 2D na linha do horizonte
    desenharSuavizacaoHorizonte(telaW, horizontePx, telaH)

    -- Sprite do kart centralizado na base da tela (se houver)
    player:DrawHUD(telaW * 0.5, telaH * 0.92)
end


--[[
    gr.setColor(1, 1, 1)
    gr.setFont(fonteTeste)
    gr.print("X: " .. player.CoordX, 20, 20)
    gr.print("Y: " .. player.CoordY, 20, 80)
    gr.print("ANGULO: " .. player.Angulo, 20, 140)
    gr.print("CAM ANG: " .. cam.angulo, 20, 200)
    gr.print("VEL: " .. player.Vel, 20, 260)
    ]]