-- LX_NextGenNPCSplit: la barra dentro de la mitad del jugador 1, el historial que no se congela y el chat con mando.
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Chat.lua", {
    { id = "reloj", group = "reloj", find = "\nEvents.OnTick.Add(onTick)\n", repl = [[

LXNN.task("botones del chat", 0, onTick, LXNN.onChange(function()
    return (talkDown() and 1 or 0) + (isMouseButtonDown(4) and 2 or 0)
end, 500, function() return VoiceInput ~= nil and VoiceInput.status() ~= "idle" end))
]] },
    { id = "reloj_letras", group = "reloj", find = [[Events.OnTick.Add(fontTick)]], repl = [[LXNN.task("letras", 250, fontTick)]] },
    { id = "botones", find = [[    local key, mouse = LLMNPC_Options.talkWith()
    if mouse then]], repl = [[    local with = LXNN.steady(2000, "boton de hablar", function() return { LLMNPC_Options.talkWith() } end)
    local key, mouse = with[1], with[2]
    if mouse then]] },
    { id = "mitad", count = 3, find = [[local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()]], repl = [[local sw, sh = LXNN.size(0)]] },
    { id = "mitad_ancho", find = [[local sw = getCore():getScreenWidth()]], repl = [[local sw = LXNN.size(0)]] },
    { id = "historial", find = [[local key = #history .. ":" ..]], repl = [[local key = LXNN.historyMark(history) .. ":" ..]] },
    -- La barra compacta (LXNN_Chat) usa estas partes del original.
    { id = "partes", group = "compacta", find = "function LLMNPC_Chat:drawWalkie(c)\n",
      repl = "LXNN.chatParts = { status = statusText, signal = signal, name = herName }\nfunction LLMNPC_Chat:drawWalkie(c)\n" },
    { id = "menu_vivo", find = [[local context = ISContextMenu.get(0, x, y)]], repl = "local context = LXNN.menuAt(x, y)\n    if not context then return end" },
    { id = "con_mando",
      find = "    if LLMNPC_Story and LLMNPC_Story.met and not LLMNPC_Story.met() then return nil end\n",
      repl = "    if LLMNPC_Story and LLMNPC_Story.met and not LLMNPC_Story.met() then return nil end\n    if LXNN.talkPad(quiet) then return nil end\n" },
    { id = "mouse", find = [[if open and not openWasDown then LLMNPC_Chat.toggle() end]], repl = [[if open and not openWasDown then LXNN.byKeyboard(LLMNPC_Chat.toggle) end]] },
    { id = "microfono", find = [[not LLMNPC_Chat.open(nil, true) then return end]], repl = [[not LXNN.byKeyboard(LLMNPC_Chat.open, nil, true) then return end]] },
})
