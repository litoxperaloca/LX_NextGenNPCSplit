package llmnpc.brain;

import java.util.List;
import java.util.Map;

/**
 * El cerebro de Amy con mas de un jugador. El jugador 1 sigue siendo P1; los demas llegan en el estado como
 * personas de clave "pl1", "pl2"... y se llaman P2, P3... Esta en este paquete para usar lo que el original
 * deja visible solo ahi: no se copia ni se pisa ninguna clase suya.
 */
public final class LxBrain {
    private LxBrain() {}

    static final String KEY = "pl";

    private static void log(String text) { System.out.println("[LX_NextGenNPCSplit] " + text); }

    /** "pl1" -> 1. -1 si no es la clave de otro jugador. */
    static int number(String key) {
        return key != null && key.length() == 3 && key.startsWith(KEY) && Character.isDigit(key.charAt(2)) ? key.charAt(2) - '0' : -1;
    }

    static String handle(int number) { return "P" + (number + 1); }

    // ------------------------------------------------------------------ los pasos que aceptan a otra persona

    public static void teachSteps() {
        try {
            step("follow", "P", "P1", "{{\"module\": \"follow\", \"target\": \"P1\"}}  stay with that player (P1, or P2 when it is the other one) until told "
                + "otherwise. Told to cover, protect or look after them, add \"params\": {{\"cover\": true}}: you also fight what comes near them");
            step("give", "P", "P1", null,
                "hand that thing you carry to the player (you walk over to him).",
                "hand that thing you carry to a player (you walk over): \"target\" is who gets it, P1 or P2. For one to each player near you, "
                    + "leave target out and add \"everyone\": true to params.");
            step("take", "P", "P1", null,
                "take that thing the player carries into your own things",
                "take that thing a player carries (\"target\" is who has it, P1 or P2) into your own things");
            step("cook", null, null, null, "you put it in, wait by it and take it out when done.",
                "you put it in, wait by it, take it out when done and then serve a portion to every player in the building or close by, by yourself.");
            Contract.MODULES.put("lead", new Contract.ModuleSpec("lead", LEAD, "", false, null, true, null, false));
        } catch (Throwable t) {
            log("Amy no aprende a tratar con dos jugadores: " + t);
        }
    }

    private static final String LEAD = "{{\"module\": \"lead\", \"params\": {{\"place\": \"police\"}}}}  go ahead and show the players the way, on foot, to the nearest "
        + "place of that kind: guns (gun store, armory), police, gas (gas station), pharmacy, medical (clinic, hospital), food (grocery store), tools (hardware store), "
        + "mechanic, clothes, books, fire (fire station) or home. You do know the way, and you wait for them when they fall behind. For \"take us to\", \"lead the way\", "
        + "\"where is the nearest ...\" once they say they want to go";

    /** Lo que sabe hacer el cuerpo, con guiar. */
    public static java.util.Set<String> withLead(java.util.Set<String> can) {
        if (can == null || can.contains("lead")) return can;
        java.util.Set<String> out = new java.util.HashSet<>(can);
        out.add("lead");
        return out;
    }

    /** El original no conoce ese paso y lo da por fallado: aca se manda la orden, y sigue hasta que llegue otra. */
    public static void lead(Object owner) {
        NativeBody body = (NativeBody) owner;
        if (body.call == null || call == null || !"lead".equals(call.module)) return;
        String place = String.valueOf(call.params.getOrDefault("place", "")).replaceAll("[^A-Za-z_]", "");
        body.status = new Body.ModuleStatus("running");
        body.callToken = body.send("lead " + (place.isEmpty() ? "-" : place));
    }

    /** Cambia un paso: a quien puede apuntar, a quien va si no se dice, y su texto (entero, o un pedazo por otro). */
    private static void step(String name, String targets, String usual, String prompt, String... swap) {
        Contract.ModuleSpec old = Contract.MODULES.get(name);
        if (old == null) { log("el paso " + name + " ya no existe en el original"); return; }
        String text = prompt != null ? prompt : old.prompt;
        if (swap.length == 2) {
            if (text.contains(swap[0])) text = text.replace(swap[0], swap[1]);
            else { text += ". " + swap[1]; log("el texto del paso " + name + " cambio en el original: se agrega al final"); }
        }
        Contract.MODULES.put(name, new Contract.ModuleSpec(name, text, targets != null ? targets : old.targets, old.targetRequired,
            usual != null ? usual : old.defaultTarget, old.openEnded, old.action, old.work));
    }

    private static final String P1_RULE = "- P1 is the player.";
    private static final String OTHERS_RULE = P1_RULE + " P2 (and P3), when listed, is another player: a person travelling with you both, with the same say as P1."
        + " A line marked \"P2 (Ana) said:\" is Ana's: in it \"me\", \"I\" and \"here\" are P2, so \"follow me\" is follow P2 and \"heal me\" is heal P2."
        + " Answer whoever spoke, by name when it helps. Either may send you to the other: \"go with Ana and cover her\" is follow P2 with cover;"
        + " \"take this to Ana\" is take it from the one who asks, unless you already carry it, then give it to P2, then follow whoever you were with.";

    /** Las reglas del system prompt, con los otros jugadores. */
    public static String rules(String system) {
        if (system == null || system.contains(OTHERS_RULE)) return system;
        if (system.contains(P1_RULE)) return system.replace(P1_RULE, OTHERS_RULE);
        log("la regla de P1 cambio en el original: los otros jugadores van al final");
        return system + "\n" + OTHERS_RULE;
    }

    /** Lo que el original descarta al revisar un paso: "cover" al seguir y "everyone" al dar. result = { paso, error }. */
    public static void extras(Object raw, Object[] result) {
        if (result == null || !(result[0] instanceof Contract.Step step) || !(raw instanceof Map<?, ?> map)) return;
        if (!(map.get("params") instanceof Map<?, ?> params)) return;
        if (step.module.equals("lead") && params.get("place") instanceof String place) step.params.put("place", place.toLowerCase(java.util.Locale.ROOT));
        String name = step.module.equals("follow") ? "cover" : step.module.equals("give") ? "everyone" : null;
        if (name != null && (Boolean.TRUE.equals(params.get(name)) || "true".equals(params.get(name)))) step.params.put(name, Boolean.TRUE);
    }

    // ------------------------------------------------------------------ quienes son

    /** Cada jugador conserva su numero (P2 siempre es P2), aunque se lo olvide y vuelva a aparecer. */
    public static void keepNumber(Object handles, Object entity) {
        Handles registry = (Handles) handles;
        Body.Entity seen = (Body.Entity) entity;
        int number = "P".equals(seen.kind) ? number(seen.key) : -1;
        if (number < 1 || registry.byKey.containsKey(seen.key)) return;
        registry.counters.put("P", number);
        registry.gone.remove(handle(number));
    }

    /** En voz alta dice el nombre, nunca "P2". */
    public static String names(Object interpreter, String text) {
        if (text == null || text.indexOf('P') < 0) return text;
        for (Handles.Known known : ((Interpreter) interpreter).registry.known.values()) {
            if (known.kind.equals("P")) text = text.replaceAll("\\b" + known.handle + "\\b", java.util.regex.Matcher.quoteReplacement(known.label));
        }
        return text;
    }

    // ------------------------------------------------------------------ quien habla

    private static String speakerHandle, playerBefore;

    /** Lo que dice otro jugador llega como "@pl1|Ana|texto". Devuelve { quien, texto }. */
    public static String[] speaker(Object brain, String who, String text) {
        speakerHandle = null;
        lastSpeaker = null;
        String[] parts = text != null && text.startsWith("@" + KEY) ? text.split("\\|", 3) : null;
        int number = parts != null && parts.length == 3 ? number(parts[0].substring(1)) : -1;
        if (number < 0) return new String[] { who, text };
        speakerHandle = handle(number) + " (" + parts[1] + ")";
        lastSpeaker = parts[0].substring(1);
        playerBefore = ((Brain) brain).playerName;
        return new String[] { parts[1], parts[2] };
    }

    /** El original anota al que hablo como "el jugador": se le devuelve su nombre a P1 y se marca de quien fue la linea. */
    public static void spoke(Object owner) {
        if (speakerHandle == null) return;
        Brain brain = (Brain) owner;
        brain.playerName = playerBefore;
        brain.interp.playerName = playerBefore;
        List<String> events = brain.events;
        for (int i = events.size() - 1; i >= 0; i--) {
            if (events.get(i).startsWith("player said: ")) {
                events.set(i, speakerHandle + " said: " + events.get(i).substring("player said: ".length()));
                break;
            }
        }
        speakerHandle = null;
    }

    // ------------------------------------------------------------------ ordenes al cuerpo

    private static Body.ModuleCall call;

    public static void begin(Object moduleCall) { call = (Body.ModuleCall) moduleCall; }

    public static void done() { call = null; }

    /** La orden que sale hacia el juego, con a quien va: "follow pl1 cover", "give ... @pl1", "heal pl1". */
    public static String complete(String command) {
        Body.ModuleCall now = call;
        if (now == null || command == null) return command;
        String who = now.key == null ? "player" : now.key;
        switch (now.module) {
            case "follow":
                return command.equals("follow") ? "follow " + who + (Boolean.TRUE.equals(now.params.get("cover")) ? " cover" : "") : command;
            case "heal":
                return command.equals("heal self") && number(who) > 0 ? "heal " + who : command;
            case "give":
            case "take":
                return command.startsWith(now.module + " ") ? command + " @" + (Boolean.TRUE.equals(now.params.get("everyone")) ? "all" : who) : command;
            default:
                return command;
        }
    }

    /** Siguiendo a otro jugador y ya al lado: el original mide contra P1 y creeria que no puede llegar. */
    public static boolean beside(Object owner) {
        NativeBody body = (NativeBody) owner;
        if (body.call == null || body.snap == null || number(body.call.key) < 1) return false;
        for (Body.Entity entity : body.snap.entities) {
            if (entity.key.equals(body.call.key)) {
                return Math.round(entity.z) == Math.round(body.snap.z) && Math.hypot(entity.x - body.snap.x, entity.y - body.snap.y) <= 3;
            }
        }
        return false;
    }

    // ------------------------------------------------------------------ "esta es mi casa" dicho por otro jugador

    /** Donde esta cada uno de los otros jugadores, segun el ultimo estado (lineas lx_pl1_... de LXNN.addPlaces). */
    private static final class Place {
        double x, y, z;
        Object[] room;
        double[] building;
        String yard = "";
        boolean seen;
    }

    private static final Map<String, Place> PLACES = new java.util.concurrent.ConcurrentHashMap<>();
    private static volatile String lastSpeaker; // "pl1" si lo ultimo que le dijeron fue de otro jugador
    private static Object[] swapped;

    public static void places(Map<String, String> state) {
        if (state == null) return;
        for (int n = 1; n <= 3; n++) {
            String key = "lx_" + KEY + n, at = state.get(key + "_at");
            if (at == null) { PLACES.remove(KEY + n); continue; }
            try {
                String[] xyz = at.split(",");
                Place place = new Place();
                place.x = Double.parseDouble(xyz[0]); place.y = Double.parseDouble(xyz[1]); place.z = Double.parseDouble(xyz[2]);
                place.room = NativeBody.parseRoom(state.getOrDefault(key + "_room", ""));
                place.building = NativeBody.parseBox(state.getOrDefault(key + "_building", ""));
                place.yard = state.getOrDefault(key + "_yard", "");
                place.seen = "1".equals(state.get(key + "_sees"));
                PLACES.put(KEY + n, place);
            } catch (RuntimeException bad) {
                PLACES.remove(KEY + n);
            }
        }
    }

    /**
     * El original nombra un lugar "donde esta parado el jugador", que para el es siempre el jugador 1. Si quien lo
     * pidio fue otro, mientras dura esa cuenta el lugar del jugador es el de quien hablo.
     */
    public static void standAsSpeaker(Object interpreter) {
        swapped = null;
        String who = lastSpeaker;
        Place place = who == null ? null : PLACES.get(who);
        Body.Snapshot snap = ((Interpreter) interpreter).snap;
        if (place == null || snap == null) return;
        swapped = new Object[] { snap, snap.playerX, snap.playerY, snap.playerZ, snap.playerRoom, snap.playerBuilding, snap.playerYard, snap.playerInSight };
        snap.playerX = place.x; snap.playerY = place.y; snap.playerZ = place.z;
        snap.playerRoom = place.room;
        snap.playerBuilding = place.building;
        snap.playerYard = place.yard;
        snap.playerInSight = place.seen;
    }

    public static void standBack(Object interpreter) {
        Object[] was = swapped;
        swapped = null;
        if (was == null) return;
        Body.Snapshot snap = (Body.Snapshot) was[0];
        snap.playerX = (Double) was[1]; snap.playerY = (Double) was[2]; snap.playerZ = (Double) was[3];
        snap.playerRoom = (Object[]) was[4];
        snap.playerBuilding = (double[]) was[5];
        snap.playerYard = (String) was[6];
        snap.playerInSight = (Boolean) was[7];
    }

    // ------------------------------------------------------------------ pensar solo si hay algo nuevo

    /** El juego mando un estado o alguien hablo (lo prenden los patches de BrainLink). */
    public static volatile boolean news = true;
    private static long steppedAt;
    static final long QUIET_MS = 250;

    /** El hilo del cerebro da 10 pasos por segundo e interpreta de nuevo el mismo estado. Sin novedades alcanza con 4. */
    public static boolean nothingNew(Object brain) {
        long now = System.currentTimeMillis();
        if (!news && ((Brain) brain).inFlight == 0 && now - steppedAt < QUIET_MS * lx.nextgennpc.Light.slower()) return true;
        news = false;
        steppedAt = now;
        return false;
    }

    private static java.lang.reflect.Field vectors;

    /** Guarda en la memoria del modelo de significado un vector ya calculado. */
    @SuppressWarnings("unchecked")
    public static void remember(MiniLM meaning, String text, float[] vector) throws ReflectiveOperationException {
        if (vectors == null) {
            vectors = MiniLM.class.getDeclaredField("cache");
            vectors.setAccessible(true);
        }
        java.util.Map<String, float[]> cache = (java.util.Map<String, float[]>) vectors.get(meaning);
        synchronized (cache) { cache.put(text, vector); }
    }
}
