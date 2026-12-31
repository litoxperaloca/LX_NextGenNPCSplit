-- LX_NextGenNPCSplit: sin un mod de gente hostil alcanza con preguntar cada tanto si aparecio uno.
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Hostiles.lua", {
    { id = "reloj", group = "reloj", find = [[Events.OnTick.Add(function() pcall(tick) end)]], repl = [[LXNN.task("hostiles", 700, tick)]] },
    { id = "cuenta", group = "reloj", find = "    ticks = ticks + 1\n    if ticks % H.EVERY_TICKS ~= 0 then return end\n", repl = "" },
    { id = "sin_nadie", group = "reloj", find = "        if named then named = false npc:setFoe(nil) end\n        return\n", repl = "        if named then named = false npc:setFoe(nil) end\n        return 10000\n" },
})
