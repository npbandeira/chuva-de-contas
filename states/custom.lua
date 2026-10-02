-- Tela do modo CUSTOM: o jogador monta as regras (operações, vidas,
-- velocidade, nível inicial, contas especiais e destaque das contas) e as
-- escolhas ficam salvas para a próxima vez.
-- Teclado: cima/baixo escolhem a linha, esquerda/direita mudam o valor,
-- ENTER liga/desliga. Mouse/toque: setas, fichas e botões da linha.
local assets = require("src.assets")
local config = require("src.config")
local demo = require("src.demo")
local layout = require("src.layout")
local modes = require("src.modes")
local save = require("src.save")
local statemanager = require("src.statemanager")
local theme = require("src.theme")
local transition = require("src.transition")
local ui = require("src.ui")

local custom = {}

local OP_LABEL = { ["+"] = "+", ["-"] = "-", ["x"] = "x", ["/"] = "÷" }

local function onOff(v) return v and "LIGADO" or "DESLIGADO" end

local function wrap(i, n) return (i - 1) % n + 1 end

-- linhas de fichas: cada ficha liga/desliga um item; pelo menos uma fica ligada
local OPS_CHIPS = {
    items = modes.OPS, size = 36, perLine = 4,
    set = function(s) return s.ops end,
    text = function(op) return OP_LABEL[op] end,
    color = function(op) return theme.op[op] end,
}
local TABLE_CHIPS = {
    items = modes.TABLES, size = 28, perLine = 5,
    set = function(s) return s.tables end,
    text = tostring,
    color = function() return theme.op["x"] end,
}

-- tabuadas só valem para x e ÷: sem nenhuma das duas, a linha fica apagada
local function tablesInUse(s)
    return s.ops["x"] or s.ops["/"]
end

-- cada linha: rótulo, texto do valor e como o valor muda (dir = -1 ou +1),
-- ou `chips` para uma linha de fichas
local ROWS = {
    { id = "ops", label = "OPERACOES", chips = OPS_CHIPS, cursor = 1 },
    { id = "tables", label = "TABUADAS", chips = TABLE_CHIPS, cursor = 1, enabled = tablesInUse },
    {
        id = "lives", label = "VIDAS",
        value = function(s) return modes.LIVES[s.lives] > 0 and tostring(modes.LIVES[s.lives]) or "INFINITAS" end,
        change = function(s, dir) s.lives = wrap(s.lives + dir, #modes.LIVES) end,
    },
    {
        id = "speed", label = "VELOCIDADE",
        value = function(s) return modes.SPEEDS[s.speed].label end,
        change = function(s, dir) s.speed = wrap(s.speed + dir, #modes.SPEEDS) end,
    },
    {
        id = "startLevel", label = "NIVEL INICIAL",
        value = function(s) return tostring(s.startLevel) end,
        change = function(s, dir) s.startLevel = wrap(s.startLevel + dir, modes.MAX_START_LEVEL) end,
    },
    {
        id = "specials", label = "ESPECIAIS",
        value = function(s) return onOff(s.specials) end,
        change = function(s) s.specials = not s.specials end,
    },
    {
        id = "highlight", label = "DESTACAR CONTAS",
        value = function(s) return onOff(s.highlight) end,
        change = function(s) s.highlight = not s.highlight end,
    },
    {
        id = "keepCombo", label = "MANTER COMBO",
        value = function(s) return s.keepCombo and "SIM" or "NAO" end,
        change = function(s) s.keepCombo = not s.keepCombo end,
    },
    { id = "play", label = "JOGAR" },
}

local selected = 1
local t = 0
local lastMx, lastMy

-- retângulos de cada linha e das áreas clicáveis dentro dela
local function rows()
    local W, H = layout.W, layout.H
    local w = math.min(W - 40, 600)
    local baseH, gap = 42, 5
    local y = H * 0.12
    local list = {}
    for i, row in ipairs(ROWS) do
        local h = baseH
        local chips = row.chips
        local lines, cgap = 1, 6
        if chips then
            lines = math.ceil(#chips.items / chips.perLine)
            h = math.max(baseH, lines * chips.size + (lines - 1) * cgap + 10)
        end
        local r = { row = row, x = (W - w) / 2, y = y, w = w, h = h }
        local vw = 240
        local vx = r.x + r.w - vw - 10
        r.value = { x = vx, y = r.y, w = vw, h = h }
        r.left = { x = vx, y = r.y + 6, w = 34, h = h - 12 }
        r.right = { x = vx + vw - 34, y = r.y + 6, w = 34, h = h - 12 }
        if chips then
            -- fichas centradas na área do valor, em fileiras de `perLine`
            r.chips = {}
            local size = chips.size
            local lineW = chips.perLine * size + (chips.perLine - 1) * cgap
            local top = r.y + (h - (lines * size + (lines - 1) * cgap)) / 2
            for j, item in ipairs(chips.items) do
                local col, line = (j - 1) % chips.perLine, math.floor((j - 1) / chips.perLine)
                r.chips[j] = {
                    item = item,
                    x = vx + (vw - lineW) / 2 + col * (size + cgap),
                    y = top + line * (size + cgap),
                    w = size, h = size,
                }
            end
        end
        list[i] = r
        y = y + h + gap
    end
    return list
end

function custom.enter()
    t = 0
    selected = 1
end

function custom.update(dt)
    t = t + dt
    demo.update(dt)
    -- o mouse escolhe a linha só quando se mexe, para não brigar com o teclado
    local mx, my = ui.mouse()
    if mx and (mx ~= lastMx or my ~= lastMy) then
        lastMx, lastMy = mx, my
        for i, r in ipairs(rows()) do
            if ui.inside(r, mx, my) then selected = i end
        end
    end
end

local function changed()
    save.saveCustom()
    assets.play("click")
end

-- liga/desliga uma ficha; pelo menos uma da linha precisa continuar ligada
local function toggleChip(row, item)
    local set = row.chips.set(save.custom)
    if set[item] then
        local on = 0
        for _, other in ipairs(row.chips.items) do
            if set[other] then on = on + 1 end
        end
        if on <= 1 then
            assets.play("wrong")
            return
        end
    end
    set[item] = not set[item]
    changed()
end

local function start()
    assets.play("click")
    local mode = modes.custom(save.custom)
    transition.to(function() statemanager.switch("play", { mode = mode }) end)
end

local function back()
    transition.to(function() statemanager.switch("modes") end)
    assets.play("click")
end

local function change(row, dir)
    if row.change then
        row.change(save.custom, dir)
        changed()
    end
end

function custom.keypressed(key)
    local row = ROWS[selected]
    if key == "up" or key == "w" then
        selected = wrap(selected - 1, #ROWS)
    elseif key == "down" or key == "s" or key == "tab" then
        selected = wrap(selected + 1, #ROWS)
    elseif key == "left" or key == "a" or key == "right" or key == "d" then
        local dir = (key == "left" or key == "a") and -1 or 1
        if row.chips then
            row.cursor = wrap(row.cursor + dir, #row.chips.items)
        else
            change(row, dir)
        end
    elseif key == "return" or key == "kpenter" or key == "space" then
        if row.chips then
            toggleChip(row, row.chips.items[row.cursor])
        elseif row.id == "play" then
            start()
        else
            change(row, 1)
        end
    elseif key == "escape" or key == "backspace" then
        back()
    end
end

function custom.pointerpressed(x, y)
    if ui.inside(layout.footerButton(), x, y) then
        back()
        return
    end
    for i, r in ipairs(rows()) do
        if ui.inside(r, x, y) then
            selected = i
            local row = r.row
            if row.id == "play" then
                start()
            elseif row.chips then
                for j, chip in ipairs(r.chips) do
                    if ui.inside(chip, x, y, 3) then
                        row.cursor = j
                        toggleChip(row, chip.item)
                    end
                end
            elseif ui.inside(r.left, x, y, 6) then
                change(row, -1)
            elseif ui.inside(r.right, x, y, 6) or ui.inside(r.value, x, y) then
                change(row, 1)
            end
            return
        end
    end
end

local function drawArrow(r, dir, alpha)
    local cx, cy = r.x + r.w / 2, r.y + r.h / 2
    love.graphics.setColor(1, 1, 1, 0.15 * alpha)
    love.graphics.rectangle("fill", r.x, r.y, r.w, r.h, 8, 8)
    love.graphics.setColor(1, 1, 1, alpha)
    love.graphics.polygon("fill", cx + 6 * dir, cy, cx - 5 * dir, cy - 8, cx - 5 * dir, cy + 8)
end

local function drawChips(r, active, dim)
    local row = r.row
    local chips = row.chips
    local set = chips.set(save.custom)
    local font = chips.size >= 36 and assets.fonts.hud or assets.fonts.small
    love.graphics.setFont(font)
    for j, chip in ipairs(r.chips) do
        local on = set[chip.item]
        local c = chips.color(chip.item)
        local a = dim and 0.35 or 1
        if on then
            love.graphics.setColor(c[1], c[2], c[3], a)
        else
            love.graphics.setColor(0.25, 0.25, 0.3, a)
        end
        love.graphics.rectangle("fill", chip.x, chip.y, chip.w, chip.h, 6, 6)
        local cursor = active and j == row.cursor and not config.mobile
        love.graphics.setColor(1, 1, 1, (on and 1 or 0.4) * a)
        love.graphics.setLineWidth(cursor and 4 or 2)
        love.graphics.rectangle("line", chip.x, chip.y, chip.w, chip.h, 6, 6)
        love.graphics.printf(chips.text(chip.item), chip.x, chip.y + (chip.h - font:getHeight()) / 2 + 1, chip.w, "center")
    end
end

local function drawRow(i, r)
    local k = math.max(0, math.min(1, (t - i * 0.04) / 0.3))
    if k <= 0 then return end
    local active = i == selected
    local row = r.row
    local col = modes.DEFS.custom.color
    local y = r.y + (1 - ui.easeOutBack(k)) * 30

    love.graphics.push()
    love.graphics.translate(0, y - r.y)

    if row.id == "play" then
        local now = love.timer.getTime()
        local s = active and 1.04 + math.sin(now * 5) * 0.015 or 1
        love.graphics.push()
        love.graphics.translate(r.x + r.w / 2, r.y + r.h / 2)
        love.graphics.scale(s)
        love.graphics.setColor(0.1, 0.35, 0.15)
        love.graphics.rectangle("fill", -r.w / 2, -r.h / 2 + 5, r.w, r.h, 12, 12)
        love.graphics.setColor(0.3, 0.8, 0.4)
        love.graphics.rectangle("fill", -r.w / 2, -r.h / 2, r.w, r.h, 12, 12)
        love.graphics.setColor(1, 1, 1)
        love.graphics.setLineWidth(active and 4 or 2)
        love.graphics.rectangle("line", -r.w / 2, -r.h / 2, r.w, r.h, 12, 12)
        local font = assets.fonts.big
        love.graphics.setFont(font)
        love.graphics.printf("JOGAR", -r.w / 2, -font:getHeight() / 2, r.w, "center")
        love.graphics.pop()
        love.graphics.pop()
        return
    end

    love.graphics.setColor(0, 0, 0, active and 0.55 or 0.35)
    love.graphics.rectangle("fill", r.x, r.y, r.w, r.h, 10, 10)
    if active then
        love.graphics.setColor(col[1], col[2], col[3])
        love.graphics.setLineWidth(3)
        love.graphics.rectangle("line", r.x, r.y, r.w, r.h, 10, 10)
    end

    local dim = row.enabled and not row.enabled(save.custom)
    local font = assets.fonts.hud
    love.graphics.setFont(font)
    love.graphics.setColor(1, 1, 1, (active and 1 or 0.75) * (dim and 0.4 or 1))
    love.graphics.print(row.label, r.x + 16, r.y + (r.h - font:getHeight()) / 2)
    if dim then
        love.graphics.setFont(assets.fonts.small)
        love.graphics.setColor(1, 1, 1, 0.4)
        love.graphics.print("ligue x ou ÷", r.x + 16, r.y + r.h / 2 + 10)
    end

    if row.chips then
        drawChips(r, active, dim)
    else
        local alpha = active and 1 or 0.6
        drawArrow(r.left, -1, alpha)
        drawArrow(r.right, 1, alpha)
        love.graphics.setFont(font)
        love.graphics.setColor(1, 0.9, 0.4, alpha + 0.2)
        love.graphics.printf(row.value(save.custom), r.value.x, r.y + (r.h - font:getHeight()) / 2, r.value.w, "center")
    end
    love.graphics.pop()
end

function custom.draw()
    local W, H = layout.W, layout.H
    demo.draw()
    ui.overlay(0.7)

    local c = modes.DEFS.custom.color
    local k = math.min(1, t / 0.3)
    ui.printCentered("MODO CUSTOM", assets.fonts.big, H * 0.05 + (1 - ui.easeOutBack(k)) * -40, { c[1] * 0.5 + 0.5, c[2] * 0.5 + 0.5, c[3] * 0.5 + 0.5, k })

    for i, r in ipairs(rows()) do drawRow(i, r) end

    ui.drawFooterButton("VOLTAR", "ESC", 1)
    if not config.mobile then
        love.graphics.setFont(assets.fonts.small)
        love.graphics.setColor(1, 1, 1, 0.4)
        love.graphics.printf("setas mudam   ENTER liga/desliga", 0, H - 20, W, "center")
    end
end

return custom
