--[[
    LX_NextGenNPCSplit - Amy en el piso.

    Con 5 % de salud cae y de ahi no baja: no se mueve, no pelea, los zombis la ignoran, y no se la da por perdida aunque
    la dejen sola (el jar, LxDown). Aca esta como se la levanta. Con 10 % se para sola, herida. Se llega de tres maneras,
    que se suman: cada herida vendada y cada medicina le suben la salud, y con todo vendado se repone de a poco. Vendarla
    entera y ayudarla a pararse (el original) sigue andando igual.
]]
require "LXNN_Core"
require "LLMNPC_Down"
require "TimedActions/ISBaseTimedAction"

LXNN.softFalls = true
LXNN.Fall = {}
local Fall = LXNN.Fall

local RISE = 10
local PER_BANDAGE, REST_POINTS, REST_HOURS = 1, 1, 0.2 -- vendada del todo: 5 puntos en una hora del juego
local REACH = 2.5
-- Una dosis de cada una por caida. Ninguna alcanza sola.
local MEDICINES = {
    { "Base.Antibiotics", 3 }, { "Base.Pills", 3 }, { "Base.PillsBeta", 2 }, { "Base.PillsVitamins", 2 }, { "Base.AlcoholWipes", 1 },
}

local function her() return LLMNPC_Link and LLMNPC_Link.npc and LLMNPC_Link.npc() or nil end
local function note(p, key, ...) if p then p:setHaloNote(getText(key, ...), 255, 200, 120, 400) end end

function Fall.down()
    local npc = her()
    return npc ~= nil and not npc:isDead() and npc:downPhase() == "down"
end

function Fall.health() return LXAmy and math.floor(LXAmy.health(her()) + 0.5) or 0 end

function Fall.near(player)
    local npc = her()
    return npc ~= nil and math.floor(npc:getZ()) == math.floor(player:getZ()) and npc:DistTo(player) <= REACH
end

-- Heridas abiertas sin vendar.
function Fall.wounds()
    local out, parts = {}, her():getBodyDamage():getBodyParts()
    for i = 0, parts:size() - 1 do
        local part = parts:get(i)
        if (part:bleeding() or part:getBandageNeededDamageLevel() > 0) and not part:bandaged() then out[#out + 1] = part end
    end
    return out
end

local function carried(player, test)
    local out = {}
    for _, inv in ipairs({ player:getInventory(), her():getInventory() }) do
        local found = inv:getAllEvalRecurse(test)
        for i = 0, found:size() - 1 do out[#out + 1] = found:get(i) end
    end
    return out
end

local function usable(item) return not instanceof(item, "DrainableComboItem") or item:getCurrentUsesFloat() > 0 end

local function fallNow()
    local record = LLMNPC_Link.saved()
    record.lxFall = record.lxFall or { doses = {} }
    return record.lxFall
end

-- Lo que hay para darle entre los dos, lo mas fuerte primero, sin repetir: { item, tipo, puntos }.
function Fall.medicines(player)
    local out, given = {}, fallNow().doses
    for _, m in ipairs(MEDICINES) do
        if not given[m[1]] then
            local item = carried(player, function(it) return it:getFullType() == m[1] and usable(it) end)[1]
            if item then out[#out + 1] = { item = item, kind = m[1], points = m[2] } end
        end
    end
    return out
end

function Fall.dose(player, medicine)
    local item = medicine.item
    if instanceof(item, "DrainableComboItem") then item:Use()
    elseif item:getContainer() then item:getContainer():Remove(item) end
    fallNow().doses[medicine.kind] = true
    LXAmy.heal(her(), medicine.points)
    LXNN.as(player:getPlayerNum(), LLMNPC_Link.noteExchange, "the player gave you medicine while you were down: " .. item:getDisplayName())
end

-- ---------------------------------------------------------------- acciones

LXNN_MedicineAction = ISBaseTimedAction:derive("LXNN_MedicineAction")
function LXNN_MedicineAction:isValid() return Fall.down() and self.medicine.item:getContainer() ~= nil end
function LXNN_MedicineAction:waitToStart()
    self.character:faceThisObject(her())
    return self.character:shouldBeTurning()
end
function LXNN_MedicineAction:start()
    self:setActionAnim("Loot")
    self:setAnimVariable("LootPosition", "Low")
end
function LXNN_MedicineAction:perform()
    Fall.dose(self.character, self.medicine)
    ISBaseTimedAction.perform(self)
end
function LXNN_MedicineAction:complete() return true end
function LXNN_MedicineAction:new(character, medicine)
    local o = ISBaseTimedAction.new(self, character)
    o.medicine, o.maxTime, o.stopOnWalk, o.stopOnRun = medicine, 120, true, true
    return o
end

local function approach(player)
    local square = her():getSquare()
    if not square then return false end
    return Fall.near(player) or luautils.walkAdj(player, square, true)
end

function Fall.give(num)
    local player = getSpecificPlayer(num)
    local list = Fall.medicines(player)
    if #list == 0 then return note(player, "UI_LXNN_no_medicine") end
    if not approach(player) then return end
    for _, medicine in ipairs(list) do ISTimedActionQueue.add(LXNN_MedicineAction:new(player, medicine)) end
end

-- Todo lo que se pueda de una vez: vendas, y con todas las heridas vendadas ayudarla a pararse; si no alcanzan, medicinas.
function Fall.treat(num)
    local player = getSpecificPlayer(num)
    local wounds, bandages = Fall.wounds(), carried(player, function(item) return item:isCanBandage() end)
    if #wounds > 0 and #bandages == 0 then return Fall.give(num) end
    if not approach(player) then return end
    for i, part in ipairs(wounds) do
        if not bandages[i] then break end
        ISInventoryPaneContextMenu.transferIfNeeded(player, bandages[i])
        ISTimedActionQueue.add(ISApplyBandage:new(player, her(), bandages[i], part, true))
    end
    if #wounds <= #bandages then return ISTimedActionQueue.add(LLMNPC_HelpUpAction:new(player)) end
    for _, medicine in ipairs(Fall.medicines(player)) do ISTimedActionQueue.add(LXNN_MedicineAction:new(player, medicine)) end
end

-- ---------------------------------------------------------------- lo que pasa mientras tanto

local function watch()
    local fall, hours = fallNow(), getGameTime():getWorldAgeHours()
    local open = #Fall.wounds()
    if not fall.at then
        fall.at, fall.open, fall.rested = hours, open, hours
        local name = LLMNPC_Link.name()
        for _, p in ipairs(LXNN.people()) do note(p, "UI_LXNN_fell", name) end
    end
    if open < fall.open then LXAmy.heal(her(), (fall.open - open) * PER_BANDAGE) end
    fall.open = open
    if open > 0 then fall.rested = hours
    elseif hours - fall.rested >= REST_HOURS then
        fall.rested = fall.rested + REST_HOURS
        LXAmy.heal(her(), REST_POINTS)
    end
    if LXAmy.health(her()) >= RISE and not LXNN.Carry.active() and LXAmy.rise(her()) then LXNN.log("se levanta con " .. Fall.health() .. " %") end
end

LXNN.task("caida", 1000, function()
    if not LXAmy or not LXNN.softFalls or not her() then return end
    if Fall.down() then return watch() end
    local record = LLMNPC_Link.saved()
    if record.lxFall then record.lxFall = nil end
end)

-- En el piso su cerebro no contesta: unas palabras, para que se sepa que oye. El original avisa que esta inconsciente.
-- true: el aviso del original no hace falta.
local WORDS, answerAt = 6, 0
function LXNN.downAnswer()
    if not LXNN.softFalls or not Fall.down() then return false end
    local now = getTimestampMs()
    if now < answerAt then return true end
    answerAt = now + 3000
    local line = getText("UI_LXNN_weak_" .. (ZombRand(WORDS) + 1))
    her():addLineChatElement(line)
    LLMNPC_Link.addHistory("her", line, false)
    return true
end

-- ---------------------------------------------------------------- cargarla

--[[
    Con el mod Yo Te Llevo activo se usan sus animaciones (la lleva al hombro); sin el, la arrastra detras. Ella ya esta
    en el piso, asi que se saltean las partes en las que ese mod levanta a alguien parado.
]]
LXNN.Carry = {}
local Carry = LXNN.Carry
local TURN, DRAG = 0.6, 0.7
local TIRES = 0.0006 -- por medio segundo caminando; corriendo, el doble
local GAITS = { movement = "walk", run = "run", sprint = "run" }
local FALLEN = { falldown = true, knockeddown = true, falling = true, onground = true, getup = true }
local EXITS = { { -0.2, -0.55 }, { 0.55, 0 }, { -0.55, 0 }, { 0, 0.55 } }
local now = nil -- { num, hands, aimed, tired }

function Carry.active() return now ~= nil end
function Carry.by() return now and now.num or nil end

local function animated()
    local mods = getActivatedMods()
    return mods ~= nil and (mods:contains("AyudarCompanero") or mods:contains("\\AyudarCompanero")) == true
end

local function put(npc, x, y, z)
    npc:setX(x) npc:setY(y) npc:setZ(z)
    npc:setLastX(x) npc:setLastY(y) npc:setLastZ(z)
end

local function offset(x, y, angle, left, back)
    local c, s = math.cos(math.rad(angle)), math.sin(math.rad(angle))
    return x + s * left - c * back, y - c * left - s * back
end

local function free(from, x, y, z)
    local square = getCell():getGridSquare(math.floor(x), math.floor(y), math.floor(z))
    if not square then return false end
    return square == from or not from:isBlockedTo(square) and square:TreatAsSolidFloor() and not square:isSolid() and not square:isSolidTrans()
end

function Carry.drop()
    local was, npc = now, her()
    now = nil
    if not was then return end
    local player = was.player
    for _, name in ipairs({ "AC_Role", "AC_Phase", "AC_Gait" }) do
        player:clearVariable(name)
        if npc then npc:clearVariable(name) end
    end
    player:setTurnDelta(1)
    player:setBannedAttacking(false)
    player:setIgnoreAutoVault(false)
    for i, item in pairs(was.hands) do
        if player:getInventory():contains(item) then
            if i == 1 then player:setPrimaryHandItem(item) else player:setSecondaryHandItem(item) end
        end
    end
    if not npc then return end
    local from = player:getCurrentSquare()
    if from and was.animated then
        for _, e in ipairs(EXITS) do
            local x, y = offset(player:getX(), player:getY(), player:getAnimAngle(), e[1], e[2])
            if free(from, x, y, player:getZ()) then put(npc, x, y, player:getZ()) break end
        end
    end
    npc:setSolid(true)
    if was.animated then LXAmy.carried(npc, false) end
end

function Carry.begin(player)
    local npc = her()
    if now or not Fall.down() or player:getVehicle() then return end
    now = { num = player:getPlayerNum(), player = player, hands = {}, aimed = player:isAiming(), tired = getTimestampMs(), animated = animated() }
    if now.animated and not LXAmy.carried(npc, true) then now.animated = false end
    now.hands[1], now.hands[2] = player:getPrimaryHandItem(), player:getSecondaryHandItem()
    player:setPrimaryHandItem(nil)
    player:setSecondaryHandItem(nil)
    player:setBannedAttacking(true)
    player:setIgnoreAutoVault(true)
    player:setTurnDelta(TURN)
    npc:setSolid(false)
    note(player, "UI_LXNN_carrying", LLMNPC_Link.name())
end

local function hold()
    local p, npc = now.player, her()
    if not npc or not Fall.down() or p:isDead() or p:getVehicle() or p:isAsleep() or not p:getCurrentSquare() then return Carry.drop() end
    local state = p:getCurrentActionContextStateName()
    if p:isKnockedDown() or FALLEN[state] then return Carry.drop() end
    -- Apuntar es bajarla. Si ya venia apuntando al levantarla no cuenta.
    if not p:isAiming() then now.aimed = false elseif not now.aimed then return Carry.drop() end
    local x, y, z, angle = p:getX(), p:getY(), p:getZ(), p:getAnimAngle()
    if now.animated then
        p:setVariable("AC_Role", "carrier")
        p:setVariable("AC_Phase", "hold")
        npc:setVariable("AC_Role", "carried")
        npc:setVariable("AC_Phase", "hold")
        npc:setVariable("AC_Gait", GAITS[state] or "idle")
    else
        local bx, by = offset(x, y, angle, 0, DRAG)
        if free(p:getCurrentSquare(), bx, by, z) then x, y = bx, by end
    end
    put(npc, x, y, z)
    npc:setTargetAndCurrentDirection(math.cos(math.rad(angle)), math.sin(math.rad(angle)))
    local t = getTimestampMs()
    if t - now.tired >= 500 then
        now.tired = t
        if GAITS[state] then p:getStats():remove(CharacterStat.ENDURANCE, TIRES * (GAITS[state] == "run" and 2 or 1)) end
    end
end

-- Despues de que el juego movio a todos: si fuera antes, ella iria siempre un cuadro atras.
Events.OnTick.Add(function()
    if not now then return end
    local ok, err = pcall(hold)
    if not ok then LXNN.log("no la puede cargar: " .. tostring(err)); pcall(Carry.drop); now = nil end
end)

LXNN_LiftAction = ISBaseTimedAction:derive("LXNN_LiftAction")
function LXNN_LiftAction:isValid() return Fall.down() and not Carry.active() and Fall.near(self.character) end
function LXNN_LiftAction:waitToStart()
    self.character:faceThisObject(her())
    return self.character:shouldBeTurning()
end
function LXNN_LiftAction:start()
    self:setActionAnim("Loot")
    self:setAnimVariable("LootPosition", "Low")
end
function LXNN_LiftAction:perform()
    ISBaseTimedAction.perform(self)
    Carry.begin(self.character)
end
function LXNN_LiftAction:complete() return true end
function LXNN_LiftAction:new(character)
    local o = ISBaseTimedAction.new(self, character)
    o.maxTime, o.stopOnWalk, o.stopOnRun = 110, true, true
    return o
end

function Carry.start(num)
    local player = getSpecificPlayer(num)
    if Carry.active() or not Fall.down() or player:getVehicle() or not approach(player) then return end
    ISTimedActionQueue.add(LXNN_LiftAction:new(player))
end

-- ---------------------------------------------------------------- en su menu

LLMNPC_ChatMenu.add("lxnn_fall", function(context, player, near)
    if not Fall.down() then return end
    local num, name = player:getPlayerNum(), LLMNPC_Link.name()
    if Carry.by() == num then return context:addOption(getText("UI_LXNN_drop", name), nil, Carry.drop) end
    if not near or Carry.active() then return end
    context:addOption(getText("UI_LXNN_carry", name), num, Carry.start)
    local medicines = Fall.medicines(player)
    local option = context:addOption(getText("UI_LXNN_medicine", tostring(Fall.health())), num, Fall.give)
    local tip, names = ISToolTip:new(), {}
    for i, m in ipairs(medicines) do names[i] = m.item:getDisplayName() .. " +" .. m.points end
    tip.description = #names > 0 and table.concat(names, ", ") or getText("UI_LXNN_no_medicine")
    option.toolTip, option.notAvailable = tip, #names == 0
end, 19)
