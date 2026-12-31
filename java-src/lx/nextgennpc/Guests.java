package lx.nextgennpc;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.IdentityHashMap;
import java.util.Locale;
import java.util.Set;

import llmnpc.NpcBody;
import se.krka.kahlua.integration.LuaCaller;
import se.krka.kahlua.vm.ChunkOrigin;
import se.krka.kahlua.vm.LuaClosure;
import zombie.Lua.Event;
import zombie.Lua.LuaManager;
import zombie.characters.IsoPlayer;
import zombie.core.logger.ExceptionLogger;
import zombie.gameStates.ChooseGameInfo;
import zombie.inventory.InventoryItem;
import zombie.inventory.types.HandWeapon;

/**
 * Los otros mods y Amy. Para el juego ella es un jugador mas, asi que cada funcion que un mod engancha a
 * OnPlayerUpdate corre tambien para ella, en cada cuadro. Casi todas son cosas de quien juega (interfaz, necesidades,
 * modos de juego) que en ella no sirven. Aca esas no corren cuando el evento es de ella.
 *
 * Siguen corriendo: el juego, NextGen NPC, los mods que lo requieren (personajes) y los que se anoten en las opciones.
 * Gunworks corre solo mientras ella tiene un arma de fuego en la mano: el original esta probado con el.
 * Los eventos que no son de cada cuadro (un golpe, cambiarse de ropa) quedan como estaban.
 *
 * Reemplaza a NpcBody.triggerForHer, que ademas armaba dos textos por funcion en cada llamada.
 */
public final class Guests {
    private Guests() {}

    private static final Set<String> HOT = Set.of("OnPlayerUpdate", "OnPlayerMove");
    private static final Set<String> WITH_A_GUN = Set.of("swmg");
    private static final String FRAMEWORK = "llmnpc", OWN = "lx_nextgennpcsplit";
    private static final byte RUN = 0, SKIP = 1, GUN = 2;
    private static final long GUN_LINGER_MS = 1500;

    private static boolean filter = true, broken;
    private static Set<String> keep = Set.of();
    private static final IdentityHashMap<LuaClosure, Byte> RULES = new IdentityHashMap<>();
    private static final HashMap<String, Byte> BY_MOD = new HashMap<>();
    private static long gunUntil;
    public static long ran, skipped;

    /** on: filtrar. kept: ids de mods que igual corren para ella, separados por coma. */
    public static void configure(boolean on, String kept) {
        Set<String> ids = new HashSet<>();
        for (String id : (kept == null ? "" : kept).split("[,;\\s]+")) if (!id.isBlank()) ids.add(clean(id));
        filter = on;
        keep = ids;
        RULES.clear();
        BY_MOD.clear();
    }

    public static boolean active() { return !broken; }

    private static String clean(String modId) { return modId.replace("\\", "").trim().toLowerCase(Locale.ROOT); }

    /** true: el evento era de ella y ya se atendio. */
    public static boolean dispatch(Event event, LuaCaller caller, Object[] args) {
        if (args == null || event == null) return false;
        IsoPlayer her = null;
        for (Object arg : args) {
            if (arg instanceof NpcBody) { her = (IsoPlayer) arg; break; }
        }
        if (her == null || event.callbacks.isEmpty()) return false;
        long began = Meter.begin();
        try {
            run(event, caller, args, filter && HOT.contains(event.name), her);
        } catch (Throwable t) {
            broken = true;
            System.out.println("[LX_NextGenNPCSplit] los otros mods vuelven a correr para ella como en el original: " + t);
            return false;
        }
        if (began != 0) Meter.end("eventos con ella", began);
        return true;
    }

    private static void run(Event event, LuaCaller caller, Object[] args, boolean hot, IsoPlayer her) {
        ArrayList<LuaClosure> list = event.callbacks;
        boolean gun = hot && holdsGun(her);
        for (int i = 0; i < list.size(); i++) {
            LuaClosure callback = list.get(i);
            if (hot) {
                byte rule = rule(callback);
                if (rule == SKIP || rule == GUN && !gun) { skipped++; continue; }
            }
            try {
                caller.protectedCallVoid(LuaManager.thread, callback, args);
            } catch (Exception e) {
                ExceptionLogger.logException(e);
            }
            ran++;
            if (i >= list.size() || list.get(i) != callback) i--; // se saco de la lista mientras corria
        }
    }

    private static boolean holdsGun(IsoPlayer her) {
        InventoryItem held = her.getPrimaryHandItem();
        long now = Slow.clock.getAsLong();
        if (held instanceof HandWeapon weapon && weapon.isRanged()) gunUntil = now + GUN_LINGER_MS;
        return now < gunUntil; // un momento mas despues de guardarla, para que el mod deje todo en orden
    }

    private static byte rule(LuaClosure callback) {
        Byte known = RULES.get(callback);
        if (known != null) return known;
        ChunkOrigin origin = callback.prototype == null ? null : callback.prototype.origin;
        String mod = origin == null ? null : origin.modId();
        byte rule = RUN; // sin mod: es del juego
        if (mod != null && !mod.isBlank()) {
            String id = clean(mod);
            Byte byMod = BY_MOD.get(id);
            if (byMod == null) {
                byMod = ruleFor(id, mod);
                BY_MOD.put(id, byMod);
                if (byMod != RUN) System.out.println("[LX_NextGenNPCSplit] " + mod + (byMod == GUN
                    ? ": sus funciones por cuadro corren para ella solo con un arma de fuego en la mano"
                    : ": sus funciones por cuadro no corren para ella (opciones de LX NextGen NPC para cambiarlo)"));
            }
            rule = byMod;
        }
        if (RULES.size() > 4096) RULES.clear();
        RULES.put(callback, rule);
        return rule;
    }

    private static byte ruleFor(String id, String mod) {
        if (keep.contains(id) || id.equals(FRAMEWORK) || id.startsWith(FRAMEWORK + "_") || id.equals(OWN) || needsFramework(mod)) return RUN;
        return WITH_A_GUN.contains(id) ? GUN : SKIP;
    }

    /** Un mod que requiere NextGen NPC (un personaje, este mismo mod) esta hecho para ella. */
    private static boolean needsFramework(String mod) {
        try {
            ChooseGameInfo.Mod info = ChooseGameInfo.getModDetails(mod.replace("\\", ""));
            ArrayList<String> needs = info == null ? null : info.getRequire();
            if (needs != null) for (String need : needs) if (clean(need).equals(FRAMEWORK)) return true;
        } catch (Throwable unknown) {
            // sin datos del mod: se trata como cualquier otro
        }
        return false;
    }
}
