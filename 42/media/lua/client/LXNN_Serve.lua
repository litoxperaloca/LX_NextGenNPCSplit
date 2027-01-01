--[[
    LX_NextGenNPCSplit - repartir entre todos.

    Cuando Amy termina de cocinar sirve una porcion a cada jugador del edificio o cerca, empezando por el que
    tiene mas hambre. Si cocino una olla, antes la reparte en bowls con la receta del juego. Para su cerebro sigue
    cocinando hasta que termina la ronda (los parches de "result" y "job" del estado preguntan aca).
    La misma ronda sirve para "dale una venda a cada uno".
]]
require "LXNN_Core"
require "LLMNPC_Bridge"

LXNN.Serve = {}
local Serve = LXNN.Serve

local TABLE_TILES, FLOORS = 15, 1
local NEAR_TILES = 25
local BOWLS_MS, HAND_MS = 120000, 60000

local round, last = nil, nil

local function her() return LLMNPC_Link.npc() end

local function building(who)
    local square = who:getCurrentSquare()
    return square and square:getBuilding() or nil
end

local function hunger(p)
    local ok, value = pcall(function() return p:getStats():get(CharacterStat.HUNGER) end)
    return ok and value or 0
end

-- Los que comen: en su mismo edificio, o a pocos pasos. Primero el mas hambriento.
function Serve.diners(npc, tiles)
    local list, home = {}, building(npc)
    for _, p in ipairs(LXNN.people()) do
        local gap = math.sqrt((p:getX() - npc:getX()) ^ 2 + (p:getY() - npc:getY()) ^ 2)
        local close = gap <= (tiles or TABLE_TILES) and math.abs(p:getZ() - npc:getZ()) <= FLOORS
        if not p:getVehicle() and (close or (home ~= nil and building(p) == home)) then list[#list + 1] = p end
    end
    table.sort(list, function(a, b)
        local x, y = hunger(a), hunger(b)
        if x == y then return a:getPlayerNum() < b:getPlayerNum() end
        return x > y
    end)
    return list
end

-- Lo servible que lleva: cocido, ni quemado ni podrido, y que no sea la olla entera.
local function portions(npc)
    local out, items = {}, npc:getInventory():getItems()
    for i = 0, items:size() - 1 do
        local item = items:get(i)
        if instanceof(item, "Food") and item:isCooked() and not item:isBurnt() and not item:isRotten()
                and not item:hasTag(ItemTag.CAN_BE_DIVIDED_IN_BOWLS) then
            out[#out + 1] = item
        end
    end
    return out
end

local function ids(list)
    local out = {}
    for _, item in ipairs(list) do out[item:getID()] = true end
    return out
end

local function finish()
    local told = {}
    if #round.done > 0 then told[1] = (round.meal and "you served what you cooked: " or "you handed out: ") .. table.concat(round.done, ", ") end
    if round.missing then told[#told + 1] = "there was no portion left for " .. round.missing end
    if #told > 0 then LLMNPC_Link.noteExchange(table.concat(told, "; ")) end
    if round.meal and #round.done > 0 and LXNN.wishHappened then LXNN.wishHappened("meal") end
    round.phase, round.after = "done", her():result()
end

-- Le toca al siguiente de la lista.
local function nextOne(npc)
    round.turn = table.remove(round.queue, 1)
    if not round.turn then return finish() end
    local p = getSpecificPlayer(round.turn.num)
    if not p or p:isDead() then return nextOne(npc) end
    round.phase, round.since = "hand", getTimestampMs()
    if LXAmy then LXAmy.handTo(round.turn.num) end
    if round.turn.item and LXAmy then
        LXAmy.give(npc, round.turn.item)
    else
        npc:give(round.turn.what, round.love, true, false, round.turn.count)
    end
end

local function plate(npc)
    local food = {}
    for _, item in ipairs(portions(npc)) do
        -- Lo que acaba de hacer: o salio del fuego, o son los bowls que lleno recien.
        if round.names[item:getDisplayName()] or not round.before[item:getID()] then food[#food + 1] = item end
    end
    round.queue = {}
    for i, p in ipairs(round.people) do
        if food[i] then
            round.queue[#round.queue + 1] = { num = p:getPlayerNum(), item = food[i], what = food[i]:getType(), count = 1, name = food[i]:getDisplayName() }
        else
            round.missing = LXNN.nameOf(p)
        end
    end
    nextOne(npc)
end

-- "cooked=Steak/Soup,at=stove" -> { Steak = true, Soup = true }
local function cookedNames(report)
    local out = {}
    for name in string.gmatch(string.match(report or "", "cooked=([^,]*)") or "", "[^/]+") do out[name] = true end
    return out
end

local function startMeal(npc)
    local people = Serve.diners(npc)
    if #people == 0 then return end
    local report = npc:jobReport()
    round = { meal = true, people = people, done = {}, report = report, names = cookedNames(report), before = ids(portions(npc)),
        busy = "cooking", ends = "cooked", love = false }
    if LXAmy and LXAmy.divide(npc, #people) then
        round.phase, round.since = "bowls", getTimestampMs()
    else
        plate(npc)
    end
end

-- Mira si acaba de terminar de cocinar.
local function look(npc)
    local now = npc:result()
    if now == "cooked" and last ~= "cooked" and not round then
        last = now
        local ok, err = pcall(startMeal, npc)
        if not ok then round = nil; LXNN.log("no pudo servir: " .. tostring(err)) end
        return
    end
    last = now
end

-- "give <hex> [n] @all"
function Serve.each(npc, words)
    local A = LLMNPC_Affinity
    round = { people = Serve.diners(npc, NEAR_TILES), done = {}, queue = {}, busy = "giving", ends = "given",
        love = A and A.bond and A.bond() == "love" or false }
    local what = BrainLink.fromHex(words[1] or "")
    for _, p in ipairs(round.people) do
        round.queue[#round.queue + 1] = { num = p:getPlayerNum(), what = what, count = tonumber(words[2] or "1") or 1, name = what }
    end
    nextOne(npc)
end

function Serve.cancel() round = nil end

function Serve.active() return round ~= nil and round.phase ~= "done" end

-- Lo que va en el estado para su cerebro.
function Serve.result()
    local npc = her()
    look(npc)
    if not round then return npc:result() end
    if round.phase ~= "done" then return round.busy end
    if npc:result() == round.after then return round.ends end
    round = nil
    return npc:result()
end

function Serve.report()
    return round and round.report or her():jobReport()
end

function Serve.tick()
    local npc = her()
    if not npc or npc:isDead() then round = nil return end
    look(npc)
    if not round or round.phase == "done" then return end
    if npc:inFight() or npc:fleeingNow() or npc:downPhase() ~= "up" then round = nil return end
    local now, waited = npc:result(), getTimestampMs() - round.since
    if round.phase == "bowls" then
        if now == "crafting" and waited < BOWLS_MS then return end
        plate(npc)
    elseif round.phase == "hand" then
        if now == "giving" and waited < HAND_MS then return end
        if now == "given" then
            local p = getSpecificPlayer(round.turn.num)
            round.done[#round.done + 1] = round.turn.name .. " to " .. (p and LXNN.nameOf(p) or "?")
        end
        nextOne(npc)
    end
end

local ticks = 0
Events.OnTick.Add(function()
    ticks = ticks + 1
    if ticks % 10 ~= 0 then return end
    local ok, err = pcall(Serve.tick)
    if not ok then round = nil; LXNN.log("la ronda de platos se corto: " .. tostring(err)) end
end)
