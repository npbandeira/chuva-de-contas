-- O mago ao lado da caixa de resposta, que lança feitiços nas contas.
-- `cast` é o tempo restante da pose de lançar (0 = parado). Parado, ele
-- respira e a varinha cintila; ao lançar, pula, o chapéu balança, um
-- círculo mágico gira nos pés e a ponta da varinha brilha forte.
local layout = require("src.layout")

local wizard = {}

wizard.CAST_TIME = 0.25 -- duração da pose de lançar feitiço

local GOLD = { 1, 0.85, 0.3 }

-- ponta da varinha, de onde os feitiços saem
function wizard.wandTip()
    local x, feetY = layout.wizardFeet()
    return x + 14, feetY - 74
end

-- círculo mágico achatado (visto de lado) girando sob os pés
local function drawMagicCircle(k, now)
    love.graphics.setColor(0.7, 0.5, 1, 0.55 * k)
    love.graphics.setLineWidth(2)
    love.graphics.ellipse("line", 0, 2, 30 * k + 8, 8 * k + 2)
    love.graphics.ellipse("line", 0, 2, 20 * k + 6, 5 * k + 1)
    for i = 0, 5 do
        local a = now * 4 + i * math.pi / 3
        love.graphics.setColor(1, 0.9, 0.5, 0.9 * k)
        love.graphics.circle("fill", math.cos(a) * (30 * k + 8), 2 + math.sin(a) * (8 * k + 2), 2)
    end
end

-- estrela de 4 pontas (brilho da varinha)
local function twinkle(x, y, r, rotation)
    love.graphics.push()
    love.graphics.translate(x, y)
    love.graphics.rotate(rotation)
    love.graphics.polygon("fill", 0, -r, r * 0.25, -r * 0.25, r, 0, r * 0.25, r * 0.25,
        0, r, -r * 0.25, r * 0.25, -r, 0, -r * 0.25, -r * 0.25)
    love.graphics.pop()
end

function wizard.draw(cast)
    local x, feetY = layout.wizardFeet()
    local now = love.timer.getTime()
    local castT = math.min(1, cast / wizard.CAST_TIME) -- 1 = acabou de lançar, 0 = parado
    local hop = math.sin(castT * math.pi) * 10         -- pequeno salto ao lançar o feitiço
    local breathe = math.sin(now * 2.2) * 1.5          -- respiração parado

    love.graphics.push()
    love.graphics.translate(x, feetY)

    love.graphics.setColor(0, 0, 0, 0.25 - castT * 0.1)
    love.graphics.ellipse("fill", 0, 4, 16 - hop * 0.4, 5)
    if castT > 0 then drawMagicCircle(castT, now) end

    love.graphics.translate(0, -hop)

    -- aura roxa atrás do corpo enquanto lança
    if castT > 0 then
        love.graphics.setColor(0.6, 0.4, 1, 0.3 * castT)
        love.graphics.circle("fill", 0, -45, 34 + castT * 8)
    end

    -- robe (estica um pouco ao pular, achata ao respirar)
    local robeTop = -46 - castT * 4 + breathe
    love.graphics.setColor(0.35, 0.25, 0.7)
    love.graphics.polygon("fill", -16, 0, 16, 0, 10, robeTop, -10, robeTop)
    love.graphics.setColor(0.9, 0.75, 0.2)
    love.graphics.rectangle("fill", -12, -18 + breathe * 0.5, 24, 5)

    -- cabeça e chapéu (o chapéu balança para trás ao lançar)
    local headY = -56 - castT * 4 + breathe
    love.graphics.setColor(0.95, 0.8, 0.65)
    love.graphics.circle("fill", 0, headY, 11)
    love.graphics.push()
    love.graphics.translate(0, headY - 6)
    love.graphics.rotate(-castT * 0.35 + math.sin(now * 1.7) * 0.04)
    love.graphics.setColor(0.3, 0.2, 0.6)
    love.graphics.polygon("fill", -13, 0, 13, 0, 0, -33)
    love.graphics.setColor(0.9, 0.75, 0.2)
    love.graphics.circle("fill", 0, -33, 3.5)
    love.graphics.pop()

    -- varinha: gira de "descansando" para "apontada pro alto" ao acertar
    local angle = -0.5 - castT * 1.7
    love.graphics.push()
    love.graphics.translate(14, -40 + breathe)
    love.graphics.rotate(angle)
    love.graphics.setColor(0.5, 0.35, 0.2)
    love.graphics.setLineWidth(4)
    love.graphics.line(0, 0, 0, -34)
    -- ponta: brilho que cresce ao lançar e cintila parado
    love.graphics.setColor(GOLD[1], GOLD[2], GOLD[3], 0.25 + castT * 0.35)
    love.graphics.circle("fill", 0, -34, 9 + castT * 9)
    love.graphics.setColor(1, 0.9, 0.4, 0.6 + castT * 0.4)
    love.graphics.circle("fill", 0, -34, 5 + castT * 3)
    love.graphics.setColor(1, 1, 1, 0.5 + 0.5 * math.abs(math.sin(now * 3)))
    twinkle(0, -34, 6 + castT * 10, now * 2)
    love.graphics.pop()

    love.graphics.pop()
end

return wizard
