-- LX_NextGenNPCSplit: la tecla compartida con el bipode mira el arma del jugador del teclado.
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Guns.lua", {
    { id = "quien_tiene_el_arma", find = [[local player = getPlayer()]], repl = [[local player = LLMNPC_Base.player()]] },
})
