package lx.nextgennpc;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.PriorityQueue;
import java.util.Set;

import me.zed_0xff.zombie_buddy.Exposer;
import zombie.iso.BuildingDef;
import zombie.iso.IsoMetaGrid;
import zombie.iso.IsoWorld;
import zombie.iso.RoomDef;
import zombie.iso.zones.Zone;

/**
 * Donde hay una armeria, una comisaria o una gasolinera, y por donde se llega caminando. Sale de los planos del mapa (las
 * habitaciones de cada edificio y las zonas de calle, bosque y agua), que el juego tiene completos aunque ese lugar no
 * este cargado. El camino se calcula en otro hilo; el Lua (LXNN_Lead) la hace caminar de a tramos.
 */
@Exposer.LuaClass
public final class LXGuide {
    private LXGuide() {}

    /** Por como empieza el nombre de una habitacion. */
    private static final Map<String, String[]> KINDS = new LinkedHashMap<>();
    static {
        KINDS.put("guns", new String[] { "gunstore", "armysurplus", "armystorage", "ammostore", "policegunstorage", "prisonarmory", "hunting" });
        KINDS.put("police", new String[] { "police" });
        KINDS.put("gas", new String[] { "gasstore", "gas2go", "fossoil", "gasstorage" });
        KINDS.put("pharmacy", new String[] { "pharmacy" });
        KINDS.put("medical", new String[] { "medclinic", "clinic", "hospital", "medicalstorage", "medicaloffice", "medical" });
        KINDS.put("food", new String[] { "grocery", "gigamart", "conveniencestore", "zippeestore", "cornerstore", "generalstore" });
        KINDS.put("tools", new String[] { "toolstore", "ww_toolstore", "carpentryworkshop" });
        KINDS.put("fire", new String[] { "firestorage", "firegarage" });
        KINDS.put("mechanic", new String[] { "mechanic", "carsupply" });
        KINDS.put("clothes", new String[] { "clothingstore", "clothesstore" });
        KINDS.put("books", new String[] { "bookstore", "library" });
    }

    private static final Map<String, List<int[]>> FOUND = new HashMap<>();
    private static IsoMetaGrid of;

    public static String kind(String room) {
        String name = room == null ? "" : room.toLowerCase(Locale.ROOT);
        StringBuilder out = new StringBuilder();
        KINDS.forEach((kind, starts) -> { if (Arrays.stream(starts).anyMatch(name::startsWith)) out.append(out.isEmpty() ? "" : ",").append(kind); });
        return out.toString();
    }

    /** Revisa todos los edificios del mapa, una vez por partida. */
    private static synchronized void index() {
        IsoMetaGrid grid = IsoWorld.instance == null ? null : IsoWorld.instance.getMetaGrid();
        if (grid == null || grid == of) return;
        FOUND.clear();
        Map<String, String[]> known = new HashMap<>(); // unos 600 nombres para decenas de miles de habitaciones
        for (BuildingDef building : new ArrayList<>(grid.getBuildings())) {
            Set<String> kinds = new HashSet<>();
            for (RoomDef room : building.getRooms()) Collections.addAll(kinds, known.computeIfAbsent(String.valueOf(room.getName()), n -> kind(n).split(",")));
            for (String kind : kinds) {
                if (!kind.isEmpty()) FOUND.computeIfAbsent(kind, k -> new ArrayList<>()).add(new int[] { building.getX(), building.getY(), building.getX2(), building.getY2() });
            }
        }
        of = grid;
    }

    /** Al empezar la partida, en otro hilo: la primera vez que se pregunta por un lugar ya esta hecho. */
    static void prepare() {
        Thread worker = new Thread(() -> {
            try { index(); } catch (RuntimeException later) { /* el mapa todavia cambia: se hace al preguntar */ }
        }, "LX guide index");
        worker.setDaemon(true);
        worker.start();
    }

    /** Los mas cercanos de ese tipo: "x,y,x2,y2,casillas;...". */
    public static String near(String kind, double x, double y, int most) {
        index();
        List<int[]> all = new ArrayList<>(FOUND.getOrDefault(kind, List.of()));
        all.sort((a, b) -> Double.compare(gap(a, x, y), gap(b, x, y)));
        StringBuilder out = new StringBuilder();
        for (int i = 0; i < Math.min(most, all.size()); i++) {
            int[] b = all.get(i);
            out.append(b[0]).append(',').append(b[1]).append(',').append(b[2]).append(',').append(b[3]).append(',').append(Math.round(gap(b, x, y))).append(';');
        }
        return out.toString();
    }

    private static double gap(int[] b, double x, double y) {
        return Math.hypot(Math.max(0, Math.max(b[0] - x, x - b[2])), Math.max(0, Math.max(b[1] - y, y - b[3])));
    }

    // ------------------------------------------------------------------ por donde se llega

    static final int STEP = 4, MARGIN = 120;
    public static final int FARTHEST = 1600;
    private static final Set<Long> SHUT = new HashSet<>(); // por donde ya no pudo pasar
    private static volatile String path = "";
    private static volatile int asked;

    public static void forget() { SHUT.clear(); path = ""; asked++; }

    /** Por ahi no se puede: el proximo camino lo esquiva. */
    public static void shut(double x, double y) { SHUT.add(key((int) Math.floor(x / STEP), (int) Math.floor(y / STEP))); }

    private static long key(int cx, int cy) { return (long) cx << 32 ^ cy & 0xffffffffL; }

    /** Empieza a buscar el camino hasta ese edificio. */
    public static void route(double x, double y, int bx, int by, int bx2, int by2) {
        int mine = ++asked;
        path = "";
        if (gap(new int[] { bx, by, bx2, by2 }, x, y) > FARTHEST) { path = "far"; return; }
        Set<Long> shut = new HashSet<>(SHUT);
        IsoMetaGrid grid = IsoWorld.instance.getMetaGrid();
        List<BuildingDef> buildings = new ArrayList<>(grid.getBuildings());
        Thread worker = new Thread(() -> {
            String found;
            try { found = search(x, y, new int[] { bx, by, bx2, by2 }, rects(buildings), (px, py) -> ground(grid, px, py), shut); }
            catch (RuntimeException e) { found = "none"; System.out.println("[LX_NextGenNPCSplit] sin camino: " + e); }
            if (mine == asked) path = found;
        }, "LX guide");
        worker.setDaemon(true);
        worker.start();
    }

    /** "" mientras busca, "none", "far", o "x,y;x,y;...". */
    public static String path() { return path; }

    private static List<int[]> rects(List<BuildingDef> buildings) {
        List<int[]> out = new ArrayList<>();
        for (BuildingDef building : buildings) for (RoomDef room : building.getRooms()) {
            if (room.getZ() == 0) out.add(new int[] { room.getX(), room.getY(), room.getX2(), room.getY2() });
        }
        return out;
    }

    public interface Ground { float cost(int x, int y); }

    /** Cuanto cuesta caminar por ahi; negativo, no se puede. */
    private static float ground(IsoMetaGrid grid, int x, int y) {
        float cost = 2;
        ArrayList<Zone> zones = grid.getZonesAt(x, y, 0);
        for (Zone zone : zones) {
            switch (String.valueOf(zone.getType())) {
                case "Water", "WaterZone" -> { return -1; }
                case "Nav" -> { return 1; }
                case "DeepForest" -> cost = 5;
                case "Forest", "FarmLand", "Farm" -> cost = Math.max(cost, 3);
                default -> { }
            }
        }
        return cost;
    }

    /** A* en cuadros de STEP casillas, con las calles mas baratas y los edificios cerrados. */
    public static String search(double x, double y, int[] goal, List<int[]> walls, Ground ground, Set<Long> shut) {
        int left = (int) Math.floor((Math.min(x, goal[0]) - MARGIN) / STEP), top = (int) Math.floor((Math.min(y, goal[1]) - MARGIN) / STEP);
        int w = (int) Math.ceil((Math.max(x, goal[2]) + MARGIN) / STEP) - left + 1, h = (int) Math.ceil((Math.max(y, goal[3]) + MARGIN) / STEP) - top + 1;
        boolean[] wall = new boolean[w * h];
        for (int[] r : walls) {
            if (r[2] < left * STEP || r[0] > (left + w) * STEP || r[3] < top * STEP || r[1] > (top + h) * STEP) continue;
            for (int cy = Math.floorDiv(r[1], STEP); cy <= Math.floorDiv(r[3] - 1, STEP); cy++) for (int cx = Math.floorDiv(r[0], STEP); cx <= Math.floorDiv(r[2] - 1, STEP); cx++) {
                int mx = cx * STEP + STEP / 2, my = cy * STEP + STEP / 2;
                if (cx >= left && cy >= top && cx < left + w && cy < top + h && mx >= r[0] && mx < r[2] && my >= r[1] && my < r[3]) wall[(cy - top) * w + cx - left] = true;
            }
        }
        int start = ((int) Math.floor(y / STEP) - top) * w + (int) Math.floor(x / STEP) - left;
        float[] best = new float[w * h], costs = new float[w * h];
        int[] from = new int[w * h];
        Arrays.fill(best, Float.MAX_VALUE);
        Arrays.fill(from, -1);
        best[start] = 0;
        PriorityQueue<float[]> open = new PriorityQueue<>((a, b) -> Float.compare(a[0], b[0]));
        open.add(new float[] { 0, start, 0 });
        while (!open.isEmpty()) {
            float[] top1 = open.poll();
            int at = (int) top1[1];
            if (top1[2] > best[at]) continue;
            int cx = at % w, cy = at / w;
            if (!wall[at] && gap(goal, (cx + left) * STEP + STEP / 2.0, (cy + top) * STEP + STEP / 2.0) <= STEP) return trail(from, at, w, left, top);
            for (int dy = -1; dy <= 1; dy++) for (int dx = -1; dx <= 1; dx++) {
                int nx = cx + dx, ny = cy + dy, to = ny * w + nx;
                if (dx == 0 && dy == 0 || nx < 0 || ny < 0 || nx >= w || ny >= h || wall[to] && !wall[at]) continue; // de adentro de un edificio si se sale
                if (dx != 0 && dy != 0 && (wall[cy * w + nx] || wall[ny * w + cx])) continue;
                if (shut.contains(key(nx + left, ny + top))) continue;
                if (costs[to] == 0) costs[to] = ground.cost((nx + left) * STEP + STEP / 2, (ny + top) * STEP + STEP / 2);
                if (costs[to] < 0) continue;
                float cost = best[at] + (wall[to] ? 4 : costs[to]) * (dx != 0 && dy != 0 ? 1.414F : 1);
                if (cost >= best[to]) continue;
                best[to] = cost;
                from[to] = at;
                open.add(new float[] { cost + (float) gap(goal, (nx + left) * STEP, (ny + top) * STEP) / STEP, to, cost });
            }
        }
        return "none";
    }

    private static String trail(int[] from, int at, int w, int left, int top) {
        List<String> points = new ArrayList<>();
        for (; at >= 0; at = from[at]) points.add(((at % w + left) * STEP + STEP / 2) + "," + ((at / w + top) * STEP + STEP / 2));
        Collections.reverse(points);
        return String.join(";", points);
    }
}
