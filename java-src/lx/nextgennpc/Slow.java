package lx.nextgennpc;

import java.util.function.LongSupplier;

import zombie.iso.IsoGridSquare;

/**
 * Memoria para las busquedas que el original repite de mas. Cada una se rehace si paso su tiempo o si Amy se movio.
 * Solo corren en el hilo del juego.
 */
public final class Slow {
    private Slow() {}

    public static LongSupplier clock = System::currentTimeMillis; // las pruebas lo cambian

    private static final class Memory {
        final long keepMs;
        final int tiles;
        String text;
        long at;
        int x, y, z;
        int start = -1;

        Memory(long keepMs, int tiles) { this.keepMs = keepMs; this.tiles = tiles; }

        boolean fresh(int px, int py, int pz) {
            return text != null && clock.getAsLong() - at < keepMs && pz == z && Math.abs(px - x) <= tiles && Math.abs(py - y) <= tiles;
        }

        void keep(String value, int px, int py, int pz) {
            text = value; at = clock.getAsLong(); x = px; y = py; z = pz;
        }
    }

    // El generador apagado mas cercano: 41 x 41 casillas, 5 veces por segundo mientras no hay luz.
    private static final Memory UTILITIES = new Memory(5000, 4);
    // Agua (41 x 41) y nafta, fuegos y generadores (31 x 31), una vez por segundo.
    private static final Memory WATER = new Memory(20000, 3), FUEL = new Memory(3000, 2);

    public static boolean utilitiesFresh(zombie.characters.IsoPlayer her) {
        return UTILITIES.fresh((int) her.getX(), (int) her.getY(), (int) her.getZ());
    }

    public static String utilities(zombie.characters.IsoPlayer her, String now) {
        if (now == null) return UTILITIES.text;
        UTILITIES.keep(now, (int) her.getX(), (int) her.getY(), (int) her.getZ());
        return now;
    }

    public static boolean waterFresh(IsoGridSquare square, StringBuilder out) { return begin(WATER, square, out); }

    public static void water(IsoGridSquare square, StringBuilder out) { end(WATER, square, out); }

    public static boolean fuelFresh(IsoGridSquare square, StringBuilder out) { return begin(FUEL, square, out); }

    public static void fuel(IsoGridSquare square, StringBuilder out) { end(FUEL, square, out); }

    private static boolean begin(Memory memory, IsoGridSquare square, StringBuilder out) {
        if (memory.fresh(square.getX(), square.getY(), square.getZ())) {
            out.append(memory.text);
            memory.start = -1;
            return true;
        }
        memory.start = out.length();
        return false;
    }

    private static void end(Memory memory, IsoGridSquare square, StringBuilder out) {
        if (memory.start < 0 || memory.start > out.length()) return;
        memory.keep(out.substring(memory.start), square.getX(), square.getY(), square.getZ());
        memory.start = -1;
    }

    /** Otra partida: nada de lo guardado sirve. */
    static void forget() { UTILITIES.text = WATER.text = FUEL.text = null; }
}
