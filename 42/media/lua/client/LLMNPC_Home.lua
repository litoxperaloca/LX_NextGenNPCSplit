-- LX_NextGenNPCSplit: la ayuda para marcar el hogar dice como se hace con mando (ver LXNN_Windows).
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Home.lua", {
    { id = "ayuda", find = [[self:drawText(how, 10,]], repl = [[self:drawText(LXNN.homeHint(self) or how, 10,]] },
})
