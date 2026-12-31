-- LX_NextGenNPCSplit: los botones del estado son del jugador que abrio la ventana (ver LXNN_Windows).
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Panel.lua", {
    -- El original arma la ficha entera, con todo su inventario, en cada cuadro y solo para saber si ella existe.
    { id = "boton", find = [[if not (link() and link().character and link().character()) then return end]],
      repl = "local lxHer = link() and link().npc and link().npc()\n    if not lxHer or lxHer:isDead() then return end" },
    { id = "ficha", find = [[link().character and link().character() or nil]], repl = [[link().character and LXNN.slow(500, "ficha", link().character) or nil]] },
    { id = "quien_revisa", find = [[LLMNPC_Down.examine(getPlayer())]], repl = [[LLMNPC_Down.examine(LLMNPC_Base.player())]] },
    { id = "revisar_mando",
      find = "note(LLMNPC_T(\"Come closer to check her wounds.\"))\n            end",
      repl = "note(LLMNPC_T(\"Come closer to check her wounds.\"))\n            else LXNN.leave(self) end" },
    { id = "cosas_mando",
      find = [[note(LLMNPC_T("Come closer to see her things.")) end]],
      repl = [[note(LLMNPC_T("Come closer to see her things.")) else LXNN.leave(self, true) end]] },
    -- La vista en vivo dibuja el mundo otra vez y el motor la da solo con una persona en la PC.
    { id = "vista_en_vivo", find = [[local gap, bh = 8, 38]], repl = "if #LXNN.people() > 1 then buttons[4] = nil end\n    local gap, bh = 8, 38" },
})
