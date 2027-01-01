-- LX_NextGenNPCSplit - el mapa del mundo que el original crea para marcar la casa de Amy, escondido de verdad.
require "LXNN_Core"

-- Lo que el juego le hace la primera vez que alguien abre el mapa: como ya existe, no lo iba a hacer mas.
function LXNN.hideMap(map, player)
    map:setVisible(false)
    pcall(function()
        map:setHideUnvisitedAreas(map.hideUnvisitedAreas)
        map:setShowPlayers(map.showPlayers)
        map:setShowRemotePlayers(map.showRemotePlayers)
        map:setShowPlayerNames(map.showPlayerNames)
        map:setShowCellGrid(map.showCellGrid)
        map:setShowTileGrid(map.showTileGrid)
        map:setIsometric(map.isometric)
        map.mapAPI:resetView()
        if player then map.mapAPI:centerOn(player:getX(), player:getY()) end
        map.mapAPI:setZoom(18.0)
        map:restoreSettings()
    end)
end

-- Por si otro mod hace lo mismo: "visible" dos veces seguidas sin estar entre lo que dibuja el juego es que nadie lo abrio.
local seen = false
LXNN.task("mapa", 2000, function()
    local map = ISWorldMap_instance
    local ghost = map ~= nil and map:isVisible() and not map:isReallyVisible()
    if ghost and seen then
        map:setVisible(false)
        LXNN.log("el mapa del mundo estaba abierto sin verse: el clic derecho vuelve a andar")
    end
    seen = ghost
end)
