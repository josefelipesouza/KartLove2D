animsprite = {}
animsprite.__index = animsprite

function animsprite.new(img, qfv, qfh, qfr, tmlim, loop)
    local self = setmetatable({}, animsprite)
    local gr = love.graphics

    self.img = type(img) == "string" and gr.newImage(img) or img
    self.img:setFilter("nearest", "nearest")

    local thimg = self.img:getWidth()
    local tvimg = self.img:getHeight()
    local thfra = thimg / qfh
    local tvfra = tvimg / qfv

    self.qfv = qfv
    self.qfh = qfh
    self.thfra = thfra
    self.tvfra = tvfra

    self.frat = 1
    self.tmp = 0
    self.tmlim = tmlim or 0.12
    self.qtfr = qfr or (qfv * qfh)
    self.x, self.y = 0, 0
    self.frame = {}
    self.loop = (loop == nil) and true or loop
    self.ativo = false

    local k = 1
    for i = 0, qfv - 1 do
        for j = 0, qfh - 1 do
            self.frame[k] = gr.newQuad(j * thfra, i * tvfra, thfra, tvfra, thimg, tvimg)
            k = k + 1
        end
    end

    return self
end

function animsprite.atualizar(self, dt)
    if not self.ativo then return end
    self.tmp = self.tmp + dt
    if self.tmp >= self.tmlim then
        self.tmp = 0
        self.frat = self.frat + 1
        if self.frat > self.qtfr then
            self.frat = self.loop and 1 or self.qtfr
        end
    end
end

-- fr: índice do quadro (1..qtfr), sx/sy: escala (use sx negativo para espelhar)
function animsprite.desenhar(self, fr, x, y, sx, sy, rot)
    local quad = self.frame[fr]
    local gr = love.graphics
    if not quad then return end
    

    local px = x or self.x
    local py = y or self.y
    local escX = sx or 1
    local escY = sy or escX
    local ang = rot or 0

    local ox = self.thfra * 0.5
    local oy = self.tvfra * 0.5

    gr.draw(self.img, quad, math.floor(px), math.floor(py), ang, escX, escY, ox, oy)
end