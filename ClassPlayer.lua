require "ClassActor"
require "animsprite"

ClassPlayer = setmetatable({}, { __index = ClassActor })
ClassPlayer.__index = ClassPlayer

function ClassPlayer:new(opts, instance)
    opts = opts or {}
    local obj = ClassActor.new(ClassPlayer, opts, instance)
    setmetatable(obj, self)

    -- Spritesheet 3x4: linha 1 = quadros 1..4 (virada)
    obj.UltimoTurnDir = 0 -- -1 = esquerda, 1 = direita(não usado será usado para refinar animação mais á frente no projeto)
    obj.Anim = opts.Anim or animsprite.new("SpritsCars/zeca.png", 3, 4, 12, 0.10, true)
    obj.TurnFrame = 1.0      -- 1 = reto, até 4 = esterço máximo
    obj.TurnDir = 0          -- -1 esquerda, 0 reto, 1 direita
    obj.TurnAtual = 0
    obj.SpriteScale = opts.SpriteScale or 0.5

    return obj
end

local function normalizarAngulo(ang)
    return (ang + math.pi) % (2 * math.pi) - math.pi
end

function ClassPlayer:HandleInput(dt)
    local dir = 0
    if love.keyboard.isDown("left") then
        dir = -1
    elseif love.keyboard.isDown("right") then
        dir = 1
    end
    self.TurnDir = dir

    local acelerando = love.keyboard.isDown("up")
    local freando = love.keyboard.isDown("down")
    self:AplicarInercia(acelerando, freando, dt)

    local velMax = math.max(self.MaxSpeed or 0.11, 0.0001)
    local razaoVel = math.abs(self.Vel) / velMax -- 0 quando parado, 1 na velocidade máxima

    -- Rampa do esterço visual/físico: só acumula se houver movimento
    local alvoGiro = (razaoVel > 0.001) and (dir * 10.0) or 0
    local taxaRampa = (dir ~= 0 and razaoVel > 0.001) and 8.0 or 16.0
    self.TurnAtual = (self.TurnAtual or 0) + (alvoGiro - (self.TurnAtual or 0)) * math.min(taxaRampa * dt, 1)

    if math.abs(self.Vel) <= 0.0005 then
        self.Vel = 0
        self.TurnAtual = 0
        return
    end

    -- Giro estritamente proporcional à velocidade (0 parado; inverte o sentido na ré)
    local sentido = (self.Vel < 0) and -1 or 1
    local proporcao = math.min(razaoVel, 1.0)
    local giroFrame = dir * self.TurnSpeed * proporcao * sentido * dt

    self.Angulo = normalizarAngulo(self.Angulo + giroFrame)
end

function ClassPlayer:AtualizarAnimacao(dt)
    local velAnim = 7.0 -- velocidade da transição entre 1, 2, 3 e 4
    if self.TurnDir ~= 0 then
        self.TurnFrame = math.min(4.0, self.TurnFrame + velAnim * dt)
    else
        self.TurnFrame = math.max(1.0, self.TurnFrame - velAnim * dt)
    end
end

function ClassPlayer:Update(dt)
    self:HandleInput(dt)
    self:Avancar(dt)
    self:AtualizarAnimacao(dt)
end

function ClassPlayer:AtualizarCamera(cam, dt)
    cam.x = self.CoordX - math.sin(self.Angulo) * cam.distAtras
    cam.y = self.CoordY + math.cos(self.Angulo) * cam.distAtras

    local delta = normalizarAngulo(self.Angulo - cam.angulo)
    local suavidade = (math.abs(self.Vel) < 0.005) and 28.0 or 16.0
    cam.angulo = normalizarAngulo(cam.angulo + delta * math.min(suavidade * dt, 1))
end

function ClassPlayer:DrawHUD(x, y)
    if not self.Anim then return end
    local gr = love.graphics

    local frameIndex = math.floor(self.TurnFrame + 0.5) -- 1..4 (sempre linha 1)
    frameIndex = math.max(1, math.min(4, frameIndex))

    local sx = self.SpriteScale
    if self.TurnDir < 0 then
        sx = -self.SpriteScale -- espelha os quadros 1..4 para virar à esquerda
    end

    gr.setColor(1, 1, 1, 1)
    self.Anim:desenhar(frameIndex, x, y, sx, self.SpriteScale, 0)
end