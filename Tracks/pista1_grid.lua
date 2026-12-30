local GridLargada = {}

local function criarVagasPadrao(baseX, offsetColX, yInicial, passoY, angulo)
    local vagas = {}
    for fila = 0, 3 do
        local y = yInicial + fila * passoY
        vagas[fila * 2 + 1] = { x = baseX,               y = y, angulo = angulo } -- esquerda
        vagas[fila * 2 + 2] = { x = baseX + offsetColX, y = y, angulo = angulo } -- direita
    end
    return vagas
end

GridLargada.Pistas = {
    [1] = {
        resolucao = 2048,
        playerRef = { x = 0.865, y = 0.615, angulo = 0 },
        vagas = {
            [1] = { x = 0.855, y = 0.615, angulo = 0 },
            [2] = { x = 0.905, y = 0.635, angulo = 0 },
            [3] = { x = 0.855, y = 0.655, angulo = 0 },
            [4] = { x = 0.905, y = 0.675, angulo = 0 },
            [5] = { x = 0.855, y = 0.695, angulo = 0 },
            [6] = { x = 0.905, y = 0.715, angulo = 0 },
            [7] = { x = 0.855, y = 0.735, angulo = 0 },
            [8] = { x = 0.905, y = 0.755, angulo = 0 },
        }
    },
    [2] = {
        resolucao = 2048,
        playerRef = { x = 0.885, y = 0.620, angulo = 0 },
        vagas = criarVagasPadrao(0.870, 0.045, 0.620, 0.032, 0)
    },
    [3] = {
        resolucao = 2048,
        playerRef = { x = 0.885, y = 0.635, angulo = 0 },
        vagas = criarVagasPadrao(0.870, 0.045, 0.635, 0.032, 0)
    },
    [4] = {
        resolucao = 2048,
        playerRef = { x = 0.885, y = 0.625, angulo = 0 },
        vagas = criarVagasPadrao(0.870, 0.045, 0.625, 0.032, 0)
    },
    [5] = {
        resolucao = 2048,
        playerRef = { x = 0.885, y = 0.630, angulo = 0 },
        vagas = criarVagasPadrao(0.870, 0.045, 0.630, 0.032, 0)
    },
    [6] = {
        resolucao = 2048,
        playerRef = { x = 0.885, y = 0.625, angulo = 0 },
        vagas = criarVagasPadrao(0.870, 0.045, 0.625, 0.032, 0)
    },
    [7] = {
        resolucao = 2048,
        playerRef = { x = 0.885, y = 0.630, angulo = 0 },
        vagas = criarVagasPadrao(0.870, 0.045, 0.630, 0.032, 0)
    },
    [8] = {
        resolucao = 2048,
        playerRef = { x = 0.885, y = 0.625, angulo = 0 },
        vagas = criarVagasPadrao(0.870, 0.045, 0.625, 0.032, 0)
    },
}

-- Compatibilidade caso algum arquivo ainda leia GridLargada.Pista1
GridLargada.Pista1 = GridLargada.Pistas[1]

function GridLargada.criarControle(vagasBase)
    local estado = {
        vagas = vagasBase,
        ocupadas = {}
    }

    function estado:pegar(slot)
        if not self.vagas[slot] then
            error("Slot de largada invalido: " .. tostring(slot))
        end
        if self.ocupadas[slot] then
            error("Slot de largada ja ocupado: " .. tostring(slot))
        end
        self.ocupadas[slot] = true
        return self.vagas[slot]
    end

    function estado:pegarProximaLivre()
        for i = 1, #self.vagas do
            if not self.ocupadas[i] then
                self.ocupadas[i] = true
                return i, self.vagas[i]
            end
        end
        return nil, nil
    end

    function estado:listarLivres()
        local livres = {}
        for i = 1, #self.vagas do
            if not self.ocupadas[i] then
                table.insert(livres, i)
            end
        end
        return livres
    end

    return estado
end

return GridLargada