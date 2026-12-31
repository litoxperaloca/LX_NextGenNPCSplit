-- LX_NextGenNPCSplit: corre cuando aprietan el boton del medio o mientras le queda algo por construir.
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Build.lua", {
    { id = "reloj", find = "\nEvents.OnTick.Add(onTick)\n",
      repl = [[

LXNN.task("construir", 0, onTick, LXNN.onChange(function() return isMouseButtonDown(BUTTON) end, 2000, function() return Build.left() > 0 end))
]] },
})
