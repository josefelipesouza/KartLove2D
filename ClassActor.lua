require "ClassObject"

ClassActor = ClassObjet:new()

function ClassActor:new(MaxSpeed,Acceleration,Deceleration,Especial,Mass)

  Object = Object or ClassObjet:new(CoordX,CoordY,SizeX,SizeY,Sprite,Object)
  setmetatable(Object,self)
  
  self.__index = self
  self.MaxSpeed = MaxSpeed or 0
  self.Acceleration = Acceleration or 0
  self.Deceleration = Deceleration or 0
  self.Especial = Especial or 0
  self.Mass = Mass or 0

  return Object
    
end

