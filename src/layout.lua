-- Resolução virtual e escala para a tela real, além do layout do teclado
-- numérico. PC: 800x600 fixo. Celular: largura 540 e altura segue a
-- proporção da tela.
local config = require("src.config")

local layout = {}

layout.HUD_H = 44
layout.W, layout.H = 800, 600
layout.GROUND_Y = 520 -- onde as contas "batem no chão"
layout.view = { scale = 1, ox = 0, oy = 0 }
layout.box = {}  -- caixa de resposta
layout.keys = {} -- teclado numérico na tela (só no celular)
layout.pauseIcon = { x = 12, y = 6, w = 32, h = 32 } -- botão de pausa no HUD
layout.soundButton = { x = 12, y = 6, w = 32, h = 32 } -- botão de som no menu e na pausa

function layout.update()
    local view, box, keys = layout.view, layout.box, layout.keys

    local sx, sy = 0, 0
    local sw, sh = love.graphics.getDimensions()
    if love.window.getSafeArea then
        sx, sy, sw, sh = love.window.getSafeArea() -- evita notch e barra do sistema
    end

    local W, H
    if config.mobile then
        W = 540
        H = math.max(860, math.floor(W * sh / sw))
    else
        W, H = 800, 600
    end

    view.scale = math.min(sw / W, sh / H)
    view.ox = sx + (sw - W * view.scale) / 2
    view.oy = sy + (sh - H * view.scale) / 2

    for i = #keys, 1, -1 do keys[i] = nil end

    local GROUND_Y
    if config.mobile then
        -- teclado de celular: 1-9 em 3 colunas e o 0 no meio da última fileira.
        -- A resposta vai sozinha, então não há OK nem apagar.
        local margin, gap, keyH, cols = 16, 10, 70, 3
        local keyW = (W - margin * 2 - gap * (cols - 1)) / cols
        local top = H - margin - (keyH * 4 + gap * 3)
        local labels = { "1", "2", "3", "4", "5", "6", "7", "8", "9", false, "0", false }
        for i, label in ipairs(labels) do
            local col, row = (i - 1) % cols, math.floor((i - 1) / cols)
            if label then -- false = espaço vazio ao lado do 0
                keys[#keys + 1] = {
                    label = label,
                    x = margin + col * (keyW + gap),
                    y = top + row * (keyH + gap),
                    w = keyW,
                    h = keyH,
                    pressed = 0,
                }
            end
        end
        box.w, box.h = 320, 56
        box.x, box.y = (W - box.w) / 2, top - 12 - box.h
        GROUND_Y = box.y - 14
    else
        GROUND_Y = 520
        box.w, box.h = 240, 50
        box.x, box.y = (W - box.w) / 2, GROUND_Y + (H - GROUND_Y - box.h) / 2
    end

    layout.W, layout.H, layout.GROUND_Y = W, H, GROUND_Y
end

-- botão secundário no rodapé: "CREDITOS" na home e "VOLTAR" nos créditos
function layout.footerButton()
    local w, h = 190, 36
    return { x = (layout.W - w) / 2, y = layout.H - 62, w = w, h = h }
end

-- botões da tela de pausa, de cima para baixo. Sem vidas (ZEN) a partida
-- só acaba por aqui, então o MENU vira ENCERRAR, que mostra o resultado
function layout.pauseButtons(infinite)
    local W, H = layout.W, layout.H
    local w, h, gap = 260, 56, 16
    local top = H * 0.44
    local labels = {
        { id = "resume", label = "CONTINUAR", key = "ENTER" },
        { id = "restart", label = "REINICIAR", key = "R" },
        infinite and { id = "finish", label = "ENCERRAR", key = "E" } or { id = "menu", label = "MENU", key = "M" },
    }
    for i, b in ipairs(labels) do
        b.x, b.y, b.w, b.h = (W - w) / 2, top + (i - 1) * (h + gap), w, h
    end
    return labels
end

-- canto superior esquerdo do i-ésimo coração de vida no HUD (32x32)
function layout.heartPos(i, maxLives)
    return layout.W - 16 - (maxLives - i + 1) * 36, 3
end

function layout.toVirtual(x, y)
    local view = layout.view
    return (x - view.ox) / view.scale, (y - view.oy) / view.scale
end

-- pé do mago: um pouco à esquerda da caixa de resposta, na mesma "linha do chão"
function layout.wizardFeet()
    local box = layout.box
    return box.x - 50, box.y + box.h
end

return layout
