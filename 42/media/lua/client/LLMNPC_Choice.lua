-- LX_NextGenNPCSplit: la ventana de dialogo en la mitad de quien habla con ella, manejable con mando (ver LXNN_Pad).
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Choice.lua", {
    { id = "mitad", group = "mando",
      find = "    local w, h = getCore():getScreenWidth(), getCore():getScreenHeight()\n    local o = ISPanel:new(0, 0, w, h)\n",
      repl = "    local lxNum = LXNN.choicePlayer()\n    local lxX, lxY, w, h = LXNN.viewport(lxNum)\n    local o = ISPanel:new(lxX, lxY, w, h)\n    o.lxNum = lxNum\n" },
    { id = "botones", group = "mando",
      find = "function Panel:initialise()\n    ISPanel.initialise(self)\n",
      repl = "function Panel:initialise()\n    ISPanel.initialise(self)\n    LXNN.choicePad(self, Choice)\n" },
    { id = "elegida", needs = "mando",
      find = [[local over = inside(mx, my, o.x, o.y, o.w, o.h)]],
      repl = [[local over = LXNN.choiceOver(self, o, inside(mx, my, o.x, o.y, o.w, o.h))]] },
    { id = "nombre_puesto", needs = "mando", find = "    self:addChild(entry)\n    self.entry = entry\n", repl = "    self:addChild(entry)\n    self.entry = entry\n    LXNN.choiceName(self, entry)\n" },
    { id = "sin_teclado", needs = "mando",
      find = "                self.entry:setVisible(true)\n                self.entry:focus()\n",
      repl = "                self.entry:setVisible(true)\n                if not LXNN.hasPad(self.lxNum) then self.entry:focus() end\n" },
    { id = "quien_se_presenta", needs = "mando", find = "    self:removeEntry()\n    go(name)\n", repl = "    self:removeEntry()\n    LXNN.as(self.lxNum, go, name)\n" },
    { id = "quien_elige", needs = "mando", find = [[if o.pick then o.pick() end]], repl = [[if o.pick then LXNN.as(self.lxNum, o.pick) end]] },
    { id = "seguir_con", needs = "mando", find = [[local hint = LLMNPC_T("click to go on")]], repl = [[local hint = LXNN.goOnHint(self) or LLMNPC_T("click to go on")]] },
    { id = "contestar_con", needs = "mando", find = [[local label = LLMNPC_T("Tell her")]], repl = [[local label = LXNN.tellHint(self, LLMNPC_T("Tell her"))]] },
    { id = "soltar_mando", needs = "mando",
      find = "    p:removeFromUIManager()\n    Choice.instance = nil\n",
      repl = "    p:removeFromUIManager()\n    Choice.instance = nil\n    LXNN.choiceClosed(p)\n" },
})
