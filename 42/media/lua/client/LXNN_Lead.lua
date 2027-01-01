--[[
    LX_NextGenNPCSplit - Amy va adelante.

    "Llevanos a la comisaria": busca la mas cercana en los planos del mapa (jar, LXGuide), calcula por donde se llega y
    camina de a tramos, esperando a los que se quedan atras. Si viaja en un vehiculo con ustedes, guia con una flecha. El
    pedido pasa por su cerebro como cualquier otro (paso "lead"); si el modelo no contesta, arranca igual.
]]
require "LXNN_Core"
require "LXNN_Screen"
require "LLMNPC_Packs"

LXNN.Lead = {}
local Lead = LXNN.Lead

Lead.PLACES = { "guns", "police", "gas", "pharmacy", "medical", "food", "tools", "mechanic", "clothes", "books", "fire", "home" }
local ALSO = { gun = "guns", armory = "guns", gunstore = "guns", gun_store = "guns", weapons = "guns", police_station = "police", station = "police", cops = "police",
    gas_station = "gas", fuel = "gas", petrol = "gas", drugstore = "pharmacy", hospital = "medical", clinic = "medical", doctor = "medical", grocery = "food",
    groceries = "food", supermarket = "food", store = "food", market = "food", hardware = "tools", hardware_store = "tools", garage = "mechanic", library = "books",
    bookstore = "books", fire_station = "fire", firehouse = "fire", base = "home", house = "home" }

local LOST, BACK, PARTY = 13, 7, 90          -- casillas: los espera, sigue, y quien cuenta como que la sigue
local LEG, CLOSE, ARRIVED = 16, 2.5, 4
local CALL_MS, STUCK_MS, GIVE_UP_MS, BRAIN_MS = 15000, 7000, 300000, 12000
local TRIES = 5
local job, asked = nil, nil

local function her()
    local npc = LLMNPC_Link and LLMNPC_Link.npc and LLMNPC_Link.npc() or nil
    return npc and not npc:isDead() and npc or nil
end

local function gapTo(box, x, y)
    local dx, dy = math.max(0, box[1] - x, x - box[3]), math.max(0, box[2] - y, y - box[4])
    return math.sqrt(dx * dx + dy * dy)
end

local function flat(a, x, y) return math.sqrt((a:getX() - x) ^ 2 + (a:getY() - y) ^ 2) end

function Lead.active() return job ~= nil end
function Lead.place() return job and getText("UI_LXNN_p_" .. job.kind) or nil end

local function tell(text, answer) if LLMNPC_Packs and LLMNPC_Packs.tell then LLMNPC_Packs.tell(text, answer) end end

function Lead.cancel()
    asked = nil
    if not job then return end
    for num = 0, 3 do if job.arrows then LXNN.arrowOff(num) end end
    job = nil
end

-- El lugar mas cercano de ese tipo en el que ella no este ya.
local function find(kind, x, y)
    if kind == "home" then
        local hx, hy = string.match(BrainLink.homeSpot() or "", "^([%-%d%.]+),([%-%d%.]+)")
        hx, hy = tonumber(hx), tonumber(hy)
        return hx and { math.floor(hx), math.floor(hy), math.floor(hx) + 1, math.floor(hy) + 1 } or nil
    end
    for x1, y1, x2, y2, gap in string.gmatch(LXGuide.near(kind, x, y, 3), "(%-?%d+),(%-?%d+),(%-?%d+),(%-?%d+),(%d+);") do
        if tonumber(gap) > ARRIVED then return { tonumber(x1), tonumber(y1), tonumber(x2), tonumber(y2) } end
    end
    return nil
end

local function route(npc)
    job.path, job.goal, job.at = nil, nil, 1
    LXGuide.route(npc:getX(), npc:getY(), job.box[1], job.box[2], job.box[3], job.box[4])
end

-- kind: uno de PLACES. false: no conoce ninguno.
function Lead.start(num, kind)
    Lead.cancel()
    local npc = her()
    if not npc or not LXGuide then return false end
    local box = find(kind, npc:getX(), npc:getY())
    local place = getText("UI_LXNN_p_" .. kind)
    if not box then
        tell("you know of no such place round here (" .. kind .. "). Say so", true)
        return false
    end
    LXGuide.forget()
    job = { num = num, kind = kind, box = box, tries = 0, since = getTimestampMs(), called = 0, seen = getTimestampMs() }
    npc:halt()
    route(npc)
    local tiles = math.floor(gapTo(box, npc:getX(), npc:getY()))
    LXNN.log("guia a " .. kind .. " en " .. box[1] .. "," .. box[2] .. ", a " .. tiles .. " casillas")
    local player = getSpecificPlayer(num)
    if player then
        player:setHaloNote(getText("UI_LXNN_lead_go", LLMNPC_Link.name(), place, tostring(tiles), getText("UI_LXNN_wind_"
            .. LXNN.windOf((box[1] + box[3]) / 2 - npc:getX(), (box[2] + box[4]) / 2 - npc:getY()))), 240, 200, 140, 600)
    end
    return true
end

-- La orden que manda su cerebro: "lead police".
function Lead.order(words)
    local word = string.lower(words[1] or "")
    local kind = ALSO[word] or word
    for _, place in ipairs(Lead.PLACES) do
        if place == kind then
            local num = asked and asked.num or LXNN.lastAsker or 0
            return Lead.start(num, kind)
        end
    end
    tell("you do not know the way to such a place. Say so, and name one you do know: guns, police, gas, pharmacy, medical, food, tools", true)
end

-- Desde la rueda: se lo piden con palabras, para que conteste y su cerebro sepa que esta guiando.
function Lead.ask(num, kind)
    local hears = LXNN.as(num, LLMNPC_Link.howHeard) ~= nil
    LXNN.say(num, getText("UI_LXNN_lead_say_" .. kind))
    if not hears then return end -- esta lejos: el original ya lo avisa
    asked = { num = num, kind = kind, at = getTimestampMs() }
end

local function finish(text)
    local num = job.num
    Lead.cancel()
    local npc = her()
    if not npc then return end
    npc:halt()
    tell(text, true)
    local p = getSpecificPlayer(num)
    if p and not p:isDead() then LXNN.follow(npc, { num == 0 and "player" or "pl" .. num }) end
end

local function parse(text)
    local out = {}
    for x, y in string.gmatch(text, "(%-?%d+),(%-?%d+)") do out[#out + 1] = { tonumber(x), tonumber(y) } end
    return out
end

-- Por donde va: el ultimo punto del camino que ya paso.
local function advance(npc)
    for i = job.at, math.min(#job.path, job.at + 12) do
        if flat(npc, job.path[i][1], job.path[i][2]) <= 6 then job.at = i end
    end
end

local function standable(square) return square ~= nil and square:TreatAsSolidFloor() and square:isFree(false) end

-- El punto del camino mas lejano al que se le puede pedir que vaya ahora, o una casilla libre al lado.
local function nextLeg(npc)
    local best = nil
    for i = job.at, #job.path do
        local p = job.path[i]
        if flat(npc, p[1], p[2]) > LEG then break end
        for r = 0, 2 do
            local found = nil
            for dx = -r, r do for dy = -r, r do
                if not found and (math.abs(dx) == r or math.abs(dy) == r) then
                    local square = getCell():getGridSquare(p[1] + dx, p[2] + dy, 0)
                    if standable(square) then found = { p[1] + dx + 0.5, p[2] + dy + 0.5 } end
                end
            end end
            if found then best = found break end
        end
    end
    return best
end

local function party(npc)
    local far, running, riding, any = 0, false, nil, false
    for _, p in ipairs(LXNN.people()) do
        local d = flat(npc, p:getX(), p:getY())
        if d <= PARTY then
            any, far = true, math.max(far, d)
            running = running or p:isRunning() or p:isSprinting()
            if p:getVehicle() and p:getVehicle() == npc:getVehicle() then riding = p end
        end
    end
    return far, running, any
end

-- En el vehiculo no maneja ella: una flecha al punto del camino que sigue.
local function navigate(npc)
    advance(npc)
    if job.arrows and getTimestampMs() < job.arrows then return end
    job.arrows = getTimestampMs() + 20000
    for _, p in ipairs(LXNN.people()) do
        if p:getVehicle() and p:getVehicle() == npc:getVehicle() then
            LXNN.arrowTo(p:getPlayerNum(), function()
                if not job or not job.path then return nil end
                local ahead = job.path[math.min(#job.path, job.at + 9)]
                return ahead[1], ahead[2], 0
            end, 25000, { 0.6, 0.85, 1 })
        end
    end
end

local function stuck(npc, now)
    job.tries = job.tries + 1
    if job.tries > TRIES then
        return finish("you could not find a way through to the " .. job.kind .. " place on foot: you lost the way. Say so, and that you are with them")
    end
    local ahead = job.path[math.min(#job.path, job.at + 1)]
    LXGuide.shut(ahead[1], ahead[2])
    route(npc)
end

function Lead.tick()
    local now = getTimestampMs()
    if asked and not job and now - asked.at > BRAIN_MS then
        local was = asked
        asked = nil
        Lead.start(was.num, was.kind)
    end
    if not job then return end
    local npc = her()
    if not npc or npc:downPhase() ~= "up" then return Lead.cancel() end
    if not job.path then
        local text = LXGuide.path()
        if text == "" then return end
        if text == "none" or text == "far" then
            return finish(text == "far" and "the nearest " .. job.kind .. " place is much too far to walk: you would need a car. Say so"
                or "there is no way on foot to the nearest " .. job.kind .. " place. Say so")
        end
        job.path, job.moved, job.x, job.y = parse(text), now, npc:getX(), npc:getY()
    end
    if gapTo(job.box, npc:getX(), npc:getY()) <= (npc:getVehicle() and 12 or ARRIVED) then
        return finish("you led them all the way: the " .. job.kind .. " place is right here. Say you have arrived, and what to watch out for before going in")
    end
    if npc:getVehicle() then return navigate(npc) end
    if npc:inFight() or npc:fleeingNow() then job.goal, job.moved = nil, now return end
    local far, running, any = party(npc)
    if any then job.seen = now elseif now - job.seen > GIVE_UP_MS then return finish("you waited a long time for them on the way and nobody came") end
    if job.waiting and any and far <= BACK then job.waiting, job.goal = false, nil end
    if not job.waiting and (far > LOST or not any) then
        job.waiting, job.goal = true, nil
        npc:halt()
    end
    if job.waiting then
        job.moved = now
        if now - job.called > CALL_MS and any then
            job.called = now
            npc:addLineChatElement(getText("UI_LXNN_lead_wait_" .. (ZombRand(3) + 1)))
        end
        return
    end
    advance(npc)
    if flat(npc, job.x, job.y) > 1 then job.x, job.y, job.moved = npc:getX(), npc:getY(), now end
    if now - job.moved > STUCK_MS then job.moved = now return stuck(npc, now) end
    npc:setWantRun(running)
    local result = npc:result()
    if job.goal and flat(npc, job.goal[1], job.goal[2]) > CLOSE and result ~= "blocked" and result ~= "arrived" and result ~= "halted" then return end
    if result == "blocked" and job.goal then return stuck(npc, now) end
    job.goal = nextLeg(npc)
    if job.goal then npc:walkTo(job.goal[1], job.goal[2], 0) end
end

LXNN.task("guia", 300, Lead.tick, function() return job ~= nil or asked ~= nil end)

-- Otra orden la saca de guiar, salvo lo que hace al pasar.
local KEEPS = { lead = true, fight = true, heal = true, give = true, take = true, equip = true, eat = true, drink = true, flee = true }
function Lead.ordered(name)
    if not KEEPS[name] then return Lead.cancel() end
    if asked and name ~= "lead" then asked.at = getTimestampMs() + BRAIN_MS end -- "primero me vendo, y vamos"
end

-- =====================================================================
-- Lo que sabe del lugar
-- =====================================================================

local WINDS = { n = "north", ne = "northeast", e = "east", se = "southeast", s = "south", sw = "southwest", w = "west", nw = "northwest" }

-- { kind, casillas, rumbo } del mas cercano de cada tipo, hasta donde llega caminando.
function Lead.near(x, y)
    local out = {}
    for _, kind in ipairs(Lead.PLACES) do
        local x1, y1, x2, y2, gap = string.match(kind ~= "home" and LXGuide.near(kind, x, y, 1) or "", "(%-?%d+),(%-?%d+),(%-?%d+),(%-?%d+),(%d+);")
        if gap and tonumber(gap) <= 1600 then
            out[#out + 1] = { kind, tonumber(gap), WINDS[LXNN.windOf((x1 + x2) / 2 - x, (y1 + y2) / 2 - y)] }
        end
    end
    return out
end

local NAMES = { guns = "gun store or armory", police = "police", gas = "gas station", pharmacy = "pharmacy", medical = "clinic", food = "grocery store", tools = "hardware store",
    mechanic = "garage", clothes = "clothes store", books = "library or bookstore", fire = "fire station" }

local function fact()
    local npc = her()
    if not npc or not LXGuide then return "" end
    local out = {}
    for i, one in ipairs(Lead.near(npc:getX(), npc:getY())) do out[i] = NAMES[one[1]] .. " " .. one[2] .. " steps " .. one[3] end
    return #out > 0 and "You know your way around here. Nearest of each, from where you are: " .. table.concat(out, ", ") .. ". Asked where one is, tell them; asked to take them, lead" or ""
end

-- Un renglon mas entre lo que su cerebro sabe siempre. Cambia cada minuto, no en cada paso: asi el modelo no lo relee.
local factsHex = LLMNPC_Packs.factsHex
function LLMNPC_Packs.factsHex()
    local hex, line = factsHex(), LXNN.steady(60000, "lugares", fact)
    if line == "" or not LLMNPC_Story.recruited() then return hex end
    return hex .. BrainLink.toHex((hex ~= "" and "\n- " or "- ") .. line)
end
