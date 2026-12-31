# LX NextGen NPC Split-Screen + Gamepad

Parche de [NextGen NPC Framework](https://steamcommunity.com/sharedfiles/filedetails/?id=3863417760) para dos jugadores en la misma PC con mando. Necesita ese mod, un personaje (Amy) y ZombieBuddy, y va después de ellos.

## Cómo está hecho

- `42/media/lua/client/LLMNPC_*.lua`: parches de texto sobre los archivos instalados del original (cargador común `LXNN_Patch`).
- `LXNN_Core.lua`: quién es "el jugador" en cada momento. P1 es el primero vivo; los demás van en el estado como personas `pl1`, `pl2`.
- `LXNN_Pad.lua`: rueda de gestos, teclado en pantalla, ventana de diálogo con mando.
- `LXNN_Serve.lua`: la ronda de platos.
- `LXNN_Windows.lua`: estado, equipo, agenda, hogar y construcción con mando. Usa la lista de botones que el original arma en cada cuadro (`panel.hits`).
- `java-src`: `LxBrain` le enseña al cerebro a tratar con P2 y P3; `PersonSwap` cambia el jugador 1 fijo del cuerpo por `LXAmy.players()`; `Slow` recuerda las búsquedas pesadas.

## Compilar y probar

Desde `_claude_work`:

    . scripts/env.sh; . scripts/nextgen_env.sh
    bash scripts/build_javamod.sh LX_NextGenNPCSplit
    bash scripts/test_nextgen_split.sh
    AMY_REAL=http://127.0.0.1:8798/v1 bash scripts/test_nextgen_split.sh    # además le pregunta al modelo real

## Límites

- Con cuatro jugadores locales no funciona: el cuerpo de Amy usa el cuarto lugar.
- Vestirla arrastrando ropa propia, mover un horario ya anotado y mostrar u ocultar el hogar en el mapa siguen siendo solo con mouse.
- La vista en vivo funciona solo con una persona en la PC.
- Con «esta es mi casa», Amy toma la casa donde está el jugador 1.
