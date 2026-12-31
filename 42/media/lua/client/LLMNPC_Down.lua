-- LX_NextGenNPCSplit: con mando tambien se queda quieta mientras la curan.
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Down.lua", {
    { id = "ventana_medica",
      find = [[window:isReallyVisible() and window:isMouseOver()]],
      repl = [[window:isReallyVisible() and (window:isMouseOver() or LXNN.padOn(window))]] },
})
