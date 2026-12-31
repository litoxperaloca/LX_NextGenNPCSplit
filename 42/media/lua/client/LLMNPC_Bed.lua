-- LX_NextGenNPCSplit: su tarea va por el reloj comun (LXNN_Rhythm).
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Bed.lua", {
    { id = "reloj", find = [[Events.OnTick.Add(function() pcall(Bed.tick) end)]], repl = [[LXNN.task("cama", 500, function() Bed.tick() end)]] },
})
