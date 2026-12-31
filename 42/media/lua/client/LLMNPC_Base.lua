-- LX_NextGenNPCSplit: "el jugador" es quien corresponda en cada momento (ver LXNN_Core).
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Base.lua", {
    { id = "player",
      find = "    local p = getSpecificPlayer(0)\n    if p and not p:isNpc() then return p end\n    return nil\n",
      repl = "    return LXNN.player()\n" },
})
