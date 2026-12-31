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
