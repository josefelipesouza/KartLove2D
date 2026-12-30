-- ClassObject.lua
ClassObjet = {
    CoordX = 0,
    CoordY = 0,
    SizeX = 0,
    SizeY = 0,
    Angulo = 0,
    Sprite = nil,
    OverlapRight = false,
    OverlapLeft = false,
    OverlapUp = false,
    OverlapDown = false
}
ClassObjet.__index = ClassObjet

function ClassObjet:new(CoordX, CoordY, SizeX, SizeY, Sprite, instance)
    local obj = instance or {}
    setmetatable(obj, self)
    self.__index = self

    obj.CoordX = CoordX or 0
    obj.CoordY = CoordY or 0
    obj.SizeX = SizeX or 0
    obj.SizeY = SizeY or 0
    obj.Angulo = 0
    obj.Sprite = Sprite

    obj.OverlapRight = false
    obj.OverlapLeft = false
    obj.OverlapUp = false
    obj.OverlapDown = false
    return obj
end

function ClassObjet:CheckOverlap(other)
    self.OverlapRight = false
    self.OverlapLeft = false
    self.OverlapUp = false
    self.OverlapDown = false

    local isOverlapping = (self.CoordX < other.CoordX + other.SizeX) and
                          (self.CoordX + self.SizeX > other.CoordX) and
                          (self.CoordY < other.CoordY + other.SizeY) and
                          (self.CoordY + self.SizeY > other.CoordY)
    if not isOverlapping then return false end

    local overlapLeft  = (self.CoordX + self.SizeX) - other.CoordX
    local overlapRight = (other.CoordX + other.SizeX) - self.CoordX
    local overlapUp    = (self.CoordY + self.SizeY) - other.CoordY
    local overlapDown  = (other.CoordY + other.SizeY) - self.CoordY
    local minOverlap   = math.min(overlapLeft, overlapRight, overlapUp, overlapDown)

    if minOverlap == overlapLeft then self.OverlapRight = true
    elseif minOverlap == overlapRight then self.OverlapLeft = true
    elseif minOverlap == overlapUp then self.OverlapDown = true
    elseif minOverlap == overlapDown then self.OverlapUp = true end

    return true
end