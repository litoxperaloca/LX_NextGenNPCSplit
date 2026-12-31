-- LX_NextGenNPCSplit: el equipo entra en media pantalla. Si no alcanza el ancho, sin la figura de Amy.
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Equip.lua", {
    { id = "puesto", find = "    local parts = collect(body)\n    local fits", repl = "    local parts = LXNN.slow(400, \"puesto\", collect, body)\n    local fits" },
    { id = "le_entra", find = "    local fits = fitting(body)\n    -- The parts", repl = "    local fits = LXNN.slow(400, \"le entra\", fitting, body)\n    -- The parts" },
    { id = "medidas", group = "medidas",
      find = "local ROW = math.max(46, FS * 2 + 12)\n",
      repl = "local ROW = math.max(46, FS * 2 + 12)\nlocal lxFigure, lxLayer, lxRow = FIG_W, LAYER_W, ROW\n" },
    { id = "abrir", group = "medidas",
      find = "function LLMNPC_Equip.open()\n    local panel = LLMNPC_Equip.instance\n",
      repl = [[function LLMNPC_Equip.open()
    local panel = LLMNPC_Equip.instance
    if not panel then
        local wide, tall = LXNN.size(LXNN.num())
        FIG_W = math.min(lxFigure, wide - 8 - PAD * 2 - 24 - LIST_W - lxLayer)
        if FIG_W < 120 then FIG_W = -12 end
        LAYER_W = math.min(lxLayer, wide - 8 - PAD * 2 - 24 - LIST_W - FIG_W)
        W = PAD * 2 + 24 + LIST_W + FIG_W + LAYER_W
        ROW = math.max(FS * 2 + 8, math.min(lxRow, math.floor((tall - 8 - TOP - 56) / #PARTS) - 4))
    end
]] },
    { id = "figura_nueva", group = "medidas", find = [[ISUI3DModel:new(x, y, w, h)]], repl = [[ISUI3DModel:new(x, y, math.max(1, w), h)]] },
    { id = "figura_visible", group = "medidas", find = [[figure:setVisible(body ~= nil)]], repl = [[figure:setVisible(body ~= nil and FIG_W > 0)]] },
    { id = "figura_fondo", group = "medidas", find = [[self:box("round12", fx, fy, fw, fh, c.area)]],
      repl = [[if fw > 0 then self:box("round12", fx, fy, fw, fh, c.area) end]] },
})
