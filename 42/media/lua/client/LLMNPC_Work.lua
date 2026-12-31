-- LX_NextGenNPCSplit: el paso de sus trabajos corre solo mientras trabaja.
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Work.lua", {
    { id = "reloj", find = [[Events.OnTick.Add(function() LLMNPC_Work.tick() end)]], repl = [[LXNN.task("trabajo", 100, function() LLMNPC_Work.tick() end, function() return LLMNPC_Work.busy() end)]] },
})
