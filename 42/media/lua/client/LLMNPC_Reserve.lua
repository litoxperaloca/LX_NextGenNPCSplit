-- LX_NextGenNPCSplit: su reserva se revisa cada 2 s, cuando esta con ellos.
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Reserve.lua", {
    { id = "reloj", group = "reloj", find = [[Events.OnTick.Add(function() pcall(R.tick) end)]], repl = [[LXNN.task("reserva", 2000, function() R.tick() end, function() return LLMNPC_Story.recruited() end)]] },
    { id = "cuenta", group = "reloj", find = "    ticks = ticks + 1\n    if ticks % R.CHECK_TICKS ~= 0 then return end\n", repl = "" },
})
