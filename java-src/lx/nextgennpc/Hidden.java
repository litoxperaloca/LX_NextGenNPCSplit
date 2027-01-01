package lx.nextgennpc;

/** Las frases de Amy sobre su cabeza, solo en la pantalla de quien quiera verlas. */
public final class Hidden {
    private Hidden() {}

    private static Object words;  // el ChatElement de Amy
    private static int from;      // un bit por jugador que no las ve

    static void set(Object element, int players) {
        words = element;
        from = players;
    }

    public static boolean skip(Object element, int num) { return from != 0 && element == words && (from >> num & 1) == 1; }
}
