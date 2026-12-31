package lx.nextgennpc;

import me.zed_0xff.zombie_buddy.Exposer;
import zombie.characters.IsoPlayer;

/**
 * Con quien esta Amy. El original usa siempre IsoPlayer.players[0]; en NpcBody, NpcCare y NpcHands esa lectura
 * pasa por players() (ver PersonSwap), que pone en el lugar 0 a la persona que corresponde en ese momento.
 * Todo corre en el hilo del juego.
 */
@Exposer.LuaClass(name = "LXAmy")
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
        covering = false;
        Slow.forget();
    }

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
