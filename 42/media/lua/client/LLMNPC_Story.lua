-- LX_NextGenNPCSplit: el comienzo es con el jugador que se acerque, y la muerte de uno no es la de todos.
require "LXNN_Core"
require "LXNN_Join"
require "LXNN_Start"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Story.lua", {
    { id = "con_quien", find = "function Story.him()\n    return LLMNPC_Base.player()", repl = "function Story.him()\n    return LXNN.storyPlayer(her(), L.saved())" },
    { id = "al_lado", find = [[if o.gap >= Story.NOT_BY_TILES and ok and not been then]],
      repl = [[if (o.gap >= Story.NOT_BY_TILES or LXNN.nextDoor(site, px, py)) and ok and not been then]] },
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
    { id = "gesto_de", find = "function Story.gesture(kind)\n    local player = Story.him()\n",
      repl = "function Story.gesture(kind, lxWho)\n    local player = lxWho or Story.him()\n" },
    { id = "gestos", find = [[if self.character == Story.him() and emote ~= "shout" then pcall(Story.gesture, emote) end]],
      repl = [[if emote ~= "shout" then pcall(Story.gesture, emote, self.character) end]] },
    -- ---- se une sola (ver LXNN_Join)
    { id = "se_une", group = "se_une",
      find = "local function trappedTick(record, player)\n    local p = record.phase or \"trapped\"\n",
      repl = "local function trappedTick(record, player)\n    local p = record.phase or \"trapped\"\n"
          .. "    if LXNN.joinsAlone(p, her(), player) then LXNN.joinNow(record, p, her(), player) return end\n" },
    { id = "protegida", group = "se_une",
      find = [[if her() and her():noDown() then her():setNoDown(false) end]],
      repl = [[if her() then LXNN.afterRescue(record, her(), player, eventAlive) end]] },
})
