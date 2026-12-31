-- LX_NextGenNPCSplit: las tareas de la casa corren solo mientras esta en eso.
require "LXNN_Core"

return LXNN.LoadPatched("media/lua/client/LLMNPC_Routine.lua", {
    { id = "reloj", find = "    Events.OnTick.Add(function()\n        ticks = ticks + 1\n        if ticks % 60 ~= 0 then return end\n",
      repl = "    LXNN.task(\"rutina\", 1000, function()\n        if not R.isActive() then return end\n" },
})
