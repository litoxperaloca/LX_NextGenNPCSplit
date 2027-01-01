--[[
    LX_NextGenNPCSplit - empezar en la casa de al lado de Amy.

    Suma lugares a la lista de "donde empezar" del juego, tanto en una partida nueva como al volver con otro personaje.
    site: la casa de Amy en LLMNPC_Sites. points: casillas libres de la casa vecina, sacadas del mapa del juego.
]]
require "LXNN_Core"

local NEAR_TILES = 15

LXNN.starts = {
    { town = "Brandenburg, KY", text = "UI_LXNN_start_brandenburg", site = { x = 1942, y = 6040 },
      points = { { posX = 1941, posY = 6014, posZ = 0 }, { posX = 1943, posY = 6014, posZ = 0 }, { posX = 1944, posY = 6012, posZ = 0 } } },
}

function LXNN.addStarts(regions)
    for _, start in ipairs(LXNN.starts) do
        local name, town, there = getText(start.text), false, false
        for _, region in ipairs(regions) do
            if region.name == start.town then town = true end
            if region.name == name then there = true end
        end
        if town and not there then regions[#regions + 1] = { name = name, points = { unemployed = start.points } } end -- sin ese pueblo es otro mapa
    end
end
Events.OnSpawnRegionsLoaded.Add(LXNN.addStarts)

-- El original nunca elige para Amy una casa a menos de 50 casillas de donde empezas. Empezando al lado, es justo esa.
function LXNN.nextDoor(site, x, y)
    for _, start in ipairs(LXNN.starts) do
        if site.x == start.site.x and site.y == start.site.y then
            for _, p in ipairs(start.points) do
                if math.abs(p.posX - x) <= NEAR_TILES and math.abs(p.posY - y) <= NEAR_TILES then return true end
            end
        end
    end
    return false
end

-- =====================================================================
-- Volver al lado de Amy
-- =====================================================================

local BESIDE = "LXNNAmy"

-- Donde esta ahora, si ya viaja con ustedes: su cuerpo, o donde quedo esperando.
function LXNN.whereAmy()
    local Link, Story = LLMNPC_Link, LLMNPC_Story
    if not Link or not Story or not Link.saved or not Story.recruited() then return nil end
    local npc, record = Link.npc(), Link.saved()
    if npc and not npc:isDead() and npc:getCurrentSquare() then return npc:getX(), npc:getY(), npc:getZ() end
    if record.forename and record.x then return record.x, record.y, record.z end
    return nil
end

-- El personaje que llega recien eligio aparecer con ella: que no se mueva de donde esta.
function LXNN.cameBeside()
    local screen = CoopMapSpawnSelect and CoopMapSpawnSelect.instance
    return screen ~= nil and screen.selectedRegion ~= nil and screen.selectedRegion.key == BESIDE
end

-- El juego ofrece "Con el jugador 1", "Con el jugador 2"... En la misma lista, primero, "Junto a Amy".
local function addBeside(screen)
    local x, y, z = LXNN.whereAmy()
    if not x then return end
    local name = getText("UI_LXNN_start_beside", LLMNPC_Link.name())
    local region = { name = name, key = BESIDE, points = { unemployed = { { posX = x, posY = y, posZ = z } } } }
    local items = screen.listbox.items
    screen.listbox:addItem(name, { name = name, region = region, dir = "", desc = getText("UI_LXNN_start_beside_tip"), worldimage = nil })
    table.insert(items, 1, table.remove(items))
    for i, item in ipairs(items) do item.itemindex = i end
    screen.listbox.selected = 1
end

local function watchScreen()
    if not CoopMapSpawnSelect or CoopMapSpawnSelect.lxnnBeside then return end
    CoopMapSpawnSelect.lxnnBeside = true
    local fillList, hasChoices = CoopMapSpawnSelect.fillList, CoopMapSpawnSelect.hasChoices
    function CoopMapSpawnSelect:fillList()
        fillList(self)
        addBeside(self)
    end
    function CoopMapSpawnSelect:hasChoices() return LXNN.whereAmy() ~= nil or hasChoices(self) end
end
Events.OnGameStart.Add(watchScreen)
