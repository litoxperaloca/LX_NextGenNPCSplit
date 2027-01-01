package lx.nextgennpc;

import me.zed_0xff.zombie_buddy.Exposer;
import zombie.characters.IsoPlayer;
import zombie.iso.IsoChunkMap;
import zombie.vehicles.BaseVehicle;

/**
 * Con quien esta Amy. El original usa siempre IsoPlayer.players[0]; en NpcBody, NpcCare y NpcHands esa lectura
 * pasa por players() (ver PersonSwap), que pone en el lugar 0 a la persona que corresponde en ese momento.
 * Todo corre en el hilo del juego.
 * Sin name en la anotacion: si es igual al de la clase, ZombieBuddy 2.3.4 la publica y enseguida la borra.
 */
@Exposer.LuaClass
public final class LXAmy {
    private LXAmy() {}

    private static final int SLOTS = 4;
    private static final IsoPlayer[] VIEW = new IsoPlayer[SLOTS];
    private static int with = -1;       // a quien sigue, o el ultimo al que siguio
    private static int hand = -1;       // a quien le esta dando o pidiendo algo
    private static long handSince;
    private static boolean covering;

    /** A quien sigue de ahora en mas y si ademas lo cubre. -1: el primero que este vivo. */
    public static void follow(int num, boolean cover) {
        with = num;
        covering = cover;
    }

    public static void stopCovering() { covering = false; }

    public static boolean isCovering() { return covering; }

    /** A quien le da o le pide cosas mientras dure esa tarea. -1: a nadie en particular. */
    public static void handTo(int num) {
        hand = num;
        handSince = System.currentTimeMillis();
    }

    public static int handing() { return hand; }

    public static long handingSince() { return handSince; }

    /** Reparte en bowls la olla que cocino. false: no hay olla. */
    public static boolean divide(Object her, int people) { return llmnpc.LxBody.divide(her, people); }

    /** Le da esa porcion a quien indique handTo. */
    public static void give(Object her, Object item) { llmnpc.LxBody.give(her, item); }

    /** Al empezar una partida. */
    public static void reset() {
        with = hand = -1;
        covering = area = false;
        Slow.forget();
        LXGuide.prepare();
        Meter.start();
    }

    /** 0 sin nada que hacer, 1 ocupada, 2 peleando: cada cuanto vale la pena que mire alrededor. */
    public static void pace(int now) { Slow.pace(now); }

    /** Le hablaron o le dieron una orden: que mire de nuevo. */
    public static void look() { Slow.look(); }

    // ---- caida (ver LxDown)

    public static float health(Object her) { return llmnpc.LxDown.health(her); }

    public static void heal(Object her, double points) { llmnpc.LxDown.heal(her, (float) points); }

    /** Se levanta ya, con 10 % y sin el tope del original. */
    public static boolean rise(Object her) { return llmnpc.LxDown.rise(her); }

    public static boolean carried(Object her, boolean now) { return llmnpc.LxDown.carried(her, now); }

    public static void softFalls(boolean on) { llmnpc.LxDown.on = on; }

    /** Quienes no ven sus frases en pantalla: un bit por jugador. */
    public static void hideWords(Object her, int players) {
        Hidden.set(her == null ? null : ((zombie.characters.IsoGameCharacter) her).getChatElement(), players);
    }

    private static boolean area;

    /**
     * Si necesita su propia zona de mapa cargada. El original la mantiene siempre, como un jugador mas del motor; al
     * lado de alguien es el mismo pedazo de mapa dos veces. Solo hace falta cuando se aleja de todos.
     */
    public static boolean needsArea(Object body) {
        IsoPlayer her = (IsoPlayer) body;
        if (her.getCurrentSquare() == null) return area = true;
        float nearest = Float.MAX_VALUE;
        for (int num = 0; num < SLOTS; num++) {
            IsoPlayer p = IsoPlayer.players[num];
            if (p == null || p == her || p.isNpc()) continue;
            float gap = Math.max(Math.abs(p.getX() - her.getX()), Math.abs(p.getY() - her.getY()));
            BaseVehicle car = p.getVehicle();
            if (car != null && car != her.getVehicle()) gap += Math.abs(car.getCurrentSpeedKmHour()) / 3.6F * 2; // donde va a estar en 2 s
            nearest = Math.min(nearest, gap);
        }
        int reach = IsoChunkMap.chunkGridWidth / 2 * 8;
        return area = far(nearest, coming(her) ? reach + COMING : reach, area);
    }

    private static final int COMING = 10;

    /** Siguiendo a alguien va hacia donde ya hay mapa: su zona hace falta recien en el borde. Prenderla frena el juego un instante. */
    private static boolean coming(IsoPlayer her) { return with >= 0 && "following".equals(((llmnpc.NpcBody) her).result()); }

    /** reach: hasta donde hay mapa cargado alrededor de un jugador. Entra y sale a distancias distintas para no titilar. */
    public static boolean far(float nearest, int reach, boolean was) { return nearest > reach - (was ? 28 : 20); }

    // ---- opciones (LXNN_Options.lua)

    /** Modo liviano. Vale desde la proxima vez que arranca su cerebro; lo demas, enseguida. */
    public static void light(boolean on) { Light.on = on; }

    public static boolean isLight() { return Light.on; }

    /** Si los otros mods dejan de correr para ella en cada cuadro, y cuales corren igual (ids separados por coma). */
    public static void guests(boolean filter, String kept) { Guests.configure(filter, kept); }

    // ---- medidor (ver Meter)

    public static boolean measuring() { return Meter.on; }

    public static double nanos() { return System.nanoTime(); }

    public static void took(String part, double since) { Meter.add(part, System.nanoTime() - (long) since); }

    public static void frame() { Meter.frame(); }

    public static int following() { return with; }

    private static IsoPlayer alive(int num) {
        if (num < 0 || num >= SLOTS) return null;
        IsoPlayer player = IsoPlayer.players[num];
        return player == null || player.isNpc() || player.isDead() ? null : player;
    }

    /** La persona con la que trata ahora: la de la entrega, si no la que sigue, si no la primera viva. */
    static IsoPlayer current() {
        IsoPlayer player = alive(hand);
        if (player == null) player = alive(with);
        for (int num = 0; player == null && num < SLOTS; num++) player = alive(num);
        return player != null ? player : IsoPlayer.players[0];
    }

    /** Reemplaza a IsoPlayer.players dentro del cuerpo de Amy. */
    public static IsoPlayer[] players() {
        VIEW[0] = current();
        for (int num = 1; num < SLOTS; num++) VIEW[num] = IsoPlayer.players[num];
        return VIEW;
    }
}
