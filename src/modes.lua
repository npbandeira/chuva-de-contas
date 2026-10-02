-- Modos de jogo. Cada modo é uma tabela de regras lida pelo src/round.lua:
--   lives      vidas (nil = infinitas: conta no chão só quebra o combo)
--   startLevel nível inicial (tamanho dos números, operações e velocidade)
--   speed      multiplica a velocidade de queda
--   spawn      multiplica o intervalo entre contas (menor = mais contas)
--   speedCap   nível máximo usado para a velocidade (nil = sem limite)
--   score      multiplica os pontos
--   ops        operações permitidas (nil = liberadas pelo nível)
--   tables     tabuadas de x e ÷ (nil = todas, com o tamanho pelo nível)
--   specials   quais contas especiais aparecem: armored, power, boss
--   highlight  destaca as contas que batem com o que foi digitado
--   keepCombo  errar (resposta que não bate com nenhuma conta) mantém o combo;
--              só o CUSTOM pode ligar, em todos os outros modos o combo zera
--   gentle     erros com tremida mais suave (ZEN)
--   record     se o modo guarda recorde
local modes = {}

modes.ORDER = { "classic", "zen", "insane", "custom" }

modes.DEFS = {
    classic = {
        id = "classic", name = "CLASSICO",
        desc = { "3 vidas. A cada nível as", "contas caem mais rápido." },
        color = { 0.3, 0.75, 0.4 },
        lives = 3, startLevel = 1, speed = 1, spawn = 1, score = 1,
        specials = { armored = true, power = true, boss = true },
        record = true,
    },
    zen = {
        id = "zen", name = "ZEN",
        desc = { "Sem vidas e sem pressa:", "só pratique. Encerre na pausa." },
        color = { 0.25, 0.7, 0.8 },
        lives = nil, startLevel = 1, speed = 0.6, spawn = 1.4, speedCap = 3, score = 1,
        specials = { armored = true, power = true, boss = false },
        gentle = true,
        record = true,
    },
    insane = {
        id = "insane", name = "INSANE",
        desc = { "1 vida, contas difíceis e", "muito rápidas. Pontos x2." },
        color = { 0.9, 0.2, 0.3 },
        lives = 1, startLevel = 3, speed = 1.6, spawn = 0.6, score = 2,
        specials = { armored = true, power = true, boss = true },
        record = true,
    },
    custom = {
        id = "custom", name = "CUSTOM",
        desc = { "Monte o seu: operações,", "vidas, velocidade e mais." },
        color = { 0.6, 0.4, 0.9 },
    },
}

-- opções da tela do CUSTOM
modes.OPS = { "+", "-", "x", "/" }
modes.TABLES = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 }
modes.LIVES = { 1, 2, 3, 5, 0 } -- 0 = infinitas
modes.SPEEDS = {
    { label = "LENTA", speed = 0.6, spawn = 1.4 },
    { label = "NORMAL", speed = 1, spawn = 1 },
    { label = "RAPIDA", speed = 1.3, spawn = 0.8 },
    { label = "INSANA", speed = 1.6, spawn = 0.6 },
}
modes.MAX_START_LEVEL = 10

modes.CUSTOM_DEFAULTS = {
    ops = { ["+"] = true, ["-"] = true, ["x"] = true, ["/"] = true },
    tables = { true, true, true, true, true, true, true, true, true, true }, -- índice = tabuada
    lives = 3,       -- índice em modes.LIVES
    speed = 2,       -- índice em modes.SPEEDS
    startLevel = 1,
    specials = true,
    highlight = false,
    keepCombo = false,
}

-- regras do CUSTOM a partir das escolhas salvas
function modes.custom(settings)
    local ops = {}
    for _, op in ipairs(modes.OPS) do
        if settings.ops[op] then ops[#ops + 1] = op end
    end
    -- todas as tabuadas ligadas = sem filtro (o nível decide o tamanho, como nos outros modos)
    local tables = {}
    for _, n in ipairs(modes.TABLES) do
        if settings.tables[n] then tables[#tables + 1] = n end
    end
    if #tables == #modes.TABLES then tables = nil end
    local lives = modes.LIVES[settings.lives]
    local speed = modes.SPEEDS[settings.speed]
    local base = modes.DEFS.custom
    return {
        id = "custom", name = base.name, color = base.color,
        lives = lives > 0 and lives or nil,
        startLevel = settings.startLevel,
        speed = speed.speed, spawn = speed.spawn, score = 1,
        ops = ops,
        tables = tables,
        specials = { armored = settings.specials, power = settings.specials, boss = settings.specials },
        highlight = settings.highlight,
        keepCombo = settings.keepCombo,
        record = false,
    }
end

return modes
