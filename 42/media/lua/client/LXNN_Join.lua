--[[
    LX_NextGenNPCSplit - se une sola.

    En el original, Amy sale a pelear y recien pregunta el nombre y si puede ir con vos cuando murieron todos los
    zombis de su casa y hubo cuatro segundos de calma con vos cerca. Si eso no llega (una horda dificil, la muerte de
    uno, la ventana cerrada), queda para siempre "sin unirse" y no hay menu suyo ni ordenes. Aca se queda adentro, con
    la puerta sin llave despues de los primeros zombis, y se une cuando alguien entra a buscarla.
    Opciones -> MODS -> "LX NextGen NPC" lo apaga y vuelve la pregunta del original.
]]
require "LXNN_Core"

local RESCUE_HOURS = 3    -- horas del juego; despues deja de estar protegida aunque siga la pelea
local CHECK_MS = 1000

LXNN.joins = true

local function near(npc, player, tiles)
    return math.floor(npc:getZ()) == math.floor(player:getZ()) and npc:DistTo(player) <= tiles
end

local SHUT = { trapped = true, called = true }

-- Quien entro a su casa: el que esta mas cerca de ella entre los que estan en el mismo edificio.
function LXNN.insideWith(npc)
    local best, gap = nil, nil
    for _, p in ipairs(LXNN.people()) do
        if not p:getVehicle() and NpcSite.sameBuilding(npc:getX(), npc:getY(), npc:getZ(), p:getX(), p:getY(), p:getZ()) then
            local d = npc:DistTo(p)
            if not gap or d < gap then best, gap = p, d end
        end
    end
    return best
end

-- phase: la del original. Devuelve con quien se va, o nil. Encerrada, con el primero que entre.
function LXNN.joinsWith(phase, npc, player)
    if not LXNN.joins or not npc then return nil end
    if SHUT[phase] then return LXNN.insideWith(npc) end
    return LXNN.joinsAlone(phase, npc, player) and player or nil
end

-- El original la hace salir a pelear cuando cayeron dos o tres zombis, o cuando no queda ninguno. Aca le saca la llave a
-- la puerta y espera adentro. true: ya se encargo esto.
function LXNN.waitsInside(record, npc, player)
    if not LXNN.joins or not npc or not record.site or not SHUT[record.phase or "trapped"] then return false end
    if not record.lxOpen then
        record.lxOpen = true
        local s = record.site
        pcall(NpcSite.openDoorNear, s.x, s.y, s.z, player:getX(), player:getY())
        pcall(NpcSite.mendDoors, s.x, s.y, s.z) -- openDoorNear la deja abierta de par en par
        local line = getText("UI_LXNN_come_in")
        npc:shout(line, false)
        LLMNPC_Link.addHistory("her", line, false)
        LXNN.log("la puerta queda sin llave y espera adentro")
    end
    return true
end

function LXNN.calledHint() return LXNN.joins and getText("UI_LXNN_called_hint") or nil end

function LXNN.joinsAlone(phase, npc, player)
    if not LXNN.joins or not npc or not player or player:isDead() then return false end
    if phase == "fighting" or phase == "choice" then return npc:DistTo(player) <= LLMNPC_Story.PRESENT_TILES end
    return phase == "waiting" and near(npc, player, LLMNPC_Story.LEFT_SEE_TILES)
end

-- A quienes ve: el nombre de con quien se va, y los demas que viajan con esa persona.
local function company(player)
    local others = {}
    for _, p in ipairs(LXNN.people()) do
        if p ~= player then others[#others + 1] = LXNN.nameOf(p) end
    end
    local name = LXNN.nameOf(player)
    return name, #others > 0 and " " .. name .. " travels with " .. table.concat(others, " and ") .. ": you go with them all." or ""
end

local GOING = "You made up your mind on your own and asked nobody: you are going with %s from now on.%s Don't ask for a name or whether you may come: both are settled."

local function tell(player, text)
    local name, rest = company(player)
    if LLMNPC_Packs and LLMNPC_Packs.tell then
        LLMNPC_Packs.tell((string.gsub(text, "{who}", function() return name end)) .. " " .. string.format(GOING, name, rest) .. " One short line, your way", true)
    end
end

local checkAt, calmSince = 0, nil

function LXNN.joinNow(record, phase, npc, player)
    calmSince = nil
    if LLMNPC_Choice and LLMNPC_Choice.isOpen() then LLMNPC_Choice.close() end
    local left = record.leftDue
    record.saidName, record.wants, record.leftDue = true, nil, nil
    npc:setRules("") -- salia a pelear solo en su patio
    if SHUT[phase] then
        pcall(NpcSite.unseal)
        pcall(NpcSite.unleashAll)
        npc:setUnseen(false)
        npc:setShutIn(false)
        record.met = true
    end
    local num = player:getPlayerNum()
    LXNN.as(num, LLMNPC_Story.join, true) -- true: sin el texto del original, que cuenta una pregunta que no hubo
    LXNN.follow(npc, { "pl" .. num, "cover" })
    if phase == "waiting" then
        if left then
            npc:addLineChatElement(LLMNPC_Story.LEFT_LINE)
            LLMNPC_Link.addHistory("her", LLMNPC_Story.LEFT_LINE, false)
            tell(player, "{who} came by while the dead had you shut in your house, walked off, and is back now that you got yourself out. You just said: \""
                .. LLMNPC_Story.LEFT_LINE .. "\".")
        else
            tell(player, "You have been keeping to yourself round here, and {who} is back.")
        end
        LXNN.log("se une a " .. LXNN.nameOf(player) .. ", que volvio")
        return
    end
    record.lxRescue = getGameTime():getWorldAgeHours()
    tell(player, SHUT[phase] and "{who} got into the house where you were shut in, to get you out. The dead may still be outside: you stay close to them."
        or phase == "choice" and "{who} cut down the dead round your house, and it is quiet now."
        or (record.eventKills or 0) > 0 and "{who} is cutting down the dead round your house, and you came out to fight beside them. It is not over yet: this is shouted over the fight."
        or "The dead round your house thinned out and you came out: {who} is the first living person you have seen in a long time.")
    LXNN.log("se une a " .. LXNN.nameOf(player) .. " sin preguntar")
end

-- Hasta que termina la pelea de su casa sigue protegida como en el original (se lastima, no cae). Ahi llega la
-- recompensa y da las gracias. alive: cuantos quedan de la horda.
function LXNN.afterRescue(record, npc, player, alive)
    if not record.lxRescue then
        if npc:noDown() then npc:setNoDown(false) end
        return
    end
    local now = getTimestampMs()
    if now < checkAt then return end
    checkAt = now + CHECK_MS
    if not npc:noDown() then npc:setNoDown(true) end
    local Story = LLMNPC_Story
    local calm = near(npc, player, 15) and npc:downPhase() == "up" and alive() == 0 and not Story.threatNear(npc) and not Story.threatNear(player)
    calmSince = calm and (calmSince or now) or nil
    local over = calmSince ~= nil and now - calmSince >= Story.SAFE_MS
    if not over and getGameTime():getWorldAgeHours() - record.lxRescue < RESCUE_HOURS then return end
    record.lxRescue, calmSince = nil, nil
    npc:setNoDown(false)
    local s = record.site
    if not over or not s or math.abs(player:getX() - s.x) + math.abs(player:getY() - s.y) > Story.PRESENT_TILES then return end
    Story.rescueReward(player)
    local radio = record.joinGift == "radio" and " You found two walkie-talkies while you were shut in, and you gave away one, switched on and set to yours: say why (so the two of you can talk when you are apart)." or ""
    local thanks = (record.eventKills or 0) > 0 and " Thank " .. LXNN.nameOf(player)
        .. " properly, in your own words, for coming for you when you were shut in with no way out. Mean it; no gushing." or ""
    if (thanks ~= "" or radio ~= "") and LLMNPC_Packs and LLMNPC_Packs.tell then
        LLMNPC_Packs.tell("it is quiet now: the dead round your house are gone." .. thanks .. radio .. " Three short sentences at most", true)
    end
end
