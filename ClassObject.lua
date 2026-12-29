ClassObjet = {
  
    CoordX = 0,
    CoordY = 0,
    SizeX = 0,
    SizeY = 0,
    Sprite = {},
    OverlapRight = false,
    OverlapLeft = false,
    OverlapUp = false,
    OverlapDown = false,

  }
  
  function ClassObjet:new(CoordX,CoordY,SizeX,SizeY,Sprite,Object)
    
      Object = Object or {}
      setmetatable(Object,self)
      
      self.__index = self
      self.CoordX = CoordX or 0
      self.CoordY = CoordY or 0
      self.SizeX = SizeX or 0
      self.SizeY = SizeY or 0
      self.Sprite = Sprite or {}

      self.OverlapRight = false
      self.OverlapLeft = false
      self.OverlapUp = false
      self.OverlapDown = false

      return Object
    
    end

  function ClassObjet:CheckOverlap(other)
      -- 1. Reseta os estados anteriores a cada verificação
      self.OverlapRight = false
      self.OverlapLeft = false
      self.OverlapUp = false
      self.OverlapDown = false

      -- 2. Verifica se existe sobreposição (AABB) entre self e other
      local isOverlapping = (self.CoordX < other.CoordX + other.SizeX) and
                            (self.CoordX + self.SizeX > other.CoordX) and
                            (self.CoordY < other.CoordY + other.SizeY) and
                            (self.CoordY + self.SizeY > other.CoordY)

      -- Se não houver toque, já encerra retornando false
      if not isOverlapping then
          return false
      end

      -- 3. Calcula o quanto o objeto penetrou em cada um dos 4 lados
      local overlapLeft   = (self.CoordX + self.SizeX) - other.CoordX -- Direita de self bateu na Esquerda de other
      local overlapRight  = (other.CoordX + other.SizeX) - self.CoordX -- Esquerda de self bateu na Direita de other
      local overlapUp     = (self.CoordY + self.SizeY) - other.CoordY -- Base de self bateu no Topo de other
      local overlapDown   = (other.CoordY + other.SizeY) - self.CoordY -- Topo de self bateu na Base de other

      -- 4. Descobre a menor penetração (é ela que indica o lado real da colisão)
      local minOverlap = math.min(overlapLeft, overlapRight, overlapUp, overlapDown)

      if minOverlap == overlapLeft then
          self.OverlapRight = true -- O outro objeto está à DIREITA de self
      elseif minOverlap == overlapRight then
          self.OverlapLeft = true  -- O outro objeto está à ESQUERDA de self
      elseif minOverlap == overlapUp then
          self.OverlapDown = true  -- O outro objeto está ABAIXO de self
      elseif minOverlap == overlapDown then
          self.OverlapUp = true    -- O outro objeto está ACIMA de self
      end

      return true
    end