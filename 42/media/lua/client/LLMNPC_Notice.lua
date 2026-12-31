-- LX_NextGenNPCSplit: el aviso dentro de la mitad de cada jugador (ver LXNN_Pad).
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Notice.lua", {
    { id = "ancho", group = "mitad", find = [[local sw = getCore():getScreenWidth()]], repl = [[local lxLeft, lxTop, sw, lxHigh = LXNN.viewport(LXNN.noticeFor or 0)]] },
    { id = "lugar", group = "mitad", find = [[local x = math.floor((sw - w) / 2)]], repl = [[local x = lxLeft + math.floor((sw - w) / 2)]] },
    { id = "alto", group = "mitad", find = [[local y = math.floor(getCore():getScreenHeight() * 0.12)]], repl = [[local y = lxTop + math.floor(lxHigh * 0.12)]] },
})
