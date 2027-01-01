--[[
    LX_NextGenNPCSplit - que ve cada jugador de Amy, y donde esta ella.

    Juntos, lo que dice y los avisos salen solo en la pantalla del jugador 1: el otro le habla y la maneja igual, sin nada
    que le tape su mitad. Cuando se separan, cada uno ve lo suyo.
]]
require "LXNN_Core"
require "LLMNPC_Text"

local T = LLMNPC_T

LXNN.screenMode = 1 -- 1: juntos, solo el jugador 1; 2: siempre los dos; 3: siempre solo el jugador 1

local NEAR, FAR = 22, 30 -- entra y sale a distancias distintas para no titilar
local together, shown = {}, {}

-- Lo que pidio ese jugador se lo muestra aunque en general no vea nada.
function LXNN.showTo(num, ms) shown[num] = getTimestampMs() + ms end

function LXNN.sees(num)
    local main, p = LXNN.principal(), getSpecificPlayer(num)
    if LXNN.screenMode == 2 or not main or not p or main == p or main:getPlayerNum() == num then return true end
    if shown[num] and getTimestampMs() < shown[num] then return true end
    if LXNN.screenMode == 3 then return false end
    local gap = math.max(math.abs(p:getX() - main:getX()), math.abs(p:getY() - main:getY()))
    together[num] = gap <= (together[num] and FAR or NEAR)
    return not together[num]
end

LXNN.task("quien ve", 400, function()
    local npc, players = LLMNPC_Link and LLMNPC_Link.npc and LLMNPC_Link.npc() or nil, 0
    if not LXAmy then return end
    for _, p in ipairs(LXNN.people()) do
        if not LXNN.sees(p:getPlayerNum()) then players = players + 2 ^ p:getPlayerNum() end
    end
    LXAmy.hideWords(npc, players)
end)

-- =====================================================================
-- "¿Donde esta Amy?": una flecha hacia ella, diez segundos
-- =====================================================================

local SHOW_MS, MOVE_MS = 10000, 250
local arrows = {} -- por jugador: { arrow, till, at() }

local function remove(num)
    local a = arrows[num]
    arrows[num] = nil
    if a then getWorldMarkers():removeDirectionArrow(a.arrow) end
end

-- Una flecha para ese jugador hacia at(), que devuelve x, y, z (nil la saca).
function LXNN.arrowTo(num, at, ms, color)
    remove(num)
    local player, x, y, z = getSpecificPlayer(num), at()
    if not player or not x then return false end
    color = color or { 0.95, 0.76, 0.55 }
    local arrow = getWorldMarkers():addDirectionArrow(player, math.floor(x), math.floor(y), math.floor(z or 0), nil, color[1], color[2], color[3], 1)
    arrows[num] = { arrow = arrow, till = getTimestampMs() + ms, at = at }
    return true
end

function LXNN.arrowOff(num) remove(num) end

LXNN.task("flecha", MOVE_MS, function()
    local now = getTimestampMs()
    for num = 0, 3 do
        local a = arrows[num]
        if a then
            local x, y, z = a.at()
            if not x or now >= a.till or not getSpecificPlayer(num) then remove(num)
            else a.arrow:setX(math.floor(x)) a.arrow:setY(math.floor(y)) a.arrow:setZ(math.floor(z or 0)) end
        end
    end
end, function() return arrows[0] ~= nil or arrows[1] ~= nil or arrows[2] ~= nil or arrows[3] ~= nil end)

local WINDS = { "e", "se", "s", "sw", "w", "nw", "n", "ne" }
function LXNN.windOf(dx, dy) return WINDS[math.floor((math.deg(math.atan2(dy, dx)) + 382.5) / 45) % 8 + 1] end

function LXNN.showWhere(num)
    local player, x, y, z = getSpecificPlayer(num), LXNN.whereAmy()
    local npc = LLMNPC_Link.npc()
    if not x and npc then x, y, z = npc:getX(), npc:getY(), npc:getZ() end
    if not player or not x then return end
    local name = LLMNPC_Story.nameKnown() and LLMNPC_Link.name() or T("Survivor")
    local dx, dy = x - player:getX(), y - player:getY()
    local floors = math.floor(z) - math.floor(player:getZ())
    local text = getText("UI_LXNN_where_at", name, tostring(math.floor(math.sqrt(dx * dx + dy * dy) + 0.5)), getText("UI_LXNN_wind_" .. LXNN.windOf(dx, dy)))
    if floors ~= 0 then text = text .. ", " .. getText(floors > 0 and "UI_LXNN_upstairs" or "UI_LXNN_downstairs") end
    player:setHaloNote(text, 240, 200, 140, 500)
    LXNN.arrowTo(num, function()
        local ax, ay, az = LXNN.whereAmy()
        if not ax then return x, y, z end
        return ax, ay, az
    end, SHOW_MS)
end
