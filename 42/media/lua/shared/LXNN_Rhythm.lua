--[[
    LX_NextGenNPCSplit - a que ritmo corre cada cosa.

    El original engancha una docena de funciones a OnTick y varias arman todo de nuevo aunque nada haya cambiado. Aca
    hay un solo reloj: cada tarea dice cada cuanto y bajo que condicion corre, y lo caro se recuerda un rato.
]]

-- =====================================================================
-- Tareas
-- =====================================================================

local tasks, count = {}, 0
local MOST = 3 -- por cuadro, para que no caigan todas juntas

-- every: ms entre corridas; 0, en cada cuadro. when: condicion barata, opcional. fn puede devolver cuantos ms esperar.
function LXNN.task(name, every, fn, when)
    if not tasks[name] then count = count + 1 end
    tasks[name] = { name = name, every = every, fn = fn, when = when, late = count * 37 }
end

local function run(task, now)
    local since = LXNN.measuring and LXAmy.nanos()
    local ok, wait = pcall(task.fn)
    if since then LXAmy.took(task.name, since) end
    if not ok and not task.failed then
        task.failed = true
        LXNN.log("tarea " .. task.name .. ": " .. tostring(wait))
    end
    -- En modo liviano lo que corre cada tanto corre la mitad de seguido.
    task.at = now + (ok and type(wait) == "number" and wait or task.every) * (LXNN.light and 2 or 1)
end

local function onTick()
    if LXNN.measuring then LXAmy.frame() end
    local now, done = getTimestampMs(), 0
    for _, task in pairs(tasks) do
        if not task.at then task.at = now + task.late end
        if now >= task.at and (task.every == 0 or done < MOST) and (not task.when or task.when(now)) then
            if task.every > 0 then done = done + 1 end
            run(task, now)
        end
    end
end
Events.OnTick.Add(onTick)

-- Condicion para lo que mira botones: corre cuando alguno cambia, y si no, cada idle ms.
-- buttons: funcion que devuelve algo distinto segun lo que este apretado.
function LXNN.onChange(buttons, idle, busy)
    local last, at = nil, 0
    return function(now)
        local held = buttons()
        if held == last and now - at < idle and not (busy and busy()) then return false end
        last, at = held, now
        return true
    end
end

-- =====================================================================
-- Recordar
-- =====================================================================

local kept, epoch = {}, 0

-- Paso algo que puede cambiar cualquiera de los valores recordados: una orden, una charla, un resultado.
function LXNN.fresh() epoch = epoch + 1 end

-- fn(...) recordado ms milisegundos, o hasta LXNN.fresh(). steady: ni siquiera eso lo renueva.
function LXNN.slow(ms, name, fn, ...)
    local k, now = kept[name], getTimestampMs()
    if k and now - k.at < ms and k.epoch == epoch then return k.value end
    local value = fn(...)
    kept[name] = { at = now, epoch = epoch, value = value }
    return value
end

function LXNN.steady(ms, name, fn, ...)
    local k, now = kept[name], getTimestampMs()
    if k and now - k.at < ms then return k.value end
    local value = fn(...)
    kept[name] = { at = now, value = value }
    return value
end

-- fn(...) recordado mientras mark no cambie.
function LXNN.memo(name, mark, fn, ...)
    local k = kept[name]
    if k and k.mark == mark then return k.value end
    local value = fn(...)
    kept[name] = { mark = mark, value = value }
    return value
end

function LXNN.changed(name, value)
    if kept[name] == value then return false end
    kept[name] = value
    return true
end

-- =====================================================================
-- El estado que lee su cerebro
-- =====================================================================

-- El cerebro da por colgado al juego a los 3 s sin estado.
local IDLE_MS, ACTIVE_MS, FIGHT_MS = 1500, 450, 400
local LIGHT_IDLE_MS, LIGHT_ACTIVE_MS, LIGHT_FIGHT_MS = 2000, 700, 500 -- modo liviano; el de calma no puede acercarse a 3 s
local IDLE, ACTIVE, FIGHT = 0, 1, 2
local LINGER_MS = 15000 -- despues de una orden o una charla sigue atenta este rato
local CALM = { following = true, halted = true, arrived = true, none = true, [""] = true }
local lastState, wanted, attentive, lastResult, lastPace = 0, false, 0, nil, nil

local function paceOf(npc, now)
    if npc:downPhase() ~= "up" then return IDLE end -- en el piso no decide nada: su cerebro no usa lo que se le mande
    if npc:inFight() or npc:fleeingNow() then return FIGHT end
    local result = npc:result()
    if result ~= lastResult then
        lastResult, attentive = result, math.max(attentive, now + 5000)
        LXNN.fresh()
    end
    if now < attentive or not (CALM[result] or npc:atEase()) then return ACTIVE end
    return IDLE
end

-- Le hablaron, o le toca hacer algo: que lo sepa ya.
function LXNN.wantState()
    wanted, attentive = true, getTimestampMs() + LINGER_MS
    LXNN.fresh()
    if LXAmy then LXAmy.look() end
end

function LXNN.stateDue(npc)
    local now = getTimestampMs()
    if not wanted and now - lastState < FIGHT_MS then return false end
    local pace = ACTIVE
    if npc and not npc:isDead() then
        local ok, is = pcall(paceOf, npc, now)
        if ok then pace = is end
    end
    if pace ~= lastPace then
        lastPace = pace
        if LXAmy then LXAmy.pace(pace) end
    end
    local every = pace == IDLE and IDLE_MS or pace == ACTIVE and ACTIVE_MS or FIGHT_MS
    if LXNN.light then every = pace == IDLE and LIGHT_IDLE_MS or pace == ACTIVE and LIGHT_ACTIVE_MS or LIGHT_FIGHT_MS end
    if not wanted and now - lastState < every then return false end
    lastState, wanted = now, false
    return true
end

function LXNN.notesMark(notes)
    local last = notes[#notes]
    return #notes .. "/" .. tostring(last and last[1])
end

-- El original lee las ordenes cada 6 ticks: a 60 cuadros por segundo son 100 ms, pero a 15 son 400, y el cerebro solo
-- guarda las ultimas 8 lineas. Con pocos cuadros se podia perder una orden entre dos lecturas. Por reloj no pasa.
local polled = 0
function LXNN.pollDue()
    local now = getTimestampMs()
    if now - polled < 90 then return false end
    polled = now
    return true
end

-- Las ordenes llegan como texto entero cada vez: si es el mismo, ya se leyo.
function LXNN.newCommands(text) return text ~= nil and text ~= "" and LXNN.changed("ordenes", text) end

-- Con que se queda ya eligio que guardar en la mochila: hasta que no le entre algo suelto no hay nada que revisar.
local packed = nil
function LXNN.packed(npc) packed = npc:getInventory():getItems():size() end
function LXNN.stillPacked(npc) return packed ~= nil and npc:getInventory():getItems():size() <= packed end

-- =====================================================================
-- Su zona de mapa: solo cuando esta lejos de todos
-- =====================================================================

LXNN.area = "off"
local function watchArea()
    local npc = LLMNPC_Link and LLMNPC_Link.npc and LLMNPC_Link.npc()
    if not npc then return end
    local want = LLMNPC_Options.ownArea() and not LXNN.light and (not LXAmy or LXAmy.needsArea(npc))
    if want or LXNN.area ~= "off" then LXNN.area = npc:ownArea(want) end
end
LXNN.task("zona propia", 300, watchArea)

-- =====================================================================
-- El patio de la casa, de a poco
-- =====================================================================

-- Son hasta miles de casillas. El original las recorre de una vez, cada 30 s y cada 8 casillas que camina al aire
-- libre, por si justo le dicen "esta es mi casa". Aca se recorren solo si alguien acaba de hablarle, o al llegar a la
-- casa que ya es su hogar, y de a STEP casillas por cuadro.
local STEP, ASKED_MS, HOME_MS = 120, 60000, 600000
local yards = {} -- por jugador: { key, value, at }
local job, askedYard, asker = nil, 0, 0

-- Alguien le hablo: si es "esta es mi casa", el patio que hace falta es el de la casa de quien hablo.
function LXNN.askYard()
    askedYard, asker = getTimestampMs(), LXNN.num()
end

local function spread(seeds, limit, house, open)
    local f = { seen = {}, queue = {}, head = 1, limit = limit, house = house, open = open }
    for _, sq in ipairs(seeds) do
        local k = sq:getX() * 100000 + sq:getY()
        if not f.seen[k] then f.seen[k] = true; f.queue[#f.queue + 1] = sq end
    end
    return f
end

local AROUND = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }

-- Un paso: nil si falta, false si no es un terreno cerrado, o las casillas.
local function advance(f)
    local cell, l, h = getCell(), f.limit, f.house
    for _ = 1, STEP do
        local sq = f.queue[f.head]
        if not sq then return f.seen end
        f.head = f.head + 1
        for _, d in ipairs(AROUND) do
            local x, y = sq:getX() + d[1], sq:getY() + d[2]
            local k = x * 100000 + y
            if not f.seen[k] and not (h and x >= h[1] and x < h[3] and y >= h[2] and y < h[4]) then
                local n = cell:getGridSquare(x, y, 0)
                if not n then
                    if not f.open then return false end
                elseif not n:getBuilding() and (not sq:isBlockedTo(n) or sq:getDoorTo(n) ~= nil) then
                    if x < l[1] or y < l[2] or x >= l[3] or y >= l[4] then
                        if not f.open then return false end
                    else
                        f.seen[k] = true
                        f.queue[#f.queue + 1] = n
                    end
                end
            end
        end
    end
    return nil
end

local function around(house)
    local cell, seeds = getCell(), {}
    local function add(x, y)
        local sq = cell:getGridSquare(x, y, 0)
        if sq and not sq:getBuilding() then seeds[#seeds + 1] = sq end
    end
    for x = house[1] - 1, house[3] do add(x, house[2] - 1); add(x, house[4]) end
    for y = house[2], house[4] - 1 do add(house[1] - 1, y); add(house[3], y) end
    return seeds
end

local function grown(house, by) return { house[1] - by, house[2] - by, house[3] + by, house[4] + by } end

local function startYard(player, key)
    local H, square, num = LLMNPC_Home, player:getCurrentSquare(), player:getPlayerNum()
    local def = square:getBuildingDef()
    if def then
        local house = { def:getX(), def:getY(), def:getX2(), def:getY2() }
        job = { num = num, key = key, house = house, flood = spread(around(house), grown(house, H.YARD_REACH), house, false) }
    elseif square:getZ() == 0 then
        local x, y = square:getX(), square:getY()
        job = { num = num, key = key, flood = spread({ square }, grown({ x, y, x, y }, H.YARD_REACH), nil, false) }
    else
        yards[num] = { key = key, value = "", at = getTimestampMs() }
    end
end

local function stepYard()
    local cells = advance(job.flood)
    if cells == nil then return end
    if cells == false and job.house then
        -- sin cerco todo alrededor: el terreno hasta donde llega
        job.flood, job.house = spread(around(job.house), grown(job.house, LLMNPC_Home.OPEN_REACH), job.house, true), nil
        return
    end
    yards[job.num] = { key = job.key, value = cells and LLMNPC_Home.lxBoxes(cells) or "", at = getTimestampMs() }
    job = nil
end
LXNN.task("patio", 0, function() if not pcall(stepYard) then job = nil end end, function() return job ~= nil end)

-- El patio de donde esta parado ese jugador, si se calculo hace poco. Se calcula cuando fue quien hablo recien, y
-- para el jugador principal tambien al llegar a la casa que ya es su hogar.
function LXNN.yardState(player)
    local square = player and player:getCurrentSquare()
    if not square then return "" end
    local num, def, now = player:getPlayerNum(), square:getBuildingDef(), getTimestampMs()
    local key = def and (def:getX() .. ":" .. def:getY()) or (math.floor(square:getX() / 8) .. "/" .. math.floor(square:getY() / 8))
    local yard = yards[num]
    local mine = yard ~= nil and yard.key == key
    if not job then
        local asked = asker == num and now - askedYard < ASKED_MS and (not mine or now - yard.at > 30000)
        local home = not asked and def ~= nil and player == LXNN.principal() and (not mine or now - yard.at > HOME_MS)
            and LLMNPC_Home.contains(square:getX(), square:getY(), square:getZ())
        if asked or home then startYard(player, key) end
    end
    return mine and yard.value or ""
end

-- Donde esta cada uno de los otros jugadores: su cerebro solo sabe donde esta "el jugador" (el principal), y con eso
-- "esta es mi casa" era siempre la casa del jugador 1. El jar usa estas lineas cuando quien lo dijo fue otro.
function LXNN.addPlaces(out, npc)
    local principal, where = LXNN.principal(), LXNN.where
    if not where then return end
    for _, p in ipairs(LXNN.people()) do
        if p ~= principal then
            local num = p:getPlayerNum()
            local key = "lx_pl" .. num
            out[#out + 1] = string.format("%s_at=%.2f,%.2f,%.2f", key, p:getX(), p:getY(), p:getZ())
            out[#out + 1] = key .. "_room=" .. where.read(where.room, p)
            out[#out + 1] = key .. "_building=" .. where.read(where.building, p)
            out[#out + 1] = key .. "_sees=" .. ((npc and npc:hasClearLine(p)) and 1 or 0)
            if asker == num and getTimestampMs() - askedYard < ASKED_MS then
                out[#out + 1] = key .. "_yard=" .. (LLMNPC_Home and LXNN.yardState(p) or "")
            end
        end
    end
end

-- Su archivo del hogar cambia cuando alguien le habla o lo edita; si no, alcanza con mirarlo cada tanto.
function LXNN.homeEvery() return getTimestampMs() - askedYard < ASKED_MS and 2000 or 15000 end
