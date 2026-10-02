-- Efeitos visuais de uma cena: partículas, clarões e ondas de choque, mais
-- receitas prontas (explosão de conta, faísca da varinha, poeira no chão).
-- Só enfeite: nada aqui muda as regras do jogo.
local particles = require("src.particles")

local FX = {}
FX.__index = FX

local WHITE = { 1, 1, 1 }
local GOLD = { 1, 0.85, 0.3 }

function FX.new()
    return setmetatable({ particles = {}, rings = {}, flashes = {} }, FX)
end

function FX:burst(x, y, color, count, minSpeed, maxSpeed)
    particles.burst(self.particles, x, y, color, count, minSpeed, maxSpeed)
end

function FX:sparks(x, y, color, count, minSpeed, maxSpeed)
    particles.sparks(self.particles, x, y, color, count, minSpeed, maxSpeed)
end

-- onda de choque: anel que cresce até `radius` e some
function FX:ring(x, y, color, radius, life, width)
    table.insert(self.rings, {
        x = x, y = y, color = color, radius = radius,
        t = 0, life = life or 0.35, width = width or 4,
    })
end

-- clarão redondo que encolhe rápido
function FX:flash(x, y, radius, life, color)
    table.insert(self.flashes, {
        x = x, y = y, radius = radius, color = color or WHITE,
        t = 0, life = life or 0.15,
    })
end

-- explosão de uma conta acertada; `scale` > 1 para chefe/poder
function FX:explode(x, y, color, scale)
    scale = scale or 1
    self:flash(x, y, 34 * scale, 0.16)
    self:ring(x, y, color, 78 * scale, 0.38, 5)
    self:ring(x, y, WHITE, 48 * scale, 0.24, 2)
    particles.burst(self.particles, x, y, color, math.floor(14 * scale))
    particles.sparks(self.particles, x, y, GOLD, math.floor(10 * scale))
    particles.chunks(self.particles, x, y, color, math.floor(5 * scale))
end

-- brilho na ponta da varinha no momento em que o feitiço sai
function FX:castFlash(x, y)
    self:flash(x, y, 18, 0.14, GOLD)
    self:ring(x, y, GOLD, 26, 0.22, 2)
    particles.sparks(self.particles, x, y, GOLD, 6, 120, 260)
end

-- conta batendo no chão: poeira subindo e um anel achatado
function FX:groundHit(x, y, color)
    particles.burst(self.particles, x, y, { 0.6, 0.55, 0.5 }, 12, 40, 160)
    particles.chunks(self.particles, x, y, color, 3)
    self:ring(x, y, { 0.9, 0.25, 0.25 }, 60, 0.3, 3)
end

local function age(list, dt)
    for i = #list, 1, -1 do
        local e = list[i]
        e.t = e.t + dt
        if e.t >= e.life then table.remove(list, i) end
    end
end

function FX:update(dt)
    particles.update(self.particles, dt)
    age(self.rings, dt)
    age(self.flashes, dt)
end

function FX:draw()
    for _, f in ipairs(self.flashes) do
        local k = f.t / f.life
        love.graphics.setColor(f.color[1], f.color[2], f.color[3], 0.9 * (1 - k))
        love.graphics.circle("fill", f.x, f.y, f.radius * (1 - k * 0.5))
    end
    for _, r in ipairs(self.rings) do
        local k = r.t / r.life
        local ease = 1 - (1 - k) ^ 3 -- abre rápido e desacelera
        love.graphics.setColor(r.color[1], r.color[2], r.color[3], 1 - k)
        love.graphics.setLineWidth(math.max(1, r.width * (1 - k)))
        love.graphics.circle("line", r.x, r.y, r.radius * ease)
    end
    particles.draw(self.particles)
end

return FX
