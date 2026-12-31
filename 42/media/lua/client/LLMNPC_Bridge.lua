-- LX_NextGenNPCSplit: varios jugadores en lo que Amy ve, oye y obedece, y el estado por reloj (ver LXNN_Core).
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Bridge.lua", {
    -- ---- lo que ve y lo que oye
    { id = "personas",
      find = [[out[#out + 1] = "things=" .. npc:surroundings(player)]],
      repl = [[out[#out + 1] = "things=" .. npc:surroundings(player) .. LXNN.peopleState(npc)]] },
    { id = "firma",
      find = [[chatNumber .. " " .. toHex(text) .. (cue and]],
      repl = [[chatNumber .. " " .. toHex(LXNN.signed(text)) .. (cue and]] },
    { id = "historial_quien",
      find = [[local entry = { who = who, text = text,]],
      repl = [[local entry = { who = who, text = LXNN.historyText(who, text),]] },
    { id = "intercambio_quien",
      find = [[exchanges[#exchanges + 1] = { exchangeCount, text }]],
      repl = [[exchanges[#exchanges + 1] = { exchangeCount, LXNN.named(text) }]] },
    { id = "nombre_de_cada_uno",
      find = [[if record.calledName and record.calledName ~= "" then return record.calledName end]],
      repl = [[local lxName = LXNN.calledName(record, player)
    if lxName and lxName ~= "" then return lxName end]] },
    { id = "vendaje_quien",
      find = [[if self.doIt and result ~= false then]],
      repl = [[if self.doIt and result ~= false and self.otherPlayer == npc and LXNN.otherNum(self.character) then
            LXNN.as(self.character:getPlayerNum(), noteExchange, "the player bandaged you")
        elseif self.doIt and result ~= false then]] },
    { id = "derribo_cerca", find = [[LLMNPC_Down.tick(player)]], repl = [[LLMNPC_Down.tick(LXNN.nearest(npc) or player)]] },
    { id = "despertar_cerca", find = [[LLMNPC_Down.cameTo(player)]], repl = [[LLMNPC_Down.cameTo(LXNN.nearest(npc) or player)]] },
    { id = "descanso_cerca", find = [[LLMNPC_Down.restAsk(player)]], repl = [[LLMNPC_Down.restAsk(LXNN.nearest(npc) or player)]] },

    -- ---- lo que hace
    { id = "seguir",
      find = [[function commands.follow() local me = LLMNPC_Base.player(); if me and not staysPut() then npc:followCharacter(me) end end]],
      repl = [[function commands.follow(words) if not staysPut() then LXNN.follow(npc, words) end end]] },
    { id = "curar",
      find = [[npc:treat(words[1] == "player" and LLMNPC_Base.player() or npc)]],
      repl = [[npc:treat(LXNN.who(words[1]) or npc)]] },
    { id = "dar",
      find = "function commands.give(words)\n",
      repl = "function commands.give(words)\n    if LXNN.handing(words, npc) then return end\n" },
    { id = "tomar",
      find = [[function commands.take(words) npc:take(]],
      repl = [[function commands.take(words) LXNN.handing(words, npc) npc:take(]] },
    { id = "orden", find = [[local ok, err = pcall(handler, words)]], repl = "LXNN.ordered(name)\n    local ok, err = pcall(handler, words)" },
    { id = "platos_resultado", group = "platos",
      find = [["result=" .. npc:result()]], repl = [["result=" .. (LXNN.Serve and LXNN.Serve.result() or npc:result())]] },
    { id = "platos_informe", group = "platos",
      find = [["job=" .. npc:jobReport()]], repl = [["job=" .. (LXNN.Serve and LXNN.Serve.report() or npc:jobReport())]] },

    -- ---- menus y ventanas, para el jugador que las abre
    { id = "menu_mundo", group = "menu_mundo",
      find = [[if test or not npc or npc:isDead() or playerNum ~= 0 then return end]],
      repl = [[if test or not npc or npc:isDead() then return end]] },
    { id = "menu_mundo_evento", group = "menu_mundo",
      find = [[Events.OnFillWorldObjectContextMenu.Add(onWorldMenu)]],
      repl = [[Events.OnFillWorldObjectContextMenu.Add(LXNN.menuOf(onWorldMenu))]] },
    { id = "menu_inventario", group = "menu_inventario",
      find = [[if not npc or npc:isDead() or playerNum ~= 0 then return end]],
      repl = [[if not npc or npc:isDead() then return end]] },
    { id = "menu_inventario_evento", group = "menu_inventario",
      find = [[Events.OnFillInventoryObjectContextMenu.Add(onInventoryMenu)]],
      repl = [[Events.OnFillInventoryObjectContextMenu.Add(LXNN.menuOf(onInventoryMenu))]] },
    { id = "sus_cosas", find = [[local page = getPlayerLoot(0)]], repl = [[local page = getPlayerLoot(LXNN.num())]] },
    { id = "ventanas_mouse",
      find = "LLMNPC_ChatMenu.add(\"windows\", function(context)\n    if not LLMNPC_Story.recruited() then return end",
      repl = "LLMNPC_ChatMenu.add(\"windows\", function(context)\n    if not LLMNPC_Story.recruited() or LXNN.hasPad(LXNN.num()) then return end" },
    { id = "tecla", find = [[        LLMNPC_Chat.toggle()]], repl = [[        LXNN.byKeyboard(LLMNPC_Chat.toggle)]] },
    { id = "apuntar",
      find = [[LLMNPC_Link.aiming = function() return aim ~= nil end]],
      repl = "LLMNPC_Link.aiming = function() return aim ~= nil end\n"
          .. [[LXNN.point = { at = pointAt, things = thingsOn, name = nameOf, set = function(cue) pointing = cue end }]] },

    -- ---- ritmo
    { id = "estado_reloj", find = [[if ticks % STATE_TICKS == 0 then]], repl = "LXNN.watchHanding(npc)\n    if LXNN.stateDue(npc) then" },
    { id = "estado_al_hablar", find = [[BrainLink.addChat(chatLines[#chatLines])]], repl = "BrainLink.addChat(chatLines[#chatLines])\n        LXNN.wantState()" },
})
