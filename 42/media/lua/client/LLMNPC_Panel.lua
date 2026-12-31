-- LX_NextGenNPCSplit: el boton Health usa al jugador del panel, no al ultimo que actualizo el juego.
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Panel.lua", {
    { id = "quien_revisa", find = [[LLMNPC_Down.examine(getPlayer())]], repl = [[LLMNPC_Down.examine(LLMNPC_Base.player())]] },
})
