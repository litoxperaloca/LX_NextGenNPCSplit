package lx.nextgennpc;

/**
 * Modo liviano, para PCs con poca memoria o pocos nucleos (opciones del mod):
 * - sin el modelo de significado: 90 MB menos y nada de calculo de fondo; las busquedas en su memoria y las recetas
 *   van por palabras, como cuando el modelo no esta;
 * - sin su propia zona de mapa (lo decide el Lua);
 * - todo lo que se revisa cada tanto, la mitad de seguido.
 */
public final class Light {
    private Light() {}

    public static volatile boolean on;
    /** El modelo que se dejo sin cargar: si el modo se apaga, hay que crearlo de nuevo. */
    public static volatile Object unloaded;

    /** Cuanto mas espaciado va todo. */
    public static int slower() { return on ? 2 : 1; }

    public static boolean skipMeaning(Object model) {
        if (!on) return false;
        unloaded = model;
        System.out.println("[LX_NextGenNPCSplit] modo liviano: sin modelo de significado");
        return true;
    }
}
