package llmnpc;

import java.util.IdentityHashMap;
import java.util.Locale;

import lx.nextgennpc.Meter;
import zombie.iso.IsoObject;
import zombie.iso.objects.IsoTree;
import zombie.iso.sprite.IsoSprite;

/**
 * El nombre de cada mueble (Props.name) se calculaba de cero para cada objeto en cada revision: minusculas, una
 * expresion regular, una lista de prefijos y varias propiedades, unas 3.000 veces. Para un objeto comun sin
 * contenedor ese nombre depende solo de su dibujo (sprite), asi que se calcula una vez por dibujo.
 *
 * No se recuerdan, y siguen por el camino original: los objetos con contenedor (el nombre puede salir del
 * contenedor, y de cerca no se nombran), los canteros (dependen de lo sembrado) y las clases especiales (hechos por
 * el jugador, electrodomesticos, puertas), que pueden contestar distinto por objeto.
 *
 * Con el medidor prendido, una de cada 64 veces se calcula igual y se compara: si alguna vez difiere queda escrito.
 */
public final class LxProps {
    private LxProps() {}

    private static final Object NO_NAME = new Object(), CHANGES = new Object();
    private static final int MOST = 30000;
    private static final IdentityHashMap<IsoSprite, Object> OBJECTS = new IdentityHashMap<>(), TREES = new IdentityHashMap<>();

    private static Thread owner;
    private static IdentityHashMap<IsoSprite, Object> map;
    private static IsoSprite sprite;
    private static Object expected, found;
    private static boolean hit;
    private static int checks;
    public static long hits, misses, different;

    /** Antes de Props.name: true si el nombre ya se sabe y el original no hace falta. */
    public static boolean known(IsoObject object) {
        hit = false;
        sprite = null;
        expected = null;
        if (object == null) return false;
        if (owner == null) owner = Thread.currentThread();
        if (owner != Thread.currentThread()) return false;
        Class<?> kind = object.getClass();
        IdentityHashMap<IsoSprite, Object> names = kind == IsoObject.class ? OBJECTS : kind == IsoTree.class ? TREES : null;
        if (names == null || object.getContainerCount() > 0) return false;
        IsoSprite drawn = object.getSprite();
        if (drawn == null) return false;
        Object name = names.get(drawn);
        if (name == CHANGES) return false;
        if (name == null || Meter.on && (++checks & 63) == 0) {
            map = names;
            sprite = drawn;
            expected = name;
            return false;
        }
        found = name;
        hit = true;
        hits++;
        return true;
    }

    /** Despues de Props.name: el nombre que corresponde. */
    public static String[] name(String[] now) {
        if (hit) {
            hit = false;
            return found == NO_NAME ? null : (String[]) found;
        }
        IsoSprite drawn = sprite;
        if (drawn == null) return now;
        sprite = null;
        if (expected != null) {
            if (!same(expected, now) && different++ < 20) {
                System.out.println("[LX_NextGenNPCSplit] muebles: " + drawn.getName() + " ahora se llama " + (now == null ? "nada" : now[0] + "/" + now[1])
                    + " y se recordaba " + (expected == NO_NAME ? "nada" : ((String[]) expected)[0] + "/" + ((String[]) expected)[1]) + "; no se recuerda mas");
                map.put(drawn, CHANGES);
            }
            return now;
        }
        misses++;
        if (map.size() > MOST) map.clear();
        map.put(drawn, changes(drawn) ? CHANGES : now == null ? NO_NAME : now);
        return now;
    }

    private static boolean same(Object kept, String[] now) {
        if (kept == NO_NAME || now == null) return kept == NO_NAME && now == null;
        String[] before = (String[]) kept;
        return before.length == now.length && before[0].equals(now[0]) && before[1].equals(now[1]);
    }

    /** Un cantero: su nombre sale de lo que tiene sembrado. */
    private static boolean changes(IsoSprite drawn) {
        IsoSprite anchor = Props.anchorOf(drawn);
        String name = anchor != null && anchor.getName() != null ? anchor.getName().toLowerCase(Locale.ROOT) : "";
        return name.startsWith("vegetation_farming");
    }

    /** Otra partida. */
    public static void forget() {
        OBJECTS.clear();
        TREES.clear();
        owner = null;
        hit = false;
        sprite = null;
    }

    /** Para las pruebas: el nombre por el camino normal (con este recuerdo si los patches estan puestos). */
    public static String[] nameOf(IsoObject object, boolean near) { return Props.name(object, near); }
}
