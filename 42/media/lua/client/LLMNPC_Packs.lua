-- LX_NextGenNPCSplit: la tarjeta del personaje no cambia durante la partida; el original relee las opciones del disco cada 2 s.
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Packs.lua", {
    { id = "tarjeta", find = [[if idAt and now - idAt < 2000 then return idNow end]], repl = [[if idAt and (now - idAt < 2000 or idNow and LXNN.playing) then return idNow end]] },
})
