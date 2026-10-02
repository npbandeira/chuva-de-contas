-- Partículas com gravidade, em três formatos:
--   quadradinho (padrão): estilhaços simples
--   "spark": risco fino e rápido que aponta para onde está indo
--   "chunk": pedaço da conta girando no ar
-- Cada cena guarda a própria lista e chama estas funções nela.
local particles = {}

local GRAVITY = 320

local function add(list, x, y, angle, speed, p)
    p.x, p.y = x, y
    p.vx = math.cos(angle) * speed
    p.vy = math.sin(angle) * speed
    p.t = 0
    p.gravity = p.gravity or GRAVITY
    table.insert(list, p)
end

-- espalha `count` quadradinhos a partir de (x, y) em todas as direções
function particles.burst(list, x, y, color, count, minSpeed, maxSpeed)
    for _ = 1, count or 16 do
        add(list, x, y, math.random() * math.pi * 2, math.random(minSpeed or 60, maxSpeed or 240), {
            color = color,
            size = math.random(3, 6),
            life = 0.4 + math.random() * 0.35,
        })
    end
end

-- riscos brilhantes rápidos, quase sem gravidade
function particles.sparks(list, x, y, color, count, minSpeed, maxSpeed)
    for _ = 1, count or 10 do
        add(list, x, y, math.random() * math.pi * 2, math.random(minSpeed or 220, maxSpeed or 460), {
            shape = "spark",
            color = color,
            size = math.random(2, 3),
            life = 0.2 + math.random() * 0.2,
            gravity = 60,
        })
    end
end

-- pedaços da conta que voam girando, puxados para cima antes de cair
function particles.chunks(list, x, y, color, count)
    for _ = 1, count or 6 do
        local p = {
            shape = "chunk",
            color = color,
            w = math.random(8, 16),
            h = math.random(6, 11),
            rot = math.random() * math.pi * 2,
            spin = (math.random() * 2 - 1) * 10,
            life = 0.55 + math.random() * 0.3,
            gravity = 700,
        }
        add(list, x, y, math.random() * math.pi * 2, math.random(90, 240), p)
        p.vy = p.vy - 160
    end
end

function particles.update(list, dt)
    for i = #list, 1, -1 do
        local p = list[i]
        p.t = p.t + dt
        p.x = p.x + p.vx * dt
        p.y = p.y + p.vy * dt
        p.vy = p.vy + p.gravity * dt
        if p.rot then p.rot = p.rot + p.spin * dt end
        if p.t >= p.life then
            table.remove(list, i)
        end
    end
end

function particles.draw(list)
    for _, p in ipairs(list) do
        local alpha = 1 - p.t / p.life
        local c = p.color
        if p.shape == "spark" then
            love.graphics.setColor(c[1], c[2], c[3], alpha)
            love.graphics.setLineWidth(p.size)
            love.graphics.line(p.x, p.y, p.x - p.vx * 0.04, p.y - p.vy * 0.04)
        elseif p.shape == "chunk" then
            love.graphics.push()
            love.graphics.translate(p.x, p.y)
            love.graphics.rotate(p.rot)
            love.graphics.setColor(c[1], c[2], c[3], alpha)
            love.graphics.rectangle("fill", -p.w / 2, -p.h / 2, p.w, p.h, 2, 2)
            love.graphics.setColor(1, 1, 1, alpha * 0.8)
            love.graphics.setLineWidth(2)
            love.graphics.rectangle("line", -p.w / 2, -p.h / 2, p.w, p.h, 2, 2)
            love.graphics.pop()
        else
            love.graphics.setColor(c[1], c[2], c[3], alpha)
            love.graphics.rectangle("fill", p.x, p.y, p.size, p.size)
        end
    end
end

return particles
