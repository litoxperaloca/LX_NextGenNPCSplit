-- LX_NextGenNPCSplit: las cosas de Amy, con las mismas reglas para todos los jugadores.
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Items.lua", {
    { id = "cualquiera",
      find = [[action.character ~= her() and action.character == LLMNPC_Base.player() end]],
      repl = [[action.character ~= her() and LXNN.isHuman(action.character) end]] },
    { id = "quien_dio", find = [[noteMoved("in", name)]], repl = [[noteMoved("in", LXNN.itemBy(name))]] },
    { id = "quien_saco", find = [[noteMoved("out", name)]], repl = [[noteMoved("out", LXNN.itemBy(name))]] },
    { id = "ventana_de_cada_uno",
      find = [[if state ~= "beforeFloor" or page.onCharacter or not herInReach() then return end]],
      repl = [[if state ~= "beforeFloor" or page.onCharacter or not LXNN.as(page.player or 0, herInReach) then return end]] },
    { id = "al_alcance", find = "    local now = herInReach()\n", repl = "    local now = LXNN.reachMark(herInReach)\n" },
    { id = "menu_regalo", find = [[Events.OnFillInventoryObjectContextMenu.Add(onItemMenu)]], repl = [[Events.OnFillInventoryObjectContextMenu.Add(LXNN.menuOf(onItemMenu))]] },
})
