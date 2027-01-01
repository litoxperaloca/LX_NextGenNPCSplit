# LX NextGen NPC Split-Screen + Gamepad

**Amy for two players on one PC, with a controller each**

![LX NextGen NPC Split-Screen + Gamepad](42/poster.png)

`Project Zomboid B42.21+` · `v0.7.2` · `CC0`

[English](#english) · [Español](#español) · [Русский](#русский)

---

## English

[NextGen NPC](https://steamcommunity.com/sharedfiles/filedetails/?id=3863417760) gives you a companion run by a language model. It was made for one person with a mouse: player 2 does not exist for her, and with a controller you cannot even recruit her. This mod fixes both, and makes her lighter for modest PCs.

> **First version.** Tested with the game's Lua engine, the real NextGen NPC code and two simulated controllers, outside the game. If something looks wrong in a real game, open an issue.

### What it does

- **She knows there are two of you.** Either can talk to her, tell her to go with the other and cover them, have her carry something over, heal and be healed. When she cooks, she serves a plate to everyone in the building or nearby.
- **"This is my home" works for either player.** She takes the house, room and yard of whoever said it.
- **She does not leave player 1 when player 2 dies.**
- **A wheel of her own.** Orders, where she is, quick messages, talking, health, fighting, her windows. Comma opens it on the keyboard; with a controller it is under her name in the gesture wheel (D-pad down), with the on-screen keyboard to talk to her.
- **Down is not dead.** She falls at 5 health and goes no lower. Bandages, medicine and rest get her up at 10, and you can carry her (over the shoulder with the mod [Yo Te Llevo](https://steamcommunity.com/sharedfiles/filedetails/?id=3862112484), dragging her without it).
- **"Take us to the police station."** She goes ahead by the streets to the nearest of eleven kinds of place, and waits when you fall behind. In a vehicle she points the way with an arrow.
- **Player 2's half stays clean.** Together, what she says shows only for player 1. Apart, each sees their own.
- **Each in their half.** Windows, notices and dialogs open on the side of whoever asked. It all fits in half of a 1280 × 720 screen.
- **Much lighter.** Each task runs only when it is needed. Her Lua went from 0.6–1.7 ms to 0.1 ms per frame, and a 50 ms stutter while walking outdoors is gone (i5-4440, measured outside the game).
- **Other mods stop running for her on every frame.** To the game she is one more player. Gunworks still runs while she holds a firearm.
- **Nothing of NextGen NPC is redistributed.** Its files are read from your installed copy and patched in memory. If an update changes a snippet, that patch is skipped and you are told on screen.

### Requirements

| Mod | Workshop | |
|---|---|---|
| ZombieBuddy | [3619862853](https://steamcommunity.com/sharedfiles/filedetails/?id=3619862853) | required |
| NextGen NPC Framework | [3863417760](https://steamcommunity.com/sharedfiles/filedetails/?id=3863417760) | required |
| NextGen NPC - Amy, or another character | [3863419240](https://steamcommunity.com/sharedfiles/filedetails/?id=3863419240) | required |

Load it **after** all three; `mod.info` already declares it. On first launch ZombieBuddy asks you to approve this mod's JAR. That is normal.

The language model is the one you set in NextGen NPC's own options.

### Installing by hand

1. Green **Code** button > **Download ZIP**, and unzip it.
2. Copy the folder `LX_NextGenNPCSplit` to your mods folder: `C:\Users\<you>\Zomboid\mods\` on Windows, `~/Zomboid/mods/` on Linux. The result must be `...\mods\LX_NextGenNPCSplit\42\mod.info`.
3. Enable it under **Mods** in the main menu.

### Options

Main menu > Options > Mods > **LX NextGen NPC**

- **She joins without asking**, on by default: she waits inside her house, unlocks the door once a few zombies are down, and joins whoever comes in. Off, she comes out to fight and asks your name and whether she may come, once every zombie at her house is dead, as in the original.
- **Start next door to Amy**: the list of places to start has "Brandenburg, next door to Amy", for a new game or a new character. Once she travels with you, a new character can also start "Beside Amy".
- **Who sees her on the screen**: together only player 1 (default), always both, or always only player 1.
- **When someone dies and comes back**: Amy stays with you, and the new character is a friend of the one who died (default), with a walkie-talkie on her channel. Or the same person looking different, as in the original.
- **Key for her wheel**: comma by default. The original chat key (G) is off unless you tick its option, because it clashes with other mods.
- **She falls at 5 health and gets up at 10**, on by default. Off: the original rules.
- **Her gun**: she gets a pistol, two magazines and a box of rounds, with Aiming 3 and Reloading 3. She draws it by herself when in trouble (default), only when told, or gets none.
- **Quick messages to Amy**: 62 ready-made lines by topic (help, the other player, the base, gear, food, health, vehicle and gas, her past, what she wants). They are in her wheel, in her chat menu and on right-click.
- **Amy has wishes of her own**, on by default: one thing at a time that she wants for herself, out of her story. She brings it up, looks for it when it is quiet, and trusts you more when it comes true.
- **Compact chat**, in split screen by default: a narrow strip that shows only what is being said and goes away by itself. It opens from her wheel; history, settings and quick orders are in its menu.
- **Light mode**, off by default: for PCs with little memory. She does not keep her own piece of the map loaded, the meaning model is not loaded (90 MB less) and she looks around half as often. Applies the next time you load a game.
- **Other mods do not run for her every frame**, on by default.
- **Mods that run for her anyway**: ids separated by commas, for a mod that must act on her every frame.

### Limits

- It does not work with four local players: her body uses the fourth slot.
- Dressing her by dragging your own clothes, moving a time already on her schedule and hiding the home area on the map are still mouse only.
- The live view needs one person at the PC.
- Carried, she cannot be put in a vehicle.
- The plan, looking at the screen and going through the bags need a local OpenAI-compatible server that answers to the model names `bueno` and `profundo`. They never go to an internet endpoint.

### License

**CC0 1.0** — public domain. Do anything you want with it. NextGen NPC is not mine and is not included here.

---

## Español

[NextGen NPC](https://steamcommunity.com/sharedfiles/filedetails/?id=3863417760) te da una compañera manejada por un modelo de lenguaje. Está hecho para una persona con mouse: el jugador 2 no existe para ella, y con mando no se la puede ni reclutar. Este mod arregla las dos cosas y la hace más liviana para PCs modestas.

> **Primera versión.** Probada con el motor de Lua del juego, el código real de NextGen NPC y dos mandos simulados, fuera del juego. Si algo se ve mal en una partida, abrí un issue.

### Qué hace

- **Sabe que son dos.** Cualquiera le habla, la manda a acompañar y cubrir al otro, a llevarle algo, a curar o a que la curen. Cuando cocina, le sirve un plato a cada uno de los que están en el edificio o cerca.
- **«Esta es mi casa» vale para cualquiera de los dos.** Toma la casa, el cuarto y el patio de quien lo dijo.
- **No abandona al jugador 1 cuando muere el 2.**
- **Una rueda propia.** Órdenes, dónde está, mensajes rápidos, hablarle, salud, pelea y sus ventanas. Con teclado la abre la coma; con mando está en su nombre, en la rueda de gestos (cruceta abajo), con el teclado en pantalla para hablarle.
- **En el piso no está muerta.** Cae con 5 de salud y de ahí no baja. Con vendas, medicinas y descanso se levanta al llegar a 10, y se la puede cargar (al hombro con el mod [Yo Te Llevo](https://steamcommunity.com/sharedfiles/filedetails/?id=3862112484), a la rastra sin él).
- **«Llevanos a la comisaría».** Va adelante por las calles hasta el lugar más cercano de once tipos, y espera si se quedan atrás. En un vehículo marca el camino con una flecha.
- **La mitad del jugador 2 queda limpia.** Juntos, lo que dice sale solo para el jugador 1. Separados, cada uno ve lo suyo.
- **Cada uno en su mitad.** Las ventanas, los avisos y los diálogos se abren del lado de quien los pidió. Todo entra en media pantalla de 1280 × 720.
- **Mucho más liviana.** Cada tarea corre solo cuando hace falta. Su Lua pasó de 0,6–1,7 ms a 0,1 ms por cuadro, y desapareció un tirón de 50 ms al caminar al aire libre (i5-4440, medido fuera del juego).
- **Los otros mods dejan de correr para ella en cada cuadro.** Para el juego es un jugador más. Gunworks sigue corriendo mientras tiene un arma de fuego en la mano.
- **No se redistribuye nada de NextGen NPC.** Sus archivos se leen de tu copia instalada y se parchean en memoria. Si una actualización cambia un fragmento, ese parche se omite y se avisa en pantalla.

### Requisitos

ZombieBuddy, NextGen NPC Framework y un personaje, como NextGen NPC - Amy (enlaces en la tabla de arriba). Cargalo **después** de los tres; el `mod.info` ya lo declara. La primera vez, ZombieBuddy te pide aprobar el JAR de este mod. Es normal.

El modelo de lenguaje es el que pongas en las opciones del propio NextGen NPC.

### Instalación a mano

1. Botón verde **Code** > **Download ZIP**, y descomprimilo.
2. Copiá la carpeta `LX_NextGenNPCSplit` a tu carpeta de mods: `C:\Users\<vos>\Zomboid\mods\` en Windows, `~/Zomboid/mods/` en Linux. Tiene que quedar `...\mods\LX_NextGenNPCSplit\42\mod.info`.
3. Activalo en **Mods**, en el menú principal.

### Opciones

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

### Límites

- Con cuatro jugadores locales no funciona: su cuerpo usa el cuarto lugar.
- Vestirla arrastrando ropa tuya, mover un horario ya anotado y ocultar el hogar en el mapa siguen siendo solo con mouse.
- La vista en vivo necesita que haya una sola persona en la PC.
- Cargada, no se la puede subir a un vehículo.
- El plan, mirar la pantalla y revisar las mochilas necesitan un servidor local compatible con OpenAI que conteste a los nombres de modelo `bueno` y `profundo`. Nunca salen a un servidor de internet.

### Licencia

**CC0 1.0**: dominio público. Hacé lo que quieras. NextGen NPC no es mío y no está incluido acá.

---

## Русский

[NextGen NPC](https://steamcommunity.com/sharedfiles/filedetails/?id=3863417760) даёт вам спутницу, которой управляет языковая модель. Он сделан для одного человека с мышью: второй игрок для неё не существует, а с геймпадом её нельзя даже позвать с собой. Этот мод исправляет и то и другое и делает её легче для скромных ПК.

> **Первая версия.** Проверена на движке Lua игры, с настоящим кодом NextGen NPC и двумя имитированными геймпадами, вне игры.

- **Она знает, что вас двое.** Любой может говорить с ней, отправить её прикрывать другого, передать через неё вещь, лечить и лечиться. Приготовив еду, она подаёт порцию каждому в здании или рядом.
- **«Это мой дом» работает для обоих игроков.**
- **Она не бросает первого игрока, когда погибает второй.**
- **Своё колесо:** приказы, где она, сообщения, здоровье, бой и окна. Запятая на клавиатуре, её имя в колесе жестов на геймпаде.
- **Упала, но не умерла:** падает при 5 здоровья и встаёт при 10 от бинтов, лекарств и отдыха. Её можно нести.
- **«Веди нас к полицейскому участку»:** идёт впереди по улицам и ждёт отставших.
- **Каждому своя половина экрана.** Всё помещается в половину экрана 1280 × 720.
- **Намного легче:** её Lua занимает 0,1 мс на кадр вместо 0,6–1,7 мс (i5-4440, измерено вне игры).
- **Другие моды не выполняются для неё каждый кадр.**
- **Ничего из NextGen NPC не распространяется:** файлы читаются из вашей копии и исправляются в памяти.

**Требуется:** ZombieBuddy, NextGen NPC Framework и персонаж, например NextGen NPC - Amy. Загружайте **после** них. При первом запуске ZombieBuddy попросит одобрить JAR этого мода.

**Настройки:** Настройки > Моды > LX NextGen NPC: лёгкий режим для ПК с небольшой памятью и фильтр других модов.

**Ограничения:** не работает с четырьмя локальными игроками; часть действий доступна только с мыши.

**Лицензия:** CC0 1.0, общественное достояние.

---

## Desarrollo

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
