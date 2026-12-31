package lx.nextgennpc;

import java.io.File;
import java.util.LinkedHashMap;
import java.util.Locale;
import java.util.Map;

import zombie.ZomboidFileSystem;

/**
 * Cuanto cuesta Amy de verdad, adentro del juego. Apagado salvo que exista Zomboid/Lua/LXNN_medir.txt al empezar la
 * partida; prendido, deja una linea cada 30 s en console.txt.
 */
public final class Meter {
    private Meter() {}

    public static boolean on;
    private static final Map<String, long[]> PARTS = new LinkedHashMap<>(); // total, veces, el mas largo
    private static long since, frames, ran, skipped;

    static void start() {
        try { on = new File(ZomboidFileSystem.instance.getCacheDir() + "/Lua/LXNN_medir.txt").isFile(); }
        catch (Throwable e) { on = false; }
        PARTS.clear();
        since = System.nanoTime();
        frames = 0;
    }

    public static long begin() { return on ? System.nanoTime() : 0; }

    public static void end(String part, long began) {
        if (began == 0) return;
        add(part, System.nanoTime() - began);
    }

    public static synchronized void add(String part, long ns) { // tambien desde los hilos del cerebro
        long[] p = PARTS.computeIfAbsent(part, k -> new long[3]);
        p[0] += ns; p[1]++; p[2] = Math.max(p[2], ns);
    }

    public static void frame() {
        if (on) count();
    }

    private static synchronized void count() {
        frames++;
        long now = System.nanoTime();
        if (now - since < 30_000_000_000L) return;
        StringBuilder out = new StringBuilder(String.format(Locale.ROOT, "[LX_NextGenNPCSplit] medidor: %.1f fps", frames * 1e9 / (now - since)));
        PARTS.forEach((name, p) -> out.append(String.format(Locale.ROOT, " | %s %.3f ms/cuadro, %.1f por s, peor %.1f ms",
            name, p[0] / 1e6 / frames, p[1] * 1e9 / (now - since), p[2] / 1e6)));
        out.append(String.format(Locale.ROOT, " | funciones de mods con ella: %.1f corren y %.1f se saltean por cuadro",
            (Guests.ran - ran) / (double) frames, (Guests.skipped - skipped) / (double) frames));
        out.append(" | muebles: ").append(llmnpc.LxProps.hits).append(" recordados, ").append(llmnpc.LxProps.misses).append(" calculados, ")
            .append(llmnpc.LxProps.different).append(" distintos");
        ran = Guests.ran;
        skipped = Guests.skipped;
        System.out.println(out);
        PARTS.clear();
        since = now;
        frames = 0;
    }
}
