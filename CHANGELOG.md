# Cambios

## 0.7.2 (2026-12-31)

- Cuando alguien muere y vuelve con otro personaje, para Amy es otra persona: alguien a quien el que murió le había hablado de ella. Sabe a quién perdió, reacciona al encontrarse y no los confunde. Lo que confía en el grupo queda; si quería a quien murió, eso no pasa a quien llega. Vale para los dos jugadores: el original lo resolvía solo para el 1, como «la misma persona con otra cara», y una opción lo deja así.
- El personaje nuevo llega con un walkie-talkie en el canal de Amy, así le puede hablar aunque aparezca lejos.
- Si seguía al que murió y el otro está cerca, se va con el otro.
- La rueda se abre también cuando ella espera en un lugar que no está cargado, para buscarla con la flecha.
- Pedirle que guíe desde donde no oye ya no la hace salir igual a los doce segundos.

## 0.7.1 (2026-12-31)

- El jugador con mando ya no pierde botones mientras otro escribe. Con cualquier caja de texto activa, el juego deja de atender para todos el botón de interactuar (puertas, ventanas, cercos, cortinas) y el zoom. Ahora eso vale solo para quien juega con teclado.
- Las clases del juego que toca la parte Java se cargan antes de aplicar los cambios. Si una se cargaba mientras se rehacía otra, su cambio se perdía sin aviso.

## 0.7.0 (2026-12-31)

Visto en una partida de a dos.

- El clic derecho del mundo vuelve a andar. Al marcar la casa de Amy, el original crea el mapa y lo deja «visible» sin mostrarlo, y el juego no abre menús de clic derecho hasta que alguien abre y cierra el mapa.
- Amy en el piso: cae con 5 de salud y de ahí no baja; no se la da por perdida aunque quede sola. Cada herida vendada y cada medicina le suben la salud, con todo vendado se repone en una hora del juego, y con 10 se para sola, sin el tope de 50 del original. Una partida en la que ya se la había dado por perdida la encuentra en el piso, donde cayó.
- Se la puede cargar. Con el mod Yo Te Llevo activo, al hombro con sus animaciones; sin él, a la rastra. Apuntar la baja.
- Espera adentro de su casa. Después de los primeros zombis deja la puerta sin llave y se une cuando alguien entra, en vez de salir a pelear.
- Al crear otro personaje en la misma partida, la lista de lugares ofrece «Junto a Amy».
- Rueda propia, con 57 iconos: órdenes, guía, dónde está, mensajes, hablar, pensar, salud, pelea, ventanas y el menú entero. Se abre con la coma, o desde su nombre en la rueda de gestos. La tecla G del original queda libre; una opción la devuelve.
- «¿Dónde está?»: una flecha hacia ella durante diez segundos, con la distancia, el rumbo y el piso.
- Juntos, lo que dice y los avisos salen solo en la pantalla del jugador 1. Separados, cada uno ve lo suyo. Una opción lo cambia.
- Lleva una pistola con dos cargadores y una caja de balas, y tiene puntería 3 y recarga 3. La saca sola con cuatro zombis encima o malherida, y después vuelve a lo que tenía. Una opción lo cambia.
- «Llevanos a la comisaría»: va adelante hasta el lugar más cercano de once tipos, por las calles, y espera a los que se quedan atrás. En un vehículo guía con una flecha. También sabe decir qué hay cerca y hacia dónde.
- Con un puente local que tenga más de un modelo, tres cosas piensan con uno más grande: un plan de qué hacer, lo que se ve en la pantalla de quien pregunta y qué dejar de las mochilas.
- Rendimiento: caída, su estado se arma cada 1,5 s en vez de 0,4, y los zombis se le sacan de encima cuatro veces por segundo en vez de en cada cuadro. Siguiendo a alguien, su zona de mapa propia se prende diez casillas más tarde: cada vez que se prendía, el juego se frenaba un instante.

## 0.6.0 (2026-12-31)

- Amy se une apenas sale de su casa, sin preguntar, al jugador que la rescata. El original pregunta recién con toda la horda muerta y cuatro segundos de calma: si eso no llegaba, quedaba sin unirse y sin menú. Mientras dura esa pelea sigue protegida, y después llega la recompensa del original. Opciones > Mods > LX NextGen NPC lo apaga.
- Una partida guardada con ella peleando, con la pregunta abierta o esperando también la une, al acercarse.
- Mensajes rápidos por tema: 62 frases ya escritas, en la rueda de gestos, en el menú del chat, con clic derecho sobre Amy y con la tecla coma. Probadas una por una con el modelo real.
- Amy tiene deseos propios, uno por vez y sacados de su historia: un cuaderno, un botiquín, una pelota, una mochila, un hogar, una comida caliente con todos, cuidar un animal, escuchar música, aprender a disparar, un paseo en auto y volver a West Point. Los comenta, los busca por su cuenta en una casa tranquila y reacciona cuando se cumplen. Una opción lo apaga.
- Lugar nuevo para empezar: «Brandenburg, al lado de Amy», en la casa vecina, a 26 casillas de ella. En una partida nueva Amy usa esa casa, que el original descartaba por estar a menos de 50.
- Chat compacto en pantalla partida. El del original mide 500 x 309 o más y queda fijo; este muestra solo lo que se dice en una franja de hasta 320 de ancho, deja pasar los clics y desaparece sola a los 10 segundos. Para escribir ocupa 320 x 68. El retrato grande, los accesos y las órdenes rápidas pasan al menú. Una opción lo usa siempre o nunca.
- El grito y los gestos del jugador 2 también le llegan. Antes contaban solo los del jugador 1.
- El botón de menú del chat daba error (`hideAndChildren of non-table: null`) si el jugador 1 estaba muerto. Ahora se abre para quien sigue vivo.

## 0.5.1 (2026-12-31)

Visto en la primera partida real.

- La parte Java cargaba, pero el Lua del mod no la veía: ZombieBuddy 2.3.4 borra una clase publicada con un nombre igual al suyo. Por eso Amy trataba solo con el jugador 1, y no se aplicaban ni las opciones, ni su ritmo de revisión, ni el medidor.

## 0.5.0 (2026-12-30)

Medido fuera del juego.

- Los otros mods ya no corren para Amy en cada cuadro. Para el juego ella es un jugador más, y cada función enganchada a `OnPlayerUpdate` corría una vez extra por ella. Siguen corriendo el juego, NextGen NPC y los mods que lo requieren. Gunworks corre solo mientras tiene un arma de fuego en la mano. Los eventos que no son de cada cuadro quedan como estaban.
- El nombre de cada mueble se recuerda por dibujo: 0,07 microsegundos por objeto en vez de 3 a 12. Con el medidor prendido, una de cada 64 veces se compara con el cálculo original y cualquier diferencia queda escrita.
- Opciones nuevas en Opciones > Mods > LX NextGen NPC: modo liviano (sin zona propia, sin modelo de significado, todo la mitad de seguido), el filtro de otros mods y una lista de mods que corren para ella igual.
- «Esta es mi casa» dicho por otro jugador nombra la casa, el cuarto y el patio de quien lo dijo, no los del jugador 1.

## 0.4.0 (2026-12-30)

Segunda pasada de rendimiento. Medido fuera del juego.

- El modelo de significado (búsquedas en su memoria y recetas) hace la misma cuenta, con el mismo resultado bit a bit, en 50 ms por texto en vez de 280.
- Sed, hambre y sueño se miran cada 0,7 s. Antes, con sed y sin bebida buscaba una canilla en hasta 841 casillas en cada cuadro, y muy cansada al aire libre, una cama en 2.601.
- Los muebles de alrededor se revisan cada 12 casillas mientras solo acompaña (antes cada 4) y no se revisan viajando en un vehículo.
- Las órdenes del cerebro se leen cada 0,1 s de reloj. El original las lee cada 6 cuadros y guarda solo 8: con menos de 15 cuadros por segundo se podía perder una.
- El medidor suma dos líneas: lo que cuestan los otros mods cuando un evento de jugador es de ella, y el modelo de significado.

## 0.3.0 (2026-12-30)

Rendimiento, pensado para una PC modesta (i5-4440, GT 610, 30 fps). Medido fuera del juego, en esa misma PC.

- El Lua de Amy pasa de 0,6-1,7 ms a 0,1 ms de procesador por cuadro, y de más de 8.000 llamadas al motor por segundo a unas 300.
- Desaparece un tirón de unos 50 ms cada 8 casillas al caminar al aire libre: el patio de la casa se calcula solo si alguien le habla, repartido en varios cuadros.
- El botón de la barra lateral ya no arma su ficha con todo el inventario en cada cuadro. Las opciones no se releen del disco cada 2 segundos.
- Un solo reloj para sus tareas (`LXNN_Rhythm`): cada una corre cuando se da su condición.
- Su propia zona de mapa se carga solo cuando está lejos de todos los jugadores, no siempre.
- En el jar: la vista a cada zombi se recuerda mientras nadie cambie de casilla, los muebles de alrededor se revisan cada 5 a 10 segundos y no cada segundo, y el significado de las recetas se calcula una sola vez y se guarda.
- Medidor opcional: con un archivo `Zomboid/Lua/LXNN_medir.txt`, deja en `console.txt` cada 30 segundos cuánto cuesta cada parte.

## 0.2.0 (2026-12-30)

Probada solo fuera del juego.

- Estado, equipo y agenda con mando, en la mitad de quien los abre: cruceta para moverse, A elige, B cierra.
- El hogar se marca con un cursor que camina con el jugador: A en una esquina, A en la opuesta.
- Con el cursor de construir o pintar en la mano, X le pide a Amy que lo haga ella.
- Todo entra en media pantalla de 1280 × 720, también el teclado en pantalla del juego.
- La vista en vivo no aparece de a dos: el motor la da solo con una persona en la PC.

## 0.1.0 (2026-12-30)

Primera versión, probada solo fuera del juego.

- Amy distingue a cada jugador: sabe quién le habla y puede seguir, cubrir, curar, darle o pedirle cosas a cualquiera.
- Cuando cocina sirve una porción a cada jugador del edificio o cerca. Si es una olla, la reparte en bowls.
- Con mando: reclutarla, hablarle (teclado en pantalla del juego) y darle órdenes desde la rueda de gestos.
- Ventanas, avisos, marca y fundidos en la mitad de cada jugador.
- Arreglos: la muerte de un jugador ya no la separa del otro, el historial sigue después de 200 mensajes, se queda quieta mientras la curan con mando.
- Rendimiento: la búsqueda de generadores sin luz, de agua y de combustible se recuerda unos segundos; el estado va por reloj y no por cuadros.
