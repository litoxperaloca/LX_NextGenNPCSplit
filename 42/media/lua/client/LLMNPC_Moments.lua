-- LX_NextGenNPCSplit: los fundidos y acercamientos de una escena, solo en la mitad de quien la vive.
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Moments.lua", {
    { id = "reloj", find = [[Events.OnTick.Add(function() pcall(M.tick) end)]],
      repl = [[LXNN.task("escenas", 0, function() M.tick() end, function() return M.near ~= nil or M.hugUntil ~= nil or M.pulling ~= nil end)]] },
    { id = "fundido",
      find = [[M.Fade:new(0, 0, getCore():getScreenWidth(), getCore():getScreenHeight())]],
      repl = [[M.Fade:new(LXNN.viewport(LXNN.sceneNum()))]] },
    { id = "zoom", count = "*", find = [[getZoom(0)]], repl = [[getZoom(LXNN.sceneNum())]] },
    { id = "acercar", find = [[doZoomScroll(0, -1)]], repl = [[doZoomScroll(LXNN.sceneNum(), -1)]] },
    { id = "alejar", find = [[doZoomScroll(0, 1)]], repl = [[doZoomScroll(LXNN.sceneNum(), 1)]] },
})
