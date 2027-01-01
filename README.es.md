<p align="center"><a href="https://github.com/litoxperaloca/LX_NextGenNPCSplit"><img src=".github/img/portada.es.jpg" alt="NextGen NPC Split. Amy cocina para los dos." width="100%"></a></p>

<p align="center">
  <a href="https://github.com/litoxperaloca/LX_NextGenNPCSplit/archive/refs/heads/main.zip"><img src=".github/img/b-zip.es.svg" alt="Descargar ZIP"></a>
  <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3863417760"><img src=".github/img/b-orig.es.svg" alt="Mod original"></a>
  <a href="#mods"><img src=".github/img/b-todos.es.svg" alt="Todos los mods LX"></a>
</p>

<div align="center">

[English](README.md) · **Español** · [Русский](README.ru.md)

`Project Zomboid B42.21+` · `CC0` · [Novedades](CHANGELOG.md)

</div>

# LX NextGen NPC Split-Screen + Gamepad

[NextGen NPC](https://steamcommunity.com/sharedfiles/filedetails/?id=3863417760) te da una compañera manejada por un modelo de lenguaje. Está hecho para una persona con mouse: el jugador 2 no existe para ella, y con mando no se la puede ni reclutar. Este mod arregla las dos cosas y la hace más liviana para PCs modestas.

<table>
  <tr>
    <td width="33%" valign="top">Cualquiera le habla, la manda a cubrir al otro o a curarlo.</td>
    <td width="33%" valign="top">Órdenes y charla desde la rueda de gestos, cada uno en su mitad.</td>
    <td width="33%" valign="top">No abandona al jugador 1 cuando muere el 2.</td>
  </tr>
</table>

> [!NOTE]
> **Primera versión.** Probada con el motor de Lua del juego, el código real de NextGen NPC y dos mandos simulados, fuera del juego. Si algo se ve mal en una partida, abrí un issue.

<h3><img src=".github/img/t-hace.es.svg" alt="Qué hace" width="100%"></h3>

### Para los dos

- **Sabe que son dos.** Cualquiera le habla, la manda a acompañar y cubrir al otro, a llevarle algo, a curar o a que la curen. Cuando cocina, le sirve un plato a cada uno de los que están en el edificio o cerca.
- **«Esta es mi casa» vale para cualquiera de los dos.** Toma la casa, el cuarto y el patio de quien lo dijo.
- **No abandona al jugador 1 cuando muere el 2.**
- **La mitad del jugador 2 queda limpia.** Juntos, lo que dice sale solo para el jugador 1. Separados, cada uno ve lo suyo.
- **Cada uno en su mitad.** Las ventanas, los avisos y los diálogos se abren del lado de quien los pidió. Todo entra en media pantalla de 1280 × 720.

### Amy

- **Una rueda propia.** Órdenes, dónde está, mensajes rápidos, hablarle, salud, pelea y sus ventanas. Con teclado la abre la coma; con mando está en su nombre, en la rueda de gestos (cruceta abajo), con el teclado en pantalla para hablarle.
- **En el piso no está muerta.** Cae con 5 de salud y de ahí no baja. Con vendas, medicinas y descanso se levanta al llegar a 10, y se la puede cargar (al hombro con el mod [Yo Te Llevo](https://steamcommunity.com/sharedfiles/filedetails/?id=3862112484), a la rastra sin él).
- **«Llevanos a la comisaría».** Va adelante por las calles hasta el lugar más cercano de once tipos, y espera si se quedan atrás. En un vehículo marca el camino con una flecha.

### Más liviana

- **Mucho más liviana.** Cada tarea corre solo cuando hace falta. Su Lua pasó de 0,6–1,7 ms a 0,1 ms por cuadro, y desapareció un tirón de 50 ms al caminar al aire libre (i5-4440, medido fuera del juego).
- **Los otros mods dejan de correr para ella en cada cuadro.** Para el juego es un jugador más. Gunworks sigue corriendo mientras tiene un arma de fuego en la mano.
- **No se redistribuye nada de NextGen NPC.** Sus archivos se leen de tu copia instalada y se parchean en memoria. Si una actualización cambia un fragmento, ese parche se omite y se avisa en pantalla.

<h3><img src=".github/img/t-instalar.es.svg" alt="Instalación" width="100%"></h3>

**Necesita:** [ZombieBuddy](https://steamcommunity.com/sharedfiles/filedetails/?id=3619862853), [NextGen NPC Framework](https://steamcommunity.com/sharedfiles/filedetails/?id=3863417760), [NextGen NPC - Amy](https://steamcommunity.com/sharedfiles/filedetails/?id=3863419240) u otro personaje.

1. **Bajá el ZIP.** Todavía no está en Steam: [descargalo de acá](https://github.com/litoxperaloca/LX_NextGenNPCSplit/archive/refs/heads/main.zip), descomprimilo y copiá la carpeta a tus mods, como se explica más abajo. En Steam, suscribite a [ZombieBuddy](https://steamcommunity.com/sharedfiles/filedetails/?id=3619862853), [NextGen NPC Framework](https://steamcommunity.com/sharedfiles/filedetails/?id=3863417760) y [NextGen NPC - Amy](https://steamcommunity.com/sharedfiles/filedetails/?id=3863419240).
2. **Poné el LX abajo.** En **Mods**, en el menú principal, activá todos y dejá este después de ZombieBuddy, NextGen NPC Framework y NextGen NPC - Amy. El `mod.info` ya lo declara. Con activarlo una vez alcanza para todos los jugadores. Las partidas guardadas tienen su propia lista: cambiala también ahí.
3. **Decile que sí a ZombieBuddy.** La primera vez pregunta si puede cargar la parte en Java de este mod. Es normal: hasta que no lo aprobás, no carga nada.

El modelo de lenguaje es el que pongas en las opciones del propio NextGen NPC.

<details>
<summary><b>Instalar a mano</b></summary>

1. Descargá [el ZIP](https://github.com/litoxperaloca/LX_NextGenNPCSplit/archive/refs/heads/main.zip) y descomprimilo.
2. Cambiale el nombre a la carpeta `LX_NextGenNPCSplit-main` por `LX_NextGenNPCSplit` y copiala a tu carpeta de mods:
   - Windows: `C:\Users\<vos>\Zomboid\mods\`
   - Linux: `~/Zomboid/mods/`
   - macOS: `~/Library/Application Support/Zomboid/mods/`
3. Tiene que quedar `...\Zomboid\mods\LX_NextGenNPCSplit\42\mod.info`. Abrí el juego, entrá a **Mods** y activalo.

</details>

<h3><img src=".github/img/t-opciones.es.svg" alt="Opciones" width="100%"></h3>

Menú principal > Opciones > Mods > **LX NextGen NPC**

- **Se une sin preguntar**, prendido de fábrica: espera adentro de su casa, deja la puerta sin llave cuando cayeron unos zombis y se une a quien entra. Apagado, sale a pelear y pregunta tu nombre y si puede ir con vos cuando murieron todos los zombis de su casa, como en el original.
- **Empezar al lado de Amy**: en la lista de lugares para empezar aparece «Brandenburg, al lado de Amy», en una partida nueva o al volver con otro personaje. Cuando ya viaja con ustedes, un personaje nuevo también puede empezar «Junto a Amy».
- **Quién la ve en pantalla**: juntos solo el jugador 1 (de fábrica), siempre los dos, o siempre solo el jugador 1.
- **Cuando alguien muere y vuelve**: Amy sigue con ustedes, y el personaje nuevo es una persona amiga de quien murió (de fábrica), con un walkie-talkie en su canal. O la misma persona con otra cara, como en el original.
- **Tecla de su rueda**: la coma, de fábrica. La tecla de chat del original (G) queda apagada salvo que marques su opción, porque choca con otros mods.
- **Cae con 5 de salud y se levanta con 10**, prendido de fábrica. Apagado: las reglas del original.
- **Su pistola**: recibe una pistola, dos cargadores y una caja de balas, con puntería 3 y recarga 3. La saca sola en apuros (de fábrica), solo si se lo piden, o no lleva.
- **Mensajes rápidos para Amy**: 62 frases ya escritas, por tema (ayuda, el otro jugador, la base, equipo, comida, salud, vehículo y nafta, su pasado, lo que quiere ella). Están en su rueda, en el menú de su chat y con clic derecho.
- **Amy tiene deseos propios**, prendido de fábrica: una cosa por vez que quiere para ella, sacada de su historia. La comenta, la busca cuando está tranquilo y confía más en ustedes cuando se cumple.
- **Chat compacto**, de fábrica en pantalla partida: una franja angosta que muestra solo lo que se está diciendo y desaparece sola. Se abre desde su rueda para escribir; el historial, los ajustes y las órdenes rápidas están en su menú.
- **Modo liviano**, apagado de fábrica: para PCs con poca memoria. No mantiene cargado su propio pedazo de mapa, no se carga el modelo de significado (90 MB menos) y mira alrededor la mitad de seguido. Vale desde la próxima vez que cargues una partida.
- **Los otros mods no corren para ella en cada cuadro**, prendido de fábrica.
- **Mods que igual corren para ella**: ids separados por comas, para un mod que tenga que actuar sobre ella en cada cuadro.

### Límites conocidos

- Con cuatro jugadores locales no funciona: su cuerpo usa el cuarto lugar.
- Vestirla arrastrando ropa tuya, mover un horario ya anotado y ocultar el hogar en el mapa siguen siendo solo con mouse.
- La vista en vivo necesita que haya una sola persona en la PC.
- Cargada, no se la puede subir a un vehículo.
- El plan, mirar la pantalla y revisar las mochilas necesitan un servidor local compatible con OpenAI que conteste a los nombres de modelo `bueno` y `profundo`. Nunca salen a un servidor de internet.

<a name="mods"></a>

<h3><img src=".github/img/t-suite.es.svg" alt="Más mods para dos" width="100%"></h3>

**Los mods preguntan por «el jugador». Siempre contesta el 1.** La pantalla dividida es la modalidad con más bugs de la B42 estable, y los mods que valen la pena están pensados para un jugador o para online. Con mando es peor: el apuntado nuevo ni siquiera deja dispararle a un zombi en el suelo. Los mods LX cierran esa brecha. Cada uno funciona por separado: instalá solo los que precises.

<p align="center">
<a href="https://github.com/litoxperaloca/LX_SplitAim"><img src=".github/img/m-split-aim.jpg" alt="Split Aim. Volvé a pegarle al que está en el piso." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_BanditsSplit"><img src=".github/img/m-bandits-split.jpg" alt="Bandits Split. Los bandidos ya saben que son dos." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_Extraction_mode_Splitscreen_gamepad"><img src=".github/img/m-extraction.jpg" alt="Extraction Mode. Entren los dos. Salgan los dos." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_TaxiDriver"><img src=".github/img/m-taxi-driver.jpg" alt="Taxi Driver. Pedí un taxi en pleno apocalipsis." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_JUAN_DE_LOS_MUERTOS"><img src=".github/img/m-juan-de-los-muertos.jpg" alt="Juan de los Muertos. Matamos a sus seres queridos. ¿En qué le puedo servir?" width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_ALifeSplit"><img src=".github/img/m-a-life-split.jpg" alt="A-Life Split. Los NPC ven a los dos. Y actúan en consecuencia." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_CoopFixes"><img src=".github/img/m-coop-fixes.jpg" alt="Co-op Fixes. El parche que hay que poner primero." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_HeliPackSplit"><img src=".github/img/m-heli-pack.jpg" alt="Heli Pack Split. El jugador 2 también vuela." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_JOYRIDE"><img src=".github/img/m-joyride.jpg" alt="Joyride Split. Uno maneja. El otro dispara desde el techo." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand"><img src=".github/img/m-companion-command.jpg" alt="Companion Command. Una cuadrilla para cada uno." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_CONTEXTMENU_BUILDING"><img src=".github/img/m-quick-build.jpg" alt="Quick Build. Construí sin abrir la ventana gigante." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_WELCOME_PACKAGE"><img src=".github/img/m-starter-kit.jpg" alt="Starter Kit. Escopeta, machete y mochila desde el minuto uno." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_SKILLS_IMPROVE"><img src=".github/img/m-skills-boost.jpg" alt="Skills Boost. Arrancá peleando, no subiendo niveles." width="15%"></a>
<img src=".github/img/m-nextgen-npc-aca.jpg" alt="NextGen NPC Split. Amy cocina para los dos." width="15%">
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_Living_NPC"><img src=".github/img/m-living-npc.jpg" alt="Living NPC Split. Dos familias. Una pantalla." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_ReviveFriend"><img src=".github/img/m-revive-friend.jpg" alt="Revive Friend Split. Un botón para levantar a tu amigo." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_YoTeLlevo"><img src=".github/img/m-yo-te-llevo.jpg" alt="Yo Te Llevo Split. Herido en la pierna, al hombro del otro." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_LAST_HOSPITAL"><img src=".github/img/m-last-hospital.jpg" alt="Last Hospital Split. La misma historia, contada a los dos." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_Stay-With-Me"><img src=".github/img/m-stay-with-me.jpg" alt="Stay With Me Split. Ella se queda con los dos." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_GirlfriendMod"><img src=".github/img/m-girlfriend.jpg" alt="Girlfriend Mod Split. Una pareja para cada uno." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_TheodoreSplit"><img src=".github/img/m-theodore.jpg" alt="Theodore Split. Tu hijo por fin los ve a los dos." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_NPCBasesSplit"><img src=".github/img/m-npc-bases.jpg" alt="NPC Bases Split. El mapa se sigue poblando mientras viajan." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_HydeCoSplit"><img src=".github/img/m-underground.jpg" alt="Knox Underground Split. Bajen los dos. Cada uno con su máscara." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_TEXTURE_OPTIMIZER"><img src=".github/img/m-texture-optimizer.jpg" alt="Texture Optimizer. Aparece un auto y la pantalla no se congela." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_GunworksSplit"><img src=".github/img/m-gunworks.jpg" alt="Gunworks Split. La granada cae donde apuntás." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_LifestyleSplit"><img src=".github/img/m-lifestyle.jpg" alt="Lifestyle Split. Bailen juntos. El mundo ya se terminó." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_RasBodySplit"><img src=".github/img/m-ras-body.jpg" alt="ra’s Body Split. El jugador 2 vuelve tal como lo dejaste." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_BanditsVehiclesExp"><img src=".github/img/m-bandits-vehicles.jpg" alt="Bandits Vehicles Split. Vienen en auto. Y ahora van por los dos." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_BetterPerformanceOnLowPCs"><img src=".github/img/m-low-pc.jpg" alt="Better Performance. Que la pila de muertos no te frene el juego." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_PERFORMANCE"><img src=".github/img/m-split-performance.jpg" alt="Split-Screen Performance. El juego pinta todo dos veces. Este mod lo reparte." width="15%"></a>
</p>

<details>
<summary><b>Qué hace cada uno</b></summary>

- [LX Split Aim](https://github.com/litoxperaloca/LX_SplitAim). Volvé a pegarle al que está en el piso.
- [LX Bandits Split-Screen Fix](https://github.com/litoxperaloca/LX_BanditsSplit). Los bandidos ya saben que son dos.
- [LX Extraction Mode Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_Extraction_mode_Splitscreen_gamepad). Entren los dos. Salgan los dos.
- [LX Taxi Driver](https://github.com/litoxperaloca/LX_TaxiDriver). Pedí un taxi en pleno apocalipsis.
- [LX Juan de los Muertos](https://github.com/litoxperaloca/LX_JUAN_DE_LOS_MUERTOS). Matamos a sus seres queridos. ¿En qué le puedo servir?
- [LX A-Life Split-Screen Fix](https://github.com/litoxperaloca/LX_ALifeSplit). Los NPC ven a los dos. Y actúan en consecuencia.
- [LX Coop Fixes](https://github.com/litoxperaloca/LX_CoopFixes). El parche que hay que poner primero.
- [LX Heli Pack Split-Screen Fix](https://github.com/litoxperaloca/LX_HeliPackSplit). El jugador 2 también vuela.
- [LX Joyride Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_JOYRIDE). Uno maneja. El otro dispara desde el techo.
- [LX Companion Command Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand). Una cuadrilla para cada uno.
- [LX Split-Screen Quick Build](https://github.com/litoxperaloca/LX_SPLITSCREEN_CONTEXTMENU_BUILDING). Construí sin abrir la ventana gigante.
- [LX Split-Screen Welcome Package](https://github.com/litoxperaloca/LX_SPLITSCREEN_WELCOME_PACKAGE). Escopeta, machete y mochila desde el minuto uno.
- [LX Split-Screen Skills Boost](https://github.com/litoxperaloca/LX_SPLITSCREEN_SKILLS_IMPROVE). Arrancá peleando, no subiendo niveles.
- [LX Living NPC Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_Living_NPC). Dos familias. Una pantalla.
- [LX Revive Friend Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_ReviveFriend). Un botón para levantar a tu amigo.
- [LX Yo Te Llevo Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_YoTeLlevo). Herido en la pierna, al hombro del otro.
- [LX Last Hospital Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_LAST_HOSPITAL). La misma historia, contada a los dos.
- [LX Stay With Me Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_Stay-With-Me). Ella se queda con los dos.
- [LX Girlfriend Mod Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_GirlfriendMod). Una pareja para cada uno.
- [LX Theodore Split-Screen Fix](https://github.com/litoxperaloca/LX_TheodoreSplit). Tu hijo por fin los ve a los dos.
- [LX NPC Bases Split-Screen Fix](https://github.com/litoxperaloca/LX_NPCBasesSplit). El mapa se sigue poblando mientras viajan.
- [LX HydeCo Underground Split-Screen Fix](https://github.com/litoxperaloca/LX_HydeCoSplit). Bajen los dos. Cada uno con su máscara.
- [LX Split-Screen Texture Optimizer](https://github.com/litoxperaloca/LX_SPLITSCREEN_TEXTURE_OPTIMIZER). Aparece un auto y la pantalla no se congela.
- [LX Gunworks Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_GunworksSplit). La granada cae donde apuntás.
- [LX Lifestyle Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_LifestyleSplit). Bailen juntos. El mundo ya se terminó.
- [LX ra's Body Mod Split-Screen Fix](https://github.com/litoxperaloca/LX_RasBodySplit). El jugador 2 vuelve tal como lo dejaste.
- [LX Bandits Vehicles Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_BanditsVehiclesExp). Vienen en auto. Y ahora van por los dos.
- [LX Better Performance on Low PCs](https://github.com/litoxperaloca/LX_BetterPerformanceOnLowPCs). Que la pila de muertos no te frene el juego.
- [LX Split-Screen Performance](https://github.com/litoxperaloca/LX_SPLITSCREEN_PERFORMANCE). El juego pinta todo dos veces. Este mod lo reparte.

</details>

¿Encontraste un error? [Contalo acá](https://github.com/litoxperaloca/LX_NextGenNPCSplit/issues) y sumá el final de tu archivo `console.txt`.

Si estos mods te arreglaron el coop, podés invitarme un café.

<a href="https://ko-fi.com/T2O829VMQJ"><img src=".github/img/b-cafe.es.svg" alt="Invitame un café"></a>

### Licencia

**CC0 1.0 Universal**, dominio público. Hacé lo que quieras: copialo, modificalo, metelo en un modpack, publicalo, vendelo. No hace falta permiso ni crédito (aunque siempre se agradece). Ver [`LICENSE`](LICENSE).

<details>
<summary><b>Cómo está hecho</b></summary>

- `42/media/lua/client/LLMNPC_*.lua`: parches de texto sobre los archivos instalados del original (cargador común `LXNN_Patch`).
- `LXNN_Core.lua`: quién es «el jugador» en cada momento. P1 es el primero vivo; los demás van en el estado como personas `pl1`, `pl2`.
- `LXNN_Pad.lua`: teclado en pantalla, ventana de diálogo con mando y avisos por jugador.
- `LXNN_Wheel.lua`: su rueda. Otro mod suma cosas con `LXNN.Wheel.add(pagina, funcion)`. Los iconos salen de [Lucide](https://lucide.dev) (licencia ISC, en `42/media/ui/LXNN`).
- `LXNN_Fall.lua`: en el piso, curarla y cargarla. `LXNN_Join.lua`: se une al entrar. `LXNN_Arms.lua`: la pistola. `LXNN_Return.lua`: quién es el personaje nuevo cuando alguien muere.
- `LXNN_Screen.lua`: qué ve cada jugador y las flechas. `LXNN_Lead.lua`: ir adelante. `LXNN_Mind.lua`: las preguntas a un modelo más grande.
- `LXNN_Windows.lua`: estado, equipo, agenda, hogar y construcción con mando. Usa la lista de botones que el original arma en cada cuadro (`panel.hits`).
- `LXNN_Serve.lua`: la ronda de platos.
- `LXNN_Rhythm.lua`: el reloj único de sus tareas, lo que se recuerda y cada cuánto se escribe el estado para el cerebro.
- `LXNN_Options.lua`: la página de opciones. Sus valores pasan al jar antes de que arranque el cerebro.
- `java-src`: `LxBrain` le enseña al cerebro a tratar con P2 y P3; `PersonSwap` cambia el jugador 1 fijo del cuerpo por `LXAmy.players()`; `Slow`, `Sight`, `LxProps`, `LxRecipes` y `Fast` recuerdan o abaratan lo pesado; `Guests` decide qué funciones de otros mods corren cuando un evento es de ella; `Light` es el modo liviano; `LxDown` son las reglas de la caída; `LXGuide` busca lugares y caminos en los planos del mapa; `LXAsk` pregunta a otros modelos sin frenar el juego; `Hidden` oculta sus frases por jugador; `Typing` deja andar el mando de uno mientras otro escribe; `Meter` mide, si se lo pide.

Con un archivo `Zomboid/Lua/LXNN_medir.txt` el mod anota en `console.txt`, cada 30 segundos, cuánto cuesta cada parte. Los textos salen de `textos.json`. Las pruebas y el armado del jar viven fuera de este repositorio, en la carpeta de trabajo de los mods LX.

</details>

<p align="center"><sub>Mods hechos por <a href="https://github.com/litoxperaloca">litoxperaloca</a>, sin relación con The Indie Stone. Project Zomboid es de ellos y cada mod original es de su autor.</sub></p>
