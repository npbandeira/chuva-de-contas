-- Gerador de contas das 4 operações básicas.
-- Separado do main.lua para poder ser testado com Lua puro.
local problems = {}

local function rand(a, b)
    return math.random(a, b)
end

-- Retorna { text = "7 + 5", answer = 12 }. `allowed` (opcional) é a lista
-- de operações que podem sair ("+", "-", "x", "/"); sem ela o nível decide.
-- `tables` (opcional) são as tabuadas treinadas (ex.: { 6, 7, 8 }): x e ÷
-- saem sempre de uma delas, com o outro número de 1 a 10.
function problems.new(level, allowed, tables)
    local max = 10 + (level - 1) * 5 -- limite para + e -
    local maxMul = math.min(10, 5 + level) -- limite para x e ÷

    -- Nível 1: só + e -; nível 2 libera x; nível 3+ libera ÷
    local ops = allowed
    if not ops then
        ops = { "+", "-" }
        if level >= 2 then ops[#ops + 1] = "x" end
        if level >= 3 then ops[#ops + 1] = "/" end
    end
    local op = ops[rand(1, #ops)]

    local a, b, answer
    if op == "+" then
        a, b = rand(1, max), rand(1, max)
        answer = a + b
    elseif op == "-" then
        a, b = rand(1, max), rand(1, max)
        if b > a then a, b = b, a end -- nunca negativo
        answer = a - b
    elseif op == "x" then
        if tables then
            a, b = tables[rand(1, #tables)], rand(1, 10)
            if rand(0, 1) == 1 then a, b = b, a end -- 7 x 3 ou 3 x 7
        else
            a, b = rand(1, maxMul), rand(1, maxMul)
        end
        answer = a * b
    else
        if tables then
            b, answer = tables[rand(1, #tables)], rand(1, 10)
        else
            b, answer = rand(1, maxMul), rand(1, maxMul)
        end
        a = b * answer -- divisão sempre exata
    end

    local symbol = ({ ["+"] = "+", ["-"] = "-", ["x"] = "x", ["/"] = "÷" })[op]
    return { text = a .. " " .. symbol .. " " .. b, answer = answer, op = op, a = a, b = b }
end

return problems
