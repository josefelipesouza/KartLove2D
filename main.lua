require "shader"
require "ClassPlayer"
local FundoCiclico = require "FundoCiclico"
local GridLargada = require "Tracks.pista1_grid"

local gr = love.graphics
local pista
local mode7Shader
local player

local fundoRio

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
    pista = gr.newImage("Tracks/pista-criativa-6.png")
    pista:setFilter("nearest", "nearest")

    mode7Shader = gr.newShader(Shader)

    gridLargada = GridLargada.criarControle(GridLargada.Pista1.vagas)

    fundoRio = FundoCiclico.new({
        "Tracks/FundoPista6/fundo-pista-6-1.png", -- topo / borda 1
        "Tracks/FundoPista6/fundo-pista-6-2.png", -- esquerda / borda 2
        "Tracks/FundoPista6/fundo-pista-6-3.png", -- baixo / borda 3
        "Tracks/FundoPista6/fundo-pista-6-4.png", -- direita / borda 4
    }, 240, 0.01)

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
end

function love.keypressed(key)
    if key == "escape" then
        love.event.quit()
    end
end

function love.draw()
    local telaW, telaH = gr.getWidth(), gr.getHeight()
    local horizontePx = telaH * cam.horizonte

    gr.clear(0.95, 0.9, 0.5)

    -- 1. Céu / horizonte girando com cam.angulo
    fundoRio:draw(cam.angulo, telaW, horizontePx)

    mode7Shader:send("camPos", { cam.x, cam.y })
    mode7Shader:send("camAngulo", cam.angulo)
    mode7Shader:send("horizonte", cam.horizonte)
    mode7Shader:send("escala", cam.escala)
    mode7Shader:send("fov", cam.fov)

    gr.setShader(mode7Shader)
    gr.draw(pista, 0, 0, 0, gr.getWidth() / pista:getWidth(), gr.getHeight() / pista:getHeight())
    gr.setShader()

    -- Sprite do kart centralizado na base da tela (se houver)
    player:DrawHUD(gr.getWidth() * 0.5, gr.getHeight() * 0.92)

--[[
    gr.setColor(1, 1, 1)
    gr.setFont(fonteTeste)
    gr.print("X: " .. player.CoordX, 20, 20)
    gr.print("Y: " .. player.CoordY, 20, 80)
    gr.print("ANGULO: " .. player.Angulo, 20, 140)
    gr.print("CAM ANG: " .. cam.angulo, 20, 200)
    gr.print("VEL: " .. player.Vel, 20, 260)
    ]]
    
end