-- LX_NextGenNPCSplit: la marca que senala a Amy, una por jugador y dentro de su mitad (ver LXNN_Pad).
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Marker.lua", {
    { id = "de_quien", group = "mitad", find = [[local function spot(who)]], repl = [[local function spot(who, num)]] },
    { id = "x", group = "mitad", find = [[isoToScreenX(0, ]], repl = [[isoToScreenX(num, ]] },
    { id = "y", group = "mitad", find = [[isoToScreenY(0, ]], repl = [[isoToScreenY(num, ]] },
    { id = "zoom", group = "mitad", find = [[getZoom(0)]], repl = [[getZoom(num)]] },
    { id = "uso", group = "mitad", find = [[local x, y = spot(who)]], repl = [[local x, y = spot(who, self.lxNum or 0)]] },
    { id = "bordes", group = "mitad",
      find = "    local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()\n    local w, h = self.width, self.height\n"
          .. "    local off = x < 0 or x > sw or y < 0 or y > sh\n    x = math.max(EDGE + w / 2, math.min(sw - EDGE - w / 2, x))\n"
          .. "    y = math.max(EDGE + h / 2, math.min(sh - EDGE - h / 2, y))\n",
      repl = "    local left, top, sw, sh = LXNN.viewport(self.lxNum or 0)\n    local w, h = self.width, self.height\n"
          .. "    local off = x < left or x > left + sw or y < top or y > top + sh\n"
          .. "    x = math.max(left + EDGE + w / 2, math.min(left + sw - EDGE - w / 2, x))\n"
          .. "    y = math.max(top + EDGE + h / 2, math.min(top + sh - EDGE - h / 2, y))\n" },
})
