package llmnpc;

import java.lang.reflect.Field;
import java.lang.reflect.Method;

import zombie.characters.BodyDamage.BodyDamage;

/**
 * Amy en el piso, con otras reglas: cae al llegar a FLOOR (no a 10), de ahi no baja, nadie la da por perdida por dejarla
 * sola, y se levanta cuando vuelve a RISE. Mientras esta caida se la puede cargar. Cuando se levanta y que la cura lo
 * decide el Lua (LXNN_Down).
 */
public final class LxDown {
    private LxDown() {}

    public static final float FLOOR = 5, RISE = 10;
    private static final long SHAKE_MS = 250;

    /** Apagado queda todo como en el original. Lo pone LXNN_Options. */
    public static volatile boolean on = true;

    private static float riseTo;
    private static long shaken;
    private static boolean broken;
    private static Method startPose, endPose, hide;
    private static Field capped, lastNear;

    private static void open() throws ReflectiveOperationException {
        if (startPose != null) return;
        capped = field("capped");
        lastNear = field("lastNearAt");
        endPose = method("endPose");
        hide = method("hide", boolean.class);
        startPose = method("startPose", String.class);
    }

    private static Field field(String name) throws ReflectiveOperationException {
        Field f = NpcDowned.class.getDeclaredField(name);
        f.setAccessible(true);
        return f;
    }

    private static Method method(String name, Class<?>... types) throws ReflectiveOperationException {
        Method m = NpcDowned.class.getDeclaredMethod(name, types);
        m.setAccessible(true);
        return m;
    }

    private static void fail(Exception e) {
        if (!broken) System.out.println("[LX_NextGenNPCSplit] las caidas quedan como en el original: " + e);
        broken = true;
        on = false;
    }

    /** El original la tumba con menos de 10 y en cada cuadro la sube a 11. true: ya se encargo esto. */
    public static boolean keepAlive(Object body, String why) {
        NpcBody her = (NpcBody) body;
        BodyDamage damage = her.getBodyDamage();
        if (!on || damage == null || her.noDown()) return false;
        boolean killed = her.getHealth() <= 0 || !"health floor".equals(why);
        if (!killed && damage.getHealth() >= FLOOR) return true;
        if (damage.getHealth() < FLOOR) NpcDowned.raise(damage, FLOOR + 0.2F);
        if (her.getHealth() <= 0) her.setHealth(1);
        her.setDeathDragDown(false);
        if (!her.down.active()) her.down.knockOut(why + ", " + (int) FLOOR + "%");
        if ("EndDeath".equals(her.getHitReaction())) her.setHitReaction("");
        return true;
    }

    /** Antes de cada mirada del original: nadie la da por perdida, y si una partida vieja la habia dado, aparece donde cayo. */
    public static void stay(Object downed) {
        if (!on) return;
        NpcDowned down = (NpcDowned) downed;
        if (down.phase == NpcDowned.Phase.UP) return;
        try {
            open();
            lastNear.setDouble(down, NpcDowned.hours());
            if (down.phase == NpcDowned.Phase.GONE) {
                hide.invoke(down, false);
                down.phase = NpcDowned.Phase.DOWN;
                startPose.invoke(down, NpcDowned.lieAction);
                System.out.println("[LX_NextGenNPCSplit] Amy estaba dada por perdida: sigue en el piso donde cayo");
            }
        } catch (ReflectiveOperationException | RuntimeException e) { fail(e); }
    }

    /** Recorrer todos los zombis para que la suelten alcanza con hacerlo 4 veces por segundo, no en cada cuadro. */
    public static boolean justShaken() {
        long now = System.currentTimeMillis();
        if (now - shaken >= 0 && now - shaken < SHAKE_MS) return true;
        shaken = now;
        return false;
    }

    public static float health(Object body) {
        BodyDamage damage = ((NpcBody) body).getBodyDamage();
        return damage == null ? 100 : damage.getHealth();
    }

    public static void heal(Object body, float points) {
        BodyDamage damage = ((NpcBody) body).getBodyDamage();
        if (damage != null && points > 0) NpcDowned.raise(damage, Math.min(100, damage.getHealth() + points));
    }

    /** El original, al levantarla, la sube a 30 y la deja con tope de 50 hasta que duerma en una cama. Aca no. */
    public static boolean rise(Object body) {
        NpcBody her = (NpcBody) body;
        riseTo = RISE;
        try {
            if (!her.down.helpUp()) return false;
            open();
            capped.setBoolean(her.down, false);
            return true;
        } catch (ReflectiveOperationException | RuntimeException e) {
            fail(e);
            return true;
        } finally { riseTo = 0; }
    }

    public static float raiseTo(float wanted) { return riseTo > 0 ? Math.min(wanted, riseTo) : wanted; }

    /** En brazos la dibujan las animaciones de quien la carga: se suelta la pose de estar tirada. */
    public static boolean carried(Object body, boolean now) {
        NpcBody her = (NpcBody) body;
        if (her.down.phase != NpcDowned.Phase.DOWN) return false;
        try {
            open();
            if (now) endPose.invoke(her.down); else startPose.invoke(her.down, NpcDowned.lieAction);
            return true;
        } catch (ReflectiveOperationException | RuntimeException e) {
            fail(e);
            return false;
        }
    }
}
