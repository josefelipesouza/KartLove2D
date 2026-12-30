-- ClassActor.lua
require "ClassObject"

ClassActor = setmetatable({}, { __index = ClassObjet })
ClassActor.__index = ClassActor

function ClassActor:new(opts, instance)
    opts = opts or {}
    local obj = ClassObjet.new(
        ClassActor,
        opts.CoordX or 0.5,
        opts.CoordY or 0.85,
        opts.SizeX or 0.04,
        opts.SizeY or 0.04,
        opts.Sprite,
        instance
    )
    setmetatable(obj, self)

    obj.Vel = 0
    obj.MaxSpeed = opts.MaxSpeed or 0.11
    obj.Acceleration = opts.Acceleration or 0.10
    obj.Deceleration = opts.Deceleration or 0.18
    obj.TurnSpeed = opts.TurnSpeed or 2.0
    obj.Especial = opts.Especial or 0
    obj.Mass = opts.Mass or 1
    return obj
end

function ClassActor:AplicarInercia(acelerando, freando, dt)
    if acelerando then
        self.Vel = math.min(self.Vel + self.Acceleration * dt, self.MaxSpeed)
    elseif freando then
        self.Vel = math.max(self.Vel - self.Deceleration * dt, -self.MaxSpeed * 0.5)
    else
        if self.Vel > 0 then
            self.Vel = math.max(0, self.Vel - self.Deceleration * dt)
        elseif self.Vel < 0 then
            self.Vel = math.min(0, self.Vel + self.Deceleration * dt)
        end
    end
end

function ClassActor:Avancar(dt)
    self.CoordX = self.CoordX + math.sin(self.Angulo) * self.Vel * dt
    self.CoordY = self.CoordY - math.cos(self.Angulo) * self.Vel * dt
end