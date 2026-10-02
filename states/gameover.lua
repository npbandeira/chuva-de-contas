-- Fim de jogo: pontuação, recorde, "jogar de novo" e volta ao menu, por cima
-- da partida congelada no momento em que a última vida caiu. Nos modos sem
-- vidas (ZEN) é o "FIM DO TREINO", aberto pelo ENCERRAR da pausa.
local assets = require("src.assets")
local config = require("src.config")
local layout = require("src.layout")
local save = require("src.save")
local statemanager = require("src.statemanager")
local transition = require("src.transition")
local ui = require("src.ui")

local gameover = {}

local RESTART_DELAY = 1 -- evita reiniciar sem querer logo após perder
local RESTART_HINT = config.mobile and "TOQUE para jogar de novo" or "ENTER para jogar de novo"

local round, newRecord
local delay = 0

function gameover.enter(_, finishedRound, isNewRecord)
    round, newRecord = finishedRound, isNewRecord
    delay = RESTART_DELAY
end

function gameover.update(dt)
    delay = delay - dt
end

local function restart()
    if delay > 0 then return end
    transition.to(function() statemanager.switch("play") end)
end

local function toMenu()
    if delay > 0 then return end
    transition.to(function() statemanager.switch("menu") end)
    assets.play("click")
end

function gameover.keypressed(key)
    if key == "return" or key == "kpenter" or key == "space" then
        restart()
    elseif key == "m" then
        toMenu()
    elseif key == "escape" and not config.web then
        love.event.quit()
    end
end

function gameover.pointerpressed(x, y)
    if ui.inside(layout.footerButton(), x, y) then
        toMenu()
    else
        restart()
    end
end

local MISSED_SHOWN = 5
local WHITE = { 1, 1, 1 }
local GOLD = { 1, 0.85, 0.2 }

-- plaquinha com as contas que caíram e a resposta certa de cada uma
local function drawMissed(top)
    local list, unique = round:missedSummary(MISSED_SHOWN)
    local small, font = assets.fonts.small, assets.fonts.hud
    local lineH = 22
    local w = math.min(layout.W - 40, 380)
    local x = (layout.W - w) / 2
    local h = 40 + math.max(1, #list) * lineH + (unique > #list and 18 or 0)

    love.graphics.setColor(0, 0, 0, 0.45)
    love.graphics.rectangle("fill", x, top, w, h, 12, 12)
    love.graphics.setFont(small)
    love.graphics.setColor(1, 1, 1, 0.6)
    love.graphics.printf("CONTAS QUE CAIRAM", x, top + 12, w, "center")

    love.graphics.setFont(font)
    if #list == 0 then
        love.graphics.setColor(0.45, 0.9, 0.5)
        love.graphics.printf("Nenhuma conta caiu!", x, top + 34, w, "center")
        return
    end
    for i, m in ipairs(list) do
        -- a resposta certa em destaque: é o que vale lembrar
        love.graphics.printf({ WHITE, m.text .. " = ", GOLD, tostring(m.answer) }, x, top + 34 + (i - 1) * lineH, w, "center")
    end
    if unique > #list then
        love.graphics.setFont(small)
        love.graphics.setColor(1, 1, 1, 0.5)
        love.graphics.printf("e mais " .. (unique - #list), x, top + 36 + #list * lineH, w, "center")
    end
end

function gameover.draw()
    round:draw({ hitCounter = true, pauseIcon = false, input = false })

    local H = layout.H
    ui.overlay(0.7)
    local mode = round.mode
    local c = mode.color
    if round.infinite then
        ui.printCentered("FIM DO TREINO", assets.fonts.title, H * 0.12, { 0.5, 0.9, 1 })
    else
        ui.printCentered("FIM DE JOGO", assets.fonts.title, H * 0.12, { 1, 0.35, 0.35 })
    end
    ui.printCentered("MODO " .. mode.name, assets.fonts.hud, H * 0.205, { c[1] * 0.5 + 0.5, c[2] * 0.5 + 0.5, c[3] * 0.5 + 0.5 })
    ui.printCentered("Pontos: " .. round.score, assets.fonts.big, H * 0.27)
    ui.printCentered("Acertos: " .. round.hits, assets.fonts.hud, H * 0.335)
    local record = save.record(mode.id)
    if newRecord then
        ui.printCentered("NOVO RECORDE!", assets.fonts.big, H * 0.38, { 1, 0.85, 0.2 })
    elseif record then
        ui.printCentered("Recorde: " .. record, assets.fonts.hud, H * 0.385)
    else
        ui.printCentered("O modo custom não guarda recorde", assets.fonts.small, H * 0.39, { 1, 1, 1, 0.7 })
    end
    drawMissed(H * 0.46)
    if delay <= 0 and love.timer.getTime() % 1 < 0.7 then
        ui.printCentered(RESTART_HINT, assets.fonts.hud, layout.footerButton().y - 44)
    end
    ui.drawFooterButton("MENU", "M", delay <= 0 and 1 or 0)
    if not config.mobile and not config.web then
        love.graphics.setFont(assets.fonts.small)
        love.graphics.setColor(1, 1, 1, 0.5)
        love.graphics.printf("ESC para sair", 12, H - 20, layout.W, "left")
    end
end

return gameover
