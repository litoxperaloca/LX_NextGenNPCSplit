package lx.nextgennpc;

import java.util.function.LongSupplier;

import zombie.iso.IsoGridSquare;

/**
 * Memoria para las busquedas que el original repite de mas. Cada una se rehace si paso su tiempo o si alguien se
 * movio lo suficiente. Solo corren en el hilo del juego.
 */
public final class Slow {
    private Slow() {}

    public static LongSupplier clock = System::currentTimeMillis; // las pruebas lo cambian

    static final int IDLE = 0, ACTIVE = 1, FIGHT = 2;
    private static int pace = ACTIVE;

    /** Que esta haciendo Amy, segun el Lua (LXNN.stateDue): nada, algo, o peleando. */
    static void pace(int now) { pace = now; }

    /** Alguien le hablo o le dio una orden: lo proximo que mire tiene que ser de ahora y de cerca. */
    static void look() {
        SCENE.text = null;
        PROPS.strict = FUEL.strict = WATER.strict = true;
    }

    private static boolean riding;
    private static long needsAt;

    /**
     * Sus necesidades (sed, hambre, sueno) se miraban en cada cuadro, y con sed y sin bebida eso es buscar una canilla
     * en hasta 841 casillas por cuadro; muy cansada y al aire libre, una cama en 2.601. Alcanza con mirar cada tanto.
     */
    public static boolean needsJustChecked() {
        long now = clock.getAsLong();
        if (now - needsAt >= 0 && now - needsAt < NEEDS_MS * Light.slower()) return true;
        needsAt = now;
        return false;
    }

    static final long NEEDS_MS = 700;
    private static final float RIDING_KPH = 10;

    private static final class Memory {
        final long keepMs;
        final int tiles;
        String text;
        boolean strict; // le hablaron: la proxima vez vale solo lo de cerca
        long at;
        int x, y, z;
        int start = -1;

        Memory(long keepMs, int tiles) { this.keepMs = keepMs; this.tiles = tiles; }

        boolean fresh(int px, int py, int pz, long keep, int far) {
            return text != null && clock.getAsLong() - at < keep && pz == z && Math.abs(px - x) <= far && Math.abs(py - y) <= far;
        }

        boolean fresh(int px, int py, int pz) { return fresh(px, py, pz, keepMs, tiles); }

        void keep(String value, int px, int py, int pz) {
            text = value; at = clock.getAsLong(); x = px; y = py; z = pz;
            strict = false;
        }
    }

    // El generador apagado mas cercano: 41 x 41 casillas, 5 veces por segundo mientras no hay luz.
    private static final Memory UTILITIES = new Memory(5000, 4);
    // Agua (41 x 41) y nafta, fuegos y generadores (31 x 31), una vez por segundo.
    private static final Memory WATER = new Memory(20000, 3), FUEL = new Memory(3000, 2);
    // Los muebles: 49 x 49 casillas, objeto por objeto y con una expresion regular cada uno, una vez por segundo.
    // Sin nada que hacer aguantan el doble de tiempo y el triple de distancia (WIDE): caminando detras de alguien se
    // revisan cada 12 casillas y no cada 4. Viajando en un vehiculo no se revisan.
    private static final Memory PROPS = new Memory(5000, 4);
    // Todo lo de alrededor junto. Mientras hace algo queda el ritmo del original (1 s).
    private static final Memory SCENE = new Memory(5000, 5);

    public static boolean utilitiesFresh(zombie.characters.IsoPlayer her) {
        return UTILITIES.fresh((int) her.getX(), (int) her.getY(), (int) her.getZ());
    }

    public static String utilities(zombie.characters.IsoPlayer her, String now) {
        if (now == null) return UTILITIES.text;
        UTILITIES.keep(now, (int) her.getX(), (int) her.getY(), (int) her.getZ());
        return now;
    }

    public static boolean sceneFresh(zombie.characters.IsoGameCharacter her) {
        zombie.vehicles.BaseVehicle car = her.getVehicle();
        riding = car != null && Math.abs(car.getCurrentSpeedKmHour()) > RIDING_KPH;
        return sceneFresh((int) her.getX(), (int) her.getY(), (int) her.getZ());
    }

    static void riding(boolean now) { riding = now; }

    public static boolean sceneFresh(int x, int y, int z) {
        if (pace != ACTIVE) return SCENE.fresh(x, y, z, SCENE.keepMs * Light.slower(), SCENE.tiles);
        return Light.on && SCENE.fresh(x, y, z, 2000, 2); // ocupada: el original mira cada segundo
    }

    public static String scene(zombie.characters.IsoGameCharacter her, String now) { return scene((int) her.getX(), (int) her.getY(), (int) her.getZ(), now); }

    public static String scene(int x, int y, int z, String now) {
        if (now == null) return SCENE.text;
        if (now != SCENE.text) SCENE.keep(now, x, y, z); // el original devuelve el mismo texto si paso menos de 1 s
        return now;
    }

    public static boolean waterFresh(IsoGridSquare square, StringBuilder out) { return begin(WATER, square, out, 1); }

    public static void water(IsoGridSquare square, StringBuilder out) { end(WATER, square, out); }

    public static boolean fuelFresh(IsoGridSquare square, StringBuilder out) { return begin(FUEL, square, out, 1); }

    public static void fuel(IsoGridSquare square, StringBuilder out) { end(FUEL, square, out); }

    public static boolean propsFresh(IsoGridSquare square, StringBuilder out) {
        if (riding) { PROPS.start = -1; return true; }
        return begin(PROPS, square, out, pace == ACTIVE ? 1 : 2);
    }

    public static void props(IsoGridSquare square, StringBuilder out) { end(PROPS, square, out); }

    private static final int WIDE = 3;

    private static boolean begin(Memory memory, IsoGridSquare square, StringBuilder out, int longer) {
        int far = pace == ACTIVE || memory.strict ? memory.tiles : memory.tiles * WIDE;
        if (memory.fresh(square.getX(), square.getY(), square.getZ(), memory.keepMs * longer * Light.slower(), far)) {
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
    static void forget() {
        UTILITIES.text = WATER.text = FUEL.text = PROPS.text = SCENE.text = null;
        pace = ACTIVE;
        riding = false;
        needsAt = 0;
        Sight.forget();
        llmnpc.LxProps.forget();
    }
}
