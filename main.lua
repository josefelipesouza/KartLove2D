require "shader"
local pista
local mode7Shader
local canvas
gr = love.graphics


-- Agora o carro é a referência principal
local kart = {
    x = 0.5,
    y = 0.85,
    angulo = 0,
    vel = 0
}

-- A câmera apenas segue o kart por trás
local cam = {
    x = 0.5,
    y = 0.85,
    angulo = 0,
    horizonte = 0.35,
    escala = 0.10,
    fov = 1.0,
    distAtras = 0.08 -- distância da câmera atrás do kart (ajuste entre 0.05 e 0.15)
}

fonteTeste = gr.newFont("Fon/DS-DIGIT.TTF", 50)


function love.load()
    local w, h = love.graphics.getDimensions()
    pista = love.graphics.newImage("Tracks/pista1TR.png")
    pista:setFilter("nearest", "nearest") -- visual pixelado estilo SNES/GBA

    mode7Shader = love.graphics.newShader(Shader)
    -- Canvas do tamanho da tela serve como "quadro" onde o shader vai desenhar
    canvas = love.graphics.newCanvas(love.graphics.getDimensions())
end

function love.update(dt)
    local velRot = 2.0
    local aceleracao = 0.10
    local velMax = 0.11
    local atrito = 0.18

    -- Girar o kart
    if love.keyboard.isDown("left")  then kart.angulo = kart.angulo - velRot * dt end
    if love.keyboard.isDown("right") then kart.angulo = kart.angulo + velRot * dt end

    -- Acelerar / desacelerar com inércia simples
    if love.keyboard.isDown("up") then
        kart.vel = math.min(kart.vel + aceleracao * dt, velMax)
    elseif love.keyboard.isDown("down") then
        kart.vel = math.max(kart.vel - aceleracao * dt, -velMax * 0.5)
    else
        -- Desaceleração natural
        if kart.vel > 0 then
            kart.vel = math.max(0, kart.vel - atrito * dt)
        elseif kart.vel < 0 then
            kart.vel = math.min(0, kart.vel + atrito * dt)
        end
    end

    -- Move o kart na direção que ele aponta
    kart.x = kart.x + math.sin(kart.angulo) * kart.vel * dt
    kart.y = kart.y - math.cos(kart.angulo) * kart.vel * dt

    -- Posiciona a câmera sempre ATRÁS do kart
    cam.x = kart.x - math.sin(kart.angulo) * cam.distAtras
    cam.y = kart.y + math.cos(kart.angulo) * cam.distAtras

    -- Acompanha o ângulo do kart suavemente (efeito elástico estilo Mario Kart)
    local suavidade = 6.0 * dt
    cam.angulo = cam.angulo + (kart.angulo - cam.angulo) * math.min(suavidade, 1)
end

function love.keypressed(key)
    if key == "escape" then
        love.event.quit()
    end
end

function love.draw()
    -- Fundo do céu (parte acima do horizonte)
    love.graphics.clear(0.95, 0.9, 0.5)

    -- Envia os valores atuais para o shader
    mode7Shader:send("camPos", { cam.x, cam.y })
    mode7Shader:send("camAngulo", cam.angulo)
    mode7Shader:send("horizonte", cam.horizonte)
    mode7Shader:send("escala", cam.escala)
    mode7Shader:send("fov", cam.fov)

    -- Desenha a pista passando pelo shader
    love.graphics.setShader(mode7Shader)
    love.graphics.draw(pista, 0, 0, 0,
        love.graphics.getWidth() / pista:getWidth(),
        love.graphics.getHeight() / pista:getHeight()
    )
    love.graphics.setShader()
    
    gr.setColor(1, 1, 1)
    gr.setFont(fonteTeste)

    local y = 20

    for atributo, valor in pairs(cam) do

        gr.print(atributo .. ": " .. valor, 20, y)

        y = y + 60

    end
    
end