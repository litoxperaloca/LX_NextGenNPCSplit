--[[
    LX_NextGenNPCSplit - nucleo (global LXNN)

    Los archivos de este mod que viven en la MISMA ruta que uno de NextGen NPC leen el ORIGINAL instalado, le
    aplican reemplazos literales verificados y lo ejecutan en memoria (LXNN_Patch). Nada del autor se
    redistribuye ni se pisa en disco.

    El original habla siempre de "el jugador": LLMNPC_Base.player(). Aca esa funcion devuelve a quien
    corresponde: dentro de LXNN.as(num, ...) es ese jugador, y afuera el primero que este vivo, que es P1 para el
    cerebro de Amy. Los demas le llegan como personas (LXNN.peopleState) y sus ordenes los nombran (jar, LXAmy).
]]

LXNN = LXNN or {}

require("LXNN_Patch").install(LXNN, require("LXNN_Target"), "LoadPatched")

-- =====================================================================
-- Quien es quien
-- =====================================================================

local function human(num)
    local p = getSpecificPlayer(num)
    if p and not p:isNpc() then return p end
    return nil
end

function LXNN.isHuman(character)
    return character ~= nil and instanceof(character, "IsoPlayer") and not character:isNpc() and human(character:getPlayerNum()) == character
end

-- Jugadores de esta PC que estan vivos, en orden.
function LXNN.people()
    local list = {}
    for num = 0, 3 do
        local p = human(num)
        if p and not p:isDead() then list[#list + 1] = p end
    end
    return list
end

-- P1 para Amy: el primero vivo. Sin nadie vivo, el jugador 1 como en el original.
function LXNN.principal()
    return LXNN.people()[1] or human(0)
end

local actor = nil

function LXNN.player()
    return actor and human(actor) or LXNN.principal()
end

function LXNN.num()
    local p = LXNN.player()
    return p and p:getPlayerNum() or 0
end

-- Corre algo del original como si "el jugador" fuera ese.
function LXNN.as(num, fn, ...)
    local before = actor
    actor = num
    local ok, a, b, c = pcall(fn, ...)
    actor = before
    if not ok then error(a) end
    return a, b, c
end

-- El numero de ese jugador si no es el que manda ahora; nil si es el mismo o no es una persona.
function LXNN.otherNum(character)
    if not LXNN.isHuman(character) or character == LXNN.player() then return nil end
    return character:getPlayerNum()
end

-- Queda alguien mas vivo ademas de este.
function LXNN.otherAlive(character)
    for _, p in ipairs(LXNN.people()) do
        if p ~= character then return true end
    end
    return false
end

function LXNN.nearest(who, most)
    local best, gap = nil, most
    for _, p in ipairs(LXNN.people()) do
        local d = math.sqrt((p:getX() - who:getX()) ^ 2 + (p:getY() - who:getY()) ^ 2)
        if not gap or d < gap then best, gap = p, d end
    end
    return best
end

local function clean(text) return (string.gsub(text, "[|;,=:]", " ")) end

local function forename(p)
    local desc = p:getDescriptor()
    local name = desc and desc:getForename() or ""
    return name ~= "" and name or p:getDisplayName()
end

-- Como lo llama Amy: su nombre, con el apellido si hay dos iguales.
function LXNN.nameOf(player)
    local name = forename(player)
    for _, p in ipairs(LXNN.people()) do
        if p ~= player and forename(p) == name then
            local desc = player:getDescriptor()
            name = name .. " " .. (desc and desc:getSurname() or tostring(player:getPlayerNum() + 1))
            break
        end
    end
    local names = LLMNPC_Link and LLMNPC_Link.saved().lxNames
    return clean(names and names["p" .. player:getPlayerNum()] or name)
end

-- El nombre con el que se presento cada uno en la ventana del comienzo. El original guarda uno solo: el del jugador 1.
function LXNN.callHim(record, name)
    local num = LXNN.num()
    if num == 0 then
        record.calledName = name
    else
        record.lxNames = record.lxNames or {}
        record.lxNames["p" .. num] = name
    end
end

function LXNN.calledName(record, player)
    local num = player:getPlayerNum()
    if num == 0 then return record.calledName end
    return record.lxNames and record.lxNames["p" .. num]
end

-- =====================================================================
-- Lo que sabe Amy de los demas jugadores
-- =====================================================================

local function howIs(npc, p)
    local out = { "another player travelling with you" }
    local health = p:getBodyDamage():getOverallBodyHealth()
    if health < 50 then out[#out + 1] = "badly hurt" elseif health < 80 then out[#out + 1] = "hurt" end
    if p:getBodyDamage():getNumPartsBleeding() > 0 then out[#out + 1] = "bleeding" end
    if p:getVehicle() then out[#out + 1] = "in a vehicle" end
    local holding = npc:holdingOf(p)
    if holding and holding ~= "" then out[#out + 1] = "holding " .. clean(holding) end
    if math.floor(p:getZ()) ~= math.floor(npc:getZ()) then out[#out + 1] = p:getZ() > npc:getZ() and "upstairs from you" or "downstairs from you" end
    return table.concat(out, ", ")
end

-- Se agrega a "things" del estado, con el formato de las cosas que ve. El jar les da el numero: pl1 es P2.
function LXNN.peopleState(npc)
    local principal, out = LXNN.principal(), {}
    for _, p in ipairs(LXNN.people()) do
        if p ~= principal then
            local ok, state = pcall(howIs, npc, p)
            out[#out + 1] = string.format(";P|pl%d|%s|%.1f|%.1f|%d|1|%s|", p:getPlayerNum(), LXNN.nameOf(p), p:getX(), p:getY(),
                math.floor(p:getZ()), ok and state or "another player travelling with you")
        end
    end
    return table.concat(out)
end

-- Lo que dice otro jugador viaja firmado; el jar lo separa.
function LXNN.signed(text)
    local p, principal = LXNN.player(), LXNN.principal()
    if not p or p == principal then return text end
    return "@pl" .. p:getPlayerNum() .. "|" .. LXNN.nameOf(p) .. "|" .. text
end

-- "the player gave you X" con el nombre de quien fue, si no fue P1.
function LXNN.named(text)
    local p, principal = LXNN.player(), LXNN.principal()
    if not p or p == principal then return text end
    return (string.gsub(text, "the player", LXNN.nameOf(p)))
end

function LXNN.itemBy(name)
    LXNN.fresh()
    local p, principal = LXNN.player(), LXNN.principal()
    if not p or p == principal then return name end
    return name .. " (" .. LXNN.nameOf(p) .. " did)"
end

function LXNN.historyText(who, text)
    local p, principal = LXNN.player(), LXNN.principal()
    if who ~= "you" or not p or p == principal then return text end
    return LXNN.nameOf(p) .. ": " .. text
end

-- Cambia con cada linea aunque el historial este lleno: el original miraba solo cuantas hay, y a las 200 no avanzaba.
function LXNN.historyMark(history)
    local last = history[#history]
    return #history .. "/" .. tostring(last and last.at or 0)
end

-- =====================================================================
-- Ordenes que nombran a alguien (las completa el jar)
-- =====================================================================

-- "player" o "pl1" -> jugador vivo, o nil.
function LXNN.who(word)
    if word == "player" then return LXNN.principal() end
    local num = word and tonumber(string.match(word, "^pl(%d)$"))
    local p = num and human(num)
    return p and not p:isDead() and p or nil
end

function LXNN.follow(npc, words)
    local p = LXNN.who(words[1]) or LXNN.principal()
    if not p then return end
    if LXAmy then LXAmy.follow(p:getPlayerNum(), words[2] == "cover") end
    npc:followCharacter(p)
end

-- Saca de la orden a quien va ("@pl1") y se lo avisa al jar. true si ya se encargo de todo ("@all").
function LXNN.handing(words, npc)
    local target = nil
    for i = #words, 1, -1 do
        local word = string.match(words[i], "^@(%w+)$")
        if word then target = word; table.remove(words, i) end
    end
    if target == "all" and LXNN.Serve then
        LXNN.Serve.each(npc, words)
        return true
    end
    local p = LXNN.who(target) or LXNN.principal()
    if LXAmy and p then LXAmy.handTo(p:getPlayerNum()) end
    return false
end

-- Terminada la entrega, vuelve a tratar con quien sigue.
local HANDING = { giving = true, taking = true }
local idleSince = nil
function LXNN.watchHanding(npc)
    if not LXAmy or LXAmy.handing() < 0 then idleSince = nil return end
    if npc and HANDING[npc:result()] then idleSince = nil return end
    idleSince = idleSince or getTimestampMs()
    if getTimestampMs() - idleSince > 1000 then LXAmy.handTo(-1) end
end

-- Alguien le hablo.
function LXNN.spoke()
    LXNN.lastAsker = LXNN.num()
    LXNN.askYard()
end

-- Cualquier orden que la mueva o la ocupe corta la ronda de platos y, salvo seguir, deja de cubrir.
local QUIET = { say = true, bubble = true, face = true, felt = true, emote = true, shout = true, mark = true, priority = true,
    rules = true, holdback = true, routine = true, join = true, spawn = true, wake = true }
local KEEPS_COVER = { follow = true, heal = true, give = true, take = true, fight = true, equip = true, eat = true, drink = true }
function LXNN.ordered(name)
    if QUIET[name] then return end
    LXNN.wantState()
    if LXNN.Serve then LXNN.Serve.cancel() end
    if LXNN.Lead then LXNN.Lead.ordered(name) end
    if LXAmy and not KEEPS_COVER[name] then LXAmy.stopCovering() end
end

-- =====================================================================
-- Muerte y regreso con otro jugador vivo
-- =====================================================================

-- El original trata cualquier muerte como la del unico jugador: Amy quedaba esperando donde murio y olvidaba al otro.
-- Si seguia al que murio, se va con el que tenga cerca; si no hay nadie cerca, se queda ahi.
local WITH_TILES = 40
function LXNN.playerDied(character, npc)
    if npc and LXAmy and LXAmy.following() == character:getPlayerNum() then
        npc:halt()
        LXAmy.follow(-1, false)
        local left = LXNN.nearest(npc, WITH_TILES)
        if left and left ~= character and npc:downPhase() == "up" then LXNN.follow(npc, { "pl" .. left:getPlayerNum() }) end
    end
    if LLMNPC_Link and LLMNPC_Story and LLMNPC_Story.recruited() then
        LLMNPC_Link.noteExchange(LXNN.nameOf(character) .. ", who travelled with you, just died")
    end
end

-- El original escucha solo el grito del jugador 1.
local shouting = {}
function LXNN.watchShouts()
    for _, p in ipairs(LXNN.people()) do
        local num, now = p:getPlayerNum(), NpcBody.isShouting(p) == true
        if now and not shouting[num] then LLMNPC_Story.gesture("shout", p) end
        shouting[num] = now
    end
end

-- Con quien es la historia del comienzo: el que este mas cerca de ella, o de su casa si todavia no aparecio.
function LXNN.storyPlayer(npc, record)
    if record.recruited ~= false then return LXNN.player() end
    local where = npc
    if not where and record.site then
        local s = record.site
        where = { getX = function() return s.x end, getY = function() return s.y end }
    end
    return where and LXNN.nearest(where) or LXNN.player()
end

-- =====================================================================
-- Pantalla y mandos
-- =====================================================================

function LXNN.viewport(num)
    return getPlayerScreenLeft(num), getPlayerScreenTop(num), getPlayerScreenWidth(num), getPlayerScreenHeight(num)
end

function LXNN.size(num) return getPlayerScreenWidth(num), getPlayerScreenHeight(num) end

function LXNN.hasPad(num) return JoypadState ~= nil and JoypadState.players[num + 1] ~= nil end

function LXNN.padOn(window)
    for _, p in ipairs(LXNN.people()) do
        if LXNN.hasPad(p:getPlayerNum()) and isJoypadFocusOnElementOrDescendant(p:getPlayerNum(), window) then return true end
    end
    return false
end

-- Arma un menu del original para ese jugador: lo que elija despues tambien corre como suyo.
function LXNN.asMenu(num, fill, ...)
    local addOption = ISContextMenu.addOption
    ISContextMenu.addOption = function(self, name, target, onSelect, ...)
        local pick = onSelect and function(...) return LXNN.as(num, onSelect, ...) end or nil
        return addOption(self, name, target, pick, ...)
    end
    local ok, err = pcall(LXNN.as, num, fill, ...)
    ISContextMenu.addOption = addOption
    if not ok then error(err) end
end

-- Un menu en esa posicion para el jugador con el que esta. El original usa el del jugador 1, que no existe mientras esta
-- muerto; nil si no queda nadie vivo.
function LXNN.menuAt(x, y)
    local num = LXNN.num()
    if not getPlayerContextMenu(num) then return nil end
    return ISContextMenu.get(num, x, y)
end

function LXNN.menuOf(fill)
    return function(num, ...) LXNN.asMenu(num, fill, num, ...) end
end

-- El chat se abre con el teclado de verdad aunque el jugador 1 tenga mando.
local typing = false
function LXNN.byKeyboard(fn, ...)
    typing = true
    local ok, a = pcall(fn, ...)
    typing = false
    if not ok then error(a) end
    return a
end

-- Si el que abre el chat juega con mando, le toca el teclado en pantalla. quiet: abrirlo solo para mostrar.
function LXNN.talkPad(quiet)
    local num = LXNN.num()
    if typing or not LXNN.hasPad(num) then return false end
    if not quiet and LXNN.Talk then LXNN.Talk.open(num) end
    return true
end

require "LXNN_Rhythm"
