-- LX_NextGenNPCSplit: el comienzo es con el jugador que se acerque, y la muerte de uno no es la de todos.
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Story.lua", {
    { id = "con_quien", find = "function Story.him()\n    return LLMNPC_Base.player()", repl = "function Story.him()\n    return LXNN.storyPlayer(her(), L.saved())" },
    { id = "muere_uno",
      find = [[if character == her() or not instanceof(character, "IsoPlayer") then return end]],
      repl = [[if character == her() or not instanceof(character, "IsoPlayer") then return end
    if LXNN.otherAlive(character) then LXNN.playerDied(character, her()) return end]] },
    { id = "vuelve_uno",
      find = "    if not Story.recruited() then return end\n    local spot = BrainLink",
      repl = "    if not Story.recruited() then return end\n"
          .. "    if her() and LXNN.otherAlive(player) then record.calledName, record.greet = nil, true return end\n    local spot = BrainLink" },
    { id = "nombre", find = "    record.calledName = name\n", repl = "    LXNN.callHim(record, name)\n" },
    { id = "aviso_teclas",
      find = [[local keys = LLMNPC_Chat and LLMNPC_Chat.openKeys and LLMNPC_Chat.openKeys() or {}]],
      repl = [[local keys = LXNN.talkKeys() or LLMNPC_Chat and LLMNPC_Chat.openKeys and LLMNPC_Chat.openKeys() or {}]] },
    { id = "aviso_menu", find = [[LLMNPC_T("{{Right-click}} her for her status."),]], repl = [[LXNN.statusHint() or LLMNPC_T("{{Right-click}} her for her status."),]] },
})
