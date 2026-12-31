-- LX_NextGenNPCSplit: la tecla compartida con el bipode mira el arma del jugador del teclado.
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Guns.lua", {
    { id = "reloj", find = "    Events.OnTick.Add(function()\n        ticks = ticks + 1\n        if ticks % 30 ~= 0 then return end\n", repl = "    LXNN.task(\"cerrojo\", 1000, function()\n" },
    { id = "quien_tiene_el_arma", find = [[local player = getPlayer()]], repl = [[local player = LLMNPC_Base.player()]] },
})
