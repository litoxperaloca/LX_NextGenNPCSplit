-- LX_NextGenNPCSplit: solo corre mientras hay una frase a medio mostrar.
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Bubble.lua", {
    { id = "reloj", find = [[Events.OnTick.Add(function() pcall(B.show) end)]], repl = [[LXNN.task("globo", 100, function() B.show() end, function() return B.text ~= nil end)]] },
})
