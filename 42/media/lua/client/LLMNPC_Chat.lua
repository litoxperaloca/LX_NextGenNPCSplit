-- LX_NextGenNPCSplit: la barra dentro de la mitad del jugador 1, el historial que no se congela y el chat con mando.
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Chat.lua", {
    { id = "mitad", count = 3, find = [[local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()]], repl = [[local sw, sh = LXNN.size(0)]] },
    { id = "mitad_ancho", find = [[local sw = getCore():getScreenWidth()]], repl = [[local sw = LXNN.size(0)]] },
    { id = "historial", find = [[local key = #history .. ":" ..]], repl = [[local key = LXNN.historyMark(history) .. ":" ..]] },
    { id = "con_mando",
      find = "    if LLMNPC_Story and LLMNPC_Story.met and not LLMNPC_Story.met() then return nil end\n",
      repl = "    if LLMNPC_Story and LLMNPC_Story.met and not LLMNPC_Story.met() then return nil end\n    if LXNN.talkPad(quiet) then return nil end\n" },
    { id = "mouse", find = [[if open and not openWasDown then LLMNPC_Chat.toggle() end]], repl = [[if open and not openWasDown then LXNN.byKeyboard(LLMNPC_Chat.toggle) end]] },
    { id = "microfono", find = [[not LLMNPC_Chat.open(nil, true) then return end]], repl = [[not LXNN.byKeyboard(LLMNPC_Chat.open, nil, true) then return end]] },
})
