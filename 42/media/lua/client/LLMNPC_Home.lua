-- LX_NextGenNPCSplit: la ayuda para marcar el hogar dice como se hace con mando (ver LXNN_Windows).
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Home.lua", {
    { id = "reloj", find = [[Events.OnTick.Add(function() H.tick() end)]], repl = [[LXNN.task("hogar", 500, function() H.tick() end)]] },
    { id = "archivo", find = [[if now - readAt < 2000 then return H.parts end]], repl = [[if now - readAt < LXNN.homeEvery() then return H.parts end]] },
    { id = "cajas", find = "local function flood(", repl = "H.lxBoxes = boxes\n\nlocal function flood(" },
    { id = "ayuda", find = [[self:drawText(how, 10,]], repl = [[self:drawText(LXNN.homeHint(self) or how, 10,]] },
})
