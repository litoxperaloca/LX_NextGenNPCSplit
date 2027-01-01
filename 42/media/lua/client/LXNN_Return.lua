--[[
    LX_NextGenNPCSplit - cuando alguien muere y vuelve con otro personaje.

    Que Amy esta con ustedes se guarda en la partida, no en el personaje: sigue unida y se la maneja igual. Lo que cambia es
    quien es el que llega. El original dice que es la misma persona "con otra cara", y solo para el jugador 1. Aca es otra
    persona: alguien a quien el que murio le habia hablado de ella y le dejo su canal. Llega con un walkie-talkie en esa
    frecuencia, asi le puede hablar aunque aparezca lejos. Ella sabe a quien perdio, y lo que confia en el grupo queda.
    Opciones -> MODS -> "LX NextGen NPC" vuelve a "la misma persona".
]]
require "LXNN_Core"
require "LLMNPC_Story"
require "LLMNPC_Packs"

LXNN.returnMode = 1 -- 1: otra persona; 2: la misma, como en el original

local MEET_TILES = 10

local function hours() return getGameTime():getWorldAgeHours() end
local function dayOf(at) return math.floor(at / 24) + 1 end
local function saved() return LLMNPC_Link and LLMNPC_Link.saved and LLMNPC_Link.saved() or nil end
local function joined() return LLMNPC_Link ~= nil and LLMNPC_Story ~= nil and LLMNPC_Story.recruited() end

local function died(character)
    if not joined() or not LXNN.isHuman(character) then return end
    local r, key = saved(), "p" .. character:getPlayerNum()
    r.lxDead = r.lxDead or {}
    r.lxDead[key] = { name = LXNN.calledName(r, character) or LXNN.nameOf(character), at = hours() }
    if r.lxCame then r.lxCame[key] = nil end
    -- Lo que sentia por quien murio no pasa a quien llega. Lo que confia en el grupo, si.
    if LXNN.returnMode == 1 and character:getPlayerNum() == 0 and r.affinity and r.affinity.bond == "love" then
        r.affinity.bond, r.affinity.romance = "friend", 0
    end
end
Events.OnPlayerDeath.Add(function(character) pcall(died, character) end)

local function arrived(num, player)
    local r = saved()
    local dead = r and player and not player:isNpc() and r.lxDead and r.lxDead["p" .. num]
    if not dead or player:isDead() then return end
    r.lxDead["p" .. num] = nil
    if r.lxNames then r.lxNames["p" .. num] = nil end -- el nombre con el que se habia presentado el anterior
    r.lxCame = r.lxCame or {}
    r.lxCame["p" .. num] = { dead = dead.name, at = dead.at }
    LXNN.log(LXNN.nameOf(player) .. " llega despues de la muerte de " .. dead.name)
end
Events.OnCreatePlayer.Add(function(num, player) pcall(arrived, num, player) end)

-- =====================================================================
-- El encuentro
-- =====================================================================

local OTHER = "%s just came up to you: a stranger, carrying a walkie-talkie on your channel. %s was a friend of %s, and %s had told them about you and how to find you if anything happened. "
    .. "%s is dead: you lost someone you travelled with. %s travels with you from now on. Don't ask whether they may come, and don't ask for a name: both are settled. "
    .. "React to all of it, say %s's name once, in your own way. Three short sentences at most"
local SAME = "%s is back with you: it is %s, who died and came back looking different. You know them and remember everything you shared. One or two short sentences"

local function meet(num, player, came)
    came.met = true
    local name, dead = LXNN.nameOf(player), came.dead
    if LXNN.returnMode == 1 then
        LLMNPC_Packs.tell(string.format(OTHER, name, name, dead, dead, dead, name, dead) .. ", in " .. LXNN.language(), true)
    elseif num ~= 0 then -- al jugador 1 lo saluda el original
        LLMNPC_Packs.tell(string.format(SAME, name, dead) .. ", in " .. LXNN.language(), true)
    end
end

LXNN.task("llegada", 1000, function()
    local r, npc = saved(), LLMNPC_Link.npc()
    for num = 0, 3 do
        local came, player = r.lxCame["p" .. num], getSpecificPlayer(num)
        if came and player and not player:isDead() and not (came.met and came.radio) then
            if not came.radio then
                came.radio = true
                if LXNN.as(num, LLMNPC_Link.giftRadio) then
                    player:setHaloNote(getText("UI_LXNN_came_radio", LLMNPC_Link.name(), came.dead), 200, 210, 230, 700)
                end
            end
            if num == 0 and LXNN.returnMode == 1 then r.greet = nil end -- "volviste! pero estas distinto?" ya no va
            if npc and not npc:isDead() and npc:downPhase() == "up" and not npc:inFight() and not npc:fleeingNow()
                    and math.floor(npc:getZ()) == math.floor(player:getZ()) and npc:DistTo(player) <= MEET_TILES then
                meet(num, player, came)
            end
        end
    end
end, function() return joined() and saved().lxCame ~= nil end)

-- =====================================================================
-- Lo que su cerebro sabe siempre
-- =====================================================================

local function lines()
    local r, out = saved(), {}
    if not joined() or not r.lxCame then return out end
    for num = 0, 3 do
        local came, player = r.lxCame["p" .. num], getSpecificPlayer(num)
        if came and player and not player:isDead() then
            local name, dead = LXNN.nameOf(player), came.dead
            if LXNN.returnMode == 2 then
                out[#out + 1] = name .. " is " .. dead .. ", who died on day " .. dayOf(came.at) .. " and came back looking different: the same person to you."
            elseif came.met then
                out[#out + 1] = name .. " is not " .. dead .. ". " .. dead .. " died on day " .. dayOf(came.at) .. "; " .. name .. ", a friend of theirs, came to find you afterwards and travels with you."
                    .. " What you lived with " .. dead .. " was with " .. dead .. ": " .. name .. " knows only what they were told. You trust " .. name .. " for " .. dead .. "'s sake."
            else
                out[#out + 1] = name .. " is someone you have never met: a friend of " .. dead .. ", who died on day " .. dayOf(came.at) .. " and had told them about you and your radio channel."
                    .. " They are on their way to you, and travel with you from now on. You have only heard them over the walkie-talkie, if at all."
            end
        end
    end
    return out
end

local factsHex = LLMNPC_Packs.factsHex
function LLMNPC_Packs.factsHex()
    local hex, ok, mine = factsHex(), pcall(lines)
    if not ok or #mine == 0 then return hex end
    return hex .. BrainLink.toHex((hex ~= "" and "\n- " or "- ") .. table.concat(mine, "\n- "))
end
