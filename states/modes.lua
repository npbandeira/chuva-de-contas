-- Escolha do modo de jogo: um cartão por modo com descrição e recorde.
-- Teclado: setas + ENTER ou as teclas 1-4; mouse/toque: clique no cartão.
local assets = require("src.assets")
local config = require("src.config")
local demo = require("src.demo")
local layout = require("src.layout")
local modes = require("src.modes")
local save = require("src.save")
local statemanager = require("src.statemanager")
local transition = require("src.transition")
local ui = require("src.ui")

local screen = {}

local selected = 1
local t = 0 -- tempo desde que a tela abriu (anima a entrada dos cartões)

-- cartões de cima para baixo, na ordem de modes.ORDER
local function cards()
    local W, H = layout.W, layout.H
    local w = math.min(W - 60, 480)
    local h, gap = 86, 14
    local top = math.max(H * 0.17, (layout.footerButton().y - (h * 4 + gap * 3)) / 2 + 20)
    local list = {}
    for i, id in ipairs(modes.ORDER) do
        list[i] = { id = id, x = (W - w) / 2, y = top + (i - 1) * (h + gap), w = w, h = h }
    end
    return list
end

function screen.enter(previous)
    t = 0
    if previous == "menu" then selected = 1 end
end

local lastMx, lastMy

function screen.update(dt)
    t = t + dt
    demo.update(dt)
    -- o mouse escolhe ao passar por cima (só quando ele se mexe, para não
    -- brigar com as setas do teclado)
    local mx, my = ui.mouse()
    if mx and (mx ~= lastMx or my ~= lastMy) then
        lastMx, lastMy = mx, my
        for i, c in ipairs(cards()) do
            if ui.inside(c, mx, my) then selected = i end
        end
    end
end

local function choose(i)
    local id = modes.ORDER[i]
    selected = i
    assets.play("click")
    if id == "custom" then
        transition.to(function() statemanager.switch("custom") end)
    else
        transition.to(function() statemanager.switch("play", { mode = modes.DEFS[id] }) end)
    end
end

local function back()
    transition.to(function() statemanager.switch("menu") end)
    assets.play("click")
end

function screen.keypressed(key)
    local n = #modes.ORDER
    if key == "up" or key == "w" then
        selected = (selected - 2) % n + 1
        assets.play("click")
    elseif key == "down" or key == "s" then
        selected = selected % n + 1
        assets.play("click")
    elseif key == "return" or key == "kpenter" or key == "space" then
        choose(selected)
    elseif tonumber(key) and modes.ORDER[tonumber(key)] then
        choose(tonumber(key))
    elseif key == "escape" or key == "backspace" then
        back()
    end
end

function screen.pointerpressed(x, y)
    if ui.inside(layout.footerButton(), x, y) then
        back()
        return
    end
    for i, c in ipairs(cards()) do
        if ui.inside(c, x, y) then
            choose(i)
            return
        end
    end
end

local function drawCard(i, c)
    local def = modes.DEFS[c.id]
    local k = math.max(0, math.min(1, (t - i * 0.06) / 0.35))
    if k <= 0 then return end
    local active = i == selected
    local now = love.timer.getTime()
    local col = def.color
    local s = ui.easeOutBack(k) * (active and 1.04 + math.sin(now * 5) * 0.01 or 1)

    love.graphics.push()
    love.graphics.translate(c.x + c.w / 2, c.y + c.h / 2)
    love.graphics.scale(s)
    local x, y, w, h = -c.w / 2, -c.h / 2, c.w, c.h

    if active then
        love.graphics.setColor(col[1], col[2], col[3], 0.35 + math.sin(now * 5) * 0.1)
        love.graphics.rectangle("fill", x - 8, y - 8, w + 16, h + 16, 20, 20)
    end
    love.graphics.setColor(col[1] * 0.35, col[2] * 0.35, col[3] * 0.35)
    love.graphics.rectangle("fill", x, y + 5, w, h, 14, 14)
    local bright = active and 1 or 0.75
    love.graphics.setColor(col[1] * bright, col[2] * bright, col[3] * bright)
    love.graphics.rectangle("fill", x, y, w, h, 14, 14)
    love.graphics.setColor(1, 1, 1, 0.18)
    love.graphics.rectangle("fill", x + 8, y + 5, w - 16, h * 0.25, 8, 8)
    love.graphics.setColor(1, 1, 1, active and 1 or 0.6)
    love.graphics.setLineWidth(active and 4 or 2)
    love.graphics.rectangle("line", x, y, w, h, 14, 14)

    -- nome e recorde na 1ª linha, descrição embaixo
    local big, small = assets.fonts.big, assets.fonts.small
    love.graphics.setFont(big)
    love.graphics.setColor(0, 0, 0, 0.35)
    love.graphics.print(def.name, x + 18, y + 14)
    love.graphics.setColor(1, 1, 1)
    love.graphics.print(def.name, x + 16, y + 12)

    love.graphics.setFont(small)
    local record = save.record(c.id)
    if record then
        love.graphics.setColor(1, 0.9, 0.4)
        love.graphics.printf(record > 0 and ("RECORDE " .. record) or "SEM RECORDE", x, y + 18, w - 16, "right")
    end
    love.graphics.setColor(1, 1, 1, 0.9)
    for j, line in ipairs(def.desc) do
        love.graphics.print(line, x + 16, y + 44 + (j - 1) * 16)
    end

    if not config.mobile then
        love.graphics.setColor(1, 1, 1, 0.5)
        love.graphics.print(tostring(i), x + w + 12, y + h / 2 - 5)
    end
    love.graphics.pop()
end

function screen.draw()
    local W, H = layout.W, layout.H
    demo.draw()
    ui.overlay(0.65)

    local k = math.min(1, t / 0.3)
    ui.printCentered("ESCOLHA O MODO", assets.fonts.big, H * 0.06 + (1 - ui.easeOutBack(k)) * -40, { 1, 0.85, 0.2, k })

    for i, c in ipairs(cards()) do drawCard(i, c) end

    ui.drawFooterButton("VOLTAR", "ESC", 1)
    if not config.mobile then
        love.graphics.setFont(assets.fonts.small)
        love.graphics.setColor(1, 1, 1, 0.4)
        love.graphics.printf("setas + ENTER ou teclas 1-4", 0, H - 20, W, "center")
    end
end

return screen
