package lx.nextgennpc;

import java.util.IdentityHashMap;

import zombie.iso.IsoMovingObject;

/**
 * Lo que Amy ve de cada zombi. El original traza una linea de vista por zombi y por cuadro, y a todos los del mapa
 * cargado les pregunta si son de un mod de NPC. Entre dos casillas el resultado cambia solo si alguno cambia de
 * casilla o si se abre o rompe algo en el medio: se vuelve a trazar por eso, o cada tanto.
 */
public final class Sight {
    private Sight() {}

    static final long LINE_MS = 300, KIND_MS = 4000;
    private static final int MOST = 1500;

    private static final class Seen {
        Object from, to;
        long at = Long.MIN_VALUE / 2, kindAt = Long.MIN_VALUE / 2;
        boolean clear, npc;
    }

    private static final IdentityHashMap<Object, Seen> SEEN = new IdentityHashMap<>();
    private static Seen line, kind; // lo que encontro el "enter" para el "exit" del mismo llamado
    private static Thread owner;

    private static Seen of(Object who) {
        if (SEEN.size() > MOST) SEEN.clear();
        return SEEN.computeIfAbsent(who, k -> new Seen());
    }

    private static boolean outside() {
        if (owner == null) owner = Thread.currentThread();
        return owner != Thread.currentThread();
    }

    public static boolean lineKnown(Object her, Object who) {
        if (outside() || who == null) return false;
        return lineKnown(who, ((IsoMovingObject) her).getCurrentSquare(), ((IsoMovingObject) who).getCurrentSquare());
    }

    static boolean lineKnown(Object who, Object from, Object to) {
        Seen s = of(who);
        boolean known = from != null && to != null && s.from == from && s.to == to && Slow.clock.getAsLong() - s.at < LINE_MS * Light.slower();
        line = known ? s : null;
        return known;
    }

    public static boolean line(Object her, Object who, boolean now) {
        if (outside() || who == null) return now;
        return line(who, ((IsoMovingObject) her).getCurrentSquare(), ((IsoMovingObject) who).getCurrentSquare(), now);
    }

    static boolean line(Object who, Object from, Object to, boolean now) {
        Seen s = line;
        line = null;
        if (s != null) return s.clear;
        s = of(who);
        s.from = from; s.to = to; s.clear = now;
        s.at = Slow.clock.getAsLong();
        return now;
    }

    public static boolean kindKnown(Object zombie) {
        if (outside() || zombie == null) return false;
        Seen s = of(zombie);
        kind = Slow.clock.getAsLong() - s.kindAt < KIND_MS ? s : null;
        return kind != null;
    }

    public static boolean kind(Object zombie, boolean now) {
        if (outside() || zombie == null) return now;
        Seen s = kind;
        kind = null;
        if (s != null) return s.npc;
        s = of(zombie);
        s.npc = now;
        s.kindAt = Slow.clock.getAsLong();
        return now;
    }

    static void forget() { SEEN.clear(); line = kind = null; owner = null; }
}
