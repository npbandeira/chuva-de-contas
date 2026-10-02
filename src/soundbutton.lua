-- Botão de som (menu e pausa), com 3 estados que se alternam a cada toque:
-- música e efeitos, só efeitos, sem som. A escolha fica salva. Ao trocar,
-- aparece por um instante o nome do estado ao lado do botão.
local assets = require("src.assets")
local layout = require("src.layout")
local music = require("src.music")
local save = require("src.save")
local ui = require("src.ui")

local soundbutton = {}

local LABELS = { "MUSICA E EFEITOS", "SO EFEITOS", "SEM SOM" }
local TOAST_TIME = 1.4

local toast = 0

-- aplica o estado salvo na música e nos efeitos
function soundbutton.apply()
    music.setMuted(save.sound ~= 1)
    assets.muted = save.sound == 3
end

function soundbutton.cycle()
    save.sound = save.sound % 3 + 1
    save.saveSound()
    soundbutton.apply()
    toast = TOAST_TIME
    assets.play("click")
end

function soundbutton.update(dt)
    toast = math.max(0, toast - dt)
end

-- devolve true quando o toque/clique foi no botão
function soundbutton.pointerpressed(x, y)
    if ui.inside(layout.soundButton, x, y, 10) then
        soundbutton.cycle()
        return true
    end
    return false
end

function soundbutton.draw()
    local r = layout.soundButton
    local state = save.sound
    love.graphics.setColor(0, 0, 0, ui.hovered(r) and 0.55 or 0.35)
    love.graphics.rectangle("fill", r.x, r.y, r.w, r.h, 8, 8)

    -- alto-falante
    local x, cy = r.x + 6, r.y + r.h / 2
    love.graphics.setColor(1, 1, 1, 0.9)
    love.graphics.rectangle("fill", x, cy - 4, 5, 8)
    love.graphics.polygon("fill", x + 5, cy - 4, x + 12, cy - 10, x + 12, cy + 10, x + 5, cy + 4)

    love.graphics.setLineWidth(2)
    if state == 3 then
        -- X: sem som
        love.graphics.setColor(1, 0.4, 0.4)
        love.graphics.line(x + 16, cy - 5, x + 24, cy + 5)
        love.graphics.line(x + 16, cy + 5, x + 24, cy - 5)
    else
        -- ondas: duas com música, uma só com os efeitos
        love.graphics.arc("line", "open", x + 12, cy, 6, -0.8, 0.8)
        if state == 1 then
            love.graphics.arc("line", "open", x + 12, cy, 11, -0.8, 0.8)
        end
    end

    if toast > 0 then
        local font = assets.fonts.small
        local text = LABELS[state]
        local a = math.min(1, toast / 0.3)
        local w, h = font:getWidth(text) + 20, 22
        local tx, ty = r.x + r.w + 8, r.y + (r.h - h) / 2
        love.graphics.setColor(0, 0, 0, 0.6 * a)
        love.graphics.rectangle("fill", tx, ty, w, h, h / 2, h / 2)
        love.graphics.setFont(font)
        love.graphics.setColor(1, 1, 1, a)
        love.graphics.printf(text, tx, ty + (h - font:getHeight()) / 2, w, "center")
    end
end

return soundbutton
