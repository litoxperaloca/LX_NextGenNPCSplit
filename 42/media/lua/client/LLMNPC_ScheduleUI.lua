-- LX_NextGenNPCSplit: la agenda entra en media pantalla.
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_ScheduleUI.lua", {
    { id = "ancho",
      find = "function UI.open()\n    local ui = UI.instance\n",
      repl = [[function UI.open()
    local ui = UI.instance
    if not ui then
        UI.lxFull = UI.lxFull or W
        W = math.min(UI.lxFull, (LXNN.size(LXNN.num())) - 8)
    end
]] },
    { id = "tarea_ancho", group = "tarea", find = [[local kw = longest + 48]],
      repl = [[local kw = math.min(longest + 48, W - PAD - x - 48 - TM:MeasureStringX(UIFont.Small, LLMNPC_T("Add")))]] },
    { id = "tarea_texto", group = "tarea", find = [[self:text(S.words(pick), x + 12,]], repl = [[self:text(fit(S.words(pick), kw - 40), x + 12,]] },
    { id = "pie", find = [[self:drawTextZoomed(line, PAD, 18 + FM + 8,]],
      repl = [[self:drawTextZoomed(fit(line, (W - PAD * 2 - BUTTON) / 0.85), PAD, 18 + FM + 8,]] },
})
