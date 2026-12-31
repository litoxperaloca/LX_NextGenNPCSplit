-- LX_NextGenNPCSplit: una vez por segundo, por el reloj comun.
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Watch.lua", {
    { id = "reloj", find = [[Events.OnTick.Add(function() pcall(tick) end)]], repl = [[LXNN.task("lo que hacen", 1000, tick)]] },
})
