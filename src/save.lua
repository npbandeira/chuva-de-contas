-- O que fica salvo na pasta do jogo (t.identity no conf.lua): o recorde de
-- cada modo e as escolhas da tela do CUSTOM.
local modes = require("src.modes")

local save = {}

local CUSTOM_FILE = "custom.txt"
local SOUND_FILE = "som.txt"

save.records = {}
save.custom = nil
save.sound = 1 -- 1 = música e efeitos, 2 = só efeitos, 3 = sem som

-- o clássico mantém o arquivo antigo, para não perder recordes já feitos
local function recordFile(id)
    return id == "classic" and "highscore.txt" or ("highscore_" .. id .. ".txt")
end

-- confere antes de ler: na versão web (love.js) ler um arquivo que ainda
-- não existe trava o jogo, e na 1ª vez que alguém joga ele nunca existe
local function read(file)
    if not love.filesystem.getInfo(file) then return nil end
    return love.filesystem.read(file)
end

local function copyDefaults()
    local d = modes.CUSTOM_DEFAULTS
    local ops = {}
    for k, v in pairs(d.ops) do ops[k] = v end
    local tables = {}
    for i, v in ipairs(d.tables) do tables[i] = v end
    return {
        ops = ops, tables = tables, lives = d.lives, speed = d.speed, startLevel = d.startLevel,
        specials = d.specials, highlight = d.highlight, keepCombo = d.keepCombo,
    }
end

-- formato "chave=valor" por linha; valores fora do esperado voltam ao padrão
local function loadCustom()
    local s = copyDefaults()
    local content = read(CUSTOM_FILE)
    if not content then return s end
    local values = {}
    for key, value in content:gmatch("(%w+)=([^\n]*)") do values[key] = value end

    if values.ops and values.ops ~= "" then
        for _, op in ipairs(modes.OPS) do
            s.ops[op] = values.ops:find(op, 1, true) ~= nil
        end
    end
    if values.tables and values.tables:find("%d") then
        for _, n in ipairs(modes.TABLES) do s.tables[n] = false end
        for n in values.tables:gmatch("%d+") do
            n = tonumber(n)
            if s.tables[n] ~= nil then s.tables[n] = true end
        end
    end
    local function index(value, max, default)
        local n = tonumber(value)
        return (n and n >= 1 and n <= max) and math.floor(n) or default
    end
    s.lives = index(values.lives, #modes.LIVES, s.lives)
    s.speed = index(values.speed, #modes.SPEEDS, s.speed)
    s.startLevel = index(values.startLevel, modes.MAX_START_LEVEL, s.startLevel)
    if values.specials then s.specials = values.specials == "1" end
    if values.highlight then s.highlight = values.highlight == "1" end
    if values.keepCombo then s.keepCombo = values.keepCombo == "1" end
    return s
end

function save.load()
    for _, id in ipairs(modes.ORDER) do
        if modes.DEFS[id].record then
            save.records[id] = tonumber(read(recordFile(id))) or 0
        end
    end
    save.custom = loadCustom()
    local sound = tonumber(read(SOUND_FILE))
    save.sound = (sound == 1 or sound == 2 or sound == 3) and sound or 1
end

function save.saveSound()
    love.filesystem.write(SOUND_FILE, tostring(save.sound))
end

-- recorde do modo; nil para modos que não guardam recorde
function save.record(id)
    return save.records[id]
end

-- grava a pontuação se ela bateu o recorde do modo; devolve true quando é recorde novo
function save.submitScore(id, score)
    local best = save.records[id]
    if not best or score <= best then return false end
    save.records[id] = score
    love.filesystem.write(recordFile(id), tostring(score))
    return true
end

function save.saveCustom()
    local s = save.custom
    local ops = ""
    for _, op in ipairs(modes.OPS) do
        if s.ops[op] then ops = ops .. op end
    end
    local tables = {}
    for _, n in ipairs(modes.TABLES) do
        if s.tables[n] then tables[#tables + 1] = n end
    end
    local lines = {
        "ops=" .. ops,
        "tables=" .. table.concat(tables, ","),
        "lives=" .. s.lives,
        "speed=" .. s.speed,
        "startLevel=" .. s.startLevel,
        "specials=" .. (s.specials and "1" or "0"),
        "highlight=" .. (s.highlight and "1" or "0"),
        "keepCombo=" .. (s.keepCombo and "1" or "0"),
    }
    love.filesystem.write(CUSTOM_FILE, table.concat(lines, "\n") .. "\n")
end

return save
