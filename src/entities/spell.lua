-- Feitiço que sai da varinha do mago e voa em arco até a conta acertada,
-- deixando um rastro brilhante. A conta já saiu do jogo, mas continua na
-- tela congelada e piscando até o feitiço chegar (update devolve true).
local theme = require("src.theme")
local wizard = require("src.entities.wizard")

local Spell = {}
Spell.__index = Spell

local DEFAULT_COLOR = { 1, 0.85, 0.2 }
local TRAIL_EVERY = 0.012 -- intervalo entre pontos do rastro
local TRAIL_LIFE = 0.22
local ARC = 40            -- altura do arco do voo

-- `text` (opcional) são os pontos que aparecem quando ele chega
function Spell.new(card, life, text)
    local x, y = wizard.wandTip()
    local tx, ty = card:center()
    card.dying = true
    return setmetatable({
        x = x, y = y, tx = tx, ty = ty,
        t = 0, life = life,
        color = theme.op[card.op] or DEFAULT_COLOR,
        text = text,
        card = card,
        trail = {},
        trailTimer = 0,
    }, Spell)
end

function Spell:position()
    local progress = math.min(1, self.t / self.life)
    local x = self.x + (self.tx - self.x) * progress
    local y = self.y + (self.ty - self.y) * progress - math.sin(progress * math.pi) * ARC
    return x, y
end

-- avança o voo; `fx` (opcional) recebe faíscas soltas pelo caminho.
-- Devolve true quando chegou no alvo
function Spell:update(dt, fx)
    self.t = self.t + dt
    for i = #self.trail, 1, -1 do
        local p = self.trail[i]
        p.t = p.t + dt
        if p.t >= TRAIL_LIFE then table.remove(self.trail, i) end
    end
    self.trailTimer = self.trailTimer - dt
    if self.trailTimer <= 0 then
        self.trailTimer = TRAIL_EVERY
        local x, y = self:position()
        table.insert(self.trail, { x = x, y = y, t = 0 })
        if fx and math.random() < 0.5 then
            fx:sparks(x, y, self.color, 1, 30, 90)
        end
    end
    return self.t >= self.life
end

function Spell:draw()
    self.card:draw()

    for _, p in ipairs(self.trail) do
        local k = 1 - p.t / TRAIL_LIFE
        love.graphics.setColor(self.color[1], self.color[2], self.color[3], 0.5 * k)
        love.graphics.circle("fill", p.x, p.y, 3 + 8 * k)
    end

    local x, y = self:position()
    local pulse = 1 + math.sin(self.t * 60) * 0.15
    love.graphics.setColor(self.color[1], self.color[2], self.color[3], 0.35)
    love.graphics.circle("fill", x, y, 18 * pulse)
    love.graphics.setColor(self.color[1], self.color[2], self.color[3], 0.7)
    love.graphics.circle("fill", x, y, 11 * pulse)
    love.graphics.setColor(1, 1, 1)
    love.graphics.circle("fill", x, y, 6)

    -- estrelinha girando no centro do feitiço
    love.graphics.push()
    love.graphics.translate(x, y)
    love.graphics.rotate(self.t * 18)
    love.graphics.setLineWidth(2)
    love.graphics.line(-10, 0, 10, 0)
    love.graphics.line(0, -10, 0, 10)
    love.graphics.pop()
end

return Spell
