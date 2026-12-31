-- LX_NextGenNPCSplit: si lleva reloj se busca en sus cosas cada 10 s y no cada segundo.
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Schedule.lua", {
    { id = "reloj_pulsera", find = [[if now - watchSeen.at < 1000 then return watchSeen.has end]], repl = [[if now - watchSeen.at < 10000 then return watchSeen.has end]] },
})
