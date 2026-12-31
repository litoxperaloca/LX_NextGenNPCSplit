package llmnpc;

import java.lang.reflect.Field;
import java.lang.reflect.Method;

import lx.nextgennpc.LXAmy;
import zombie.characters.IsoPlayer;
import zombie.characters.IsoZombie;
import zombie.inventory.InventoryItem;
import zombie.inventory.types.Food;
import zombie.scripting.ScriptManager;
import zombie.scripting.entity.components.crafting.CraftRecipe;
import zombie.scripting.objects.ItemTag;

/** Lo del cuerpo de Amy que necesita ver partes internas del original. */
public final class LxBody {
    private LxBody() {}

    private static final float COVER_TILES = 8;
    private static final float FAR_TILES = 8, PATIENCE = 5;
    private static final long MOST_MS = 180_000;
    private static Field giveSeconds, careHer;
    private static Method craft;
    private static boolean broken;

    /** Cubriendo a alguien, pelea con lo que se le acerque a esa persona, no solo con lo que ya la toca. */
    public static boolean threatToCovered(Object body) {
        if (!LXAmy.isCovering()) return false;
        NpcBody her = (NpcBody) body;
        IsoPlayer covered = LXAmy.players()[0];
        if (covered == null || covered.isDead() || her.holdingBack() || (int) covered.getZ() != (int) her.getZ()) return false;
        var zombies = her.getCell().getZombieList();
        for (int i = 0; i < zombies.size(); i++) {
            IsoZombie zombie = zombies.get(i);
            if (!zombie.isDead() && (int) zombie.getZ() == (int) covered.getZ() && zombie.DistTo(covered) <= COVER_TILES
                && !OtherNpcs.is(zombie) && her.hasClearLine(zombie)) return true;
        }
        return false;
    }

    /** El original abandona una entrega a los 25 s: si la otra persona esta lejos, ese reloj espera a que llegue. */
    public static void patient(Object care) {
        if (broken || LXAmy.handing() < 0 || System.currentTimeMillis() - LXAmy.handingSince() > MOST_MS) return;
        try {
            if (giveSeconds == null) {
                giveSeconds = NpcCare.class.getDeclaredField("giveSeconds");
                careHer = NpcCare.class.getDeclaredField("her");
                giveSeconds.setAccessible(true);
                careHer.setAccessible(true);
            }
            IsoPlayer other = LXAmy.players()[0];
            if (other != null && ((NpcBody) careHer.get(care)).DistTo(other) > FAR_TILES && giveSeconds.getFloat(care) > PATIENCE) {
                giveSeconds.setFloat(care, PATIENCE);
            }
        } catch (ReflectiveOperationException | RuntimeException e) {
            broken = true;
            System.out.println("[LX_NextGenNPCSplit] las entregas lejanas quedan con el limite del original: " + e);
        }
    }

    private static Field bodyCare, careItem;

    /** Entrega esa cosa y no otra del mismo tipo (el original busca por nombre: podia dar la carne cruda). */
    public static void give(Object body, Object item) {
        NpcBody her = (NpcBody) body;
        InventoryItem wanted = (InventoryItem) item;
        her.give(wanted.getType(), false, true, false, 1);
        try {
            if (bodyCare == null) {
                careItem = NpcCare.class.getDeclaredField("item");
                careItem.setAccessible(true);
                bodyCare = NpcBody.class.getDeclaredField("care");
                bodyCare.setAccessible(true);
            }
            Object care = bodyCare.get(her);
            if (careItem.get(care) != null && "giving".equals(her.result())) careItem.set(care, wanted);
        } catch (ReflectiveOperationException | RuntimeException e) {
            System.out.println("[LX_NextGenNPCSplit] sirve por nombre y no por porcion: " + e);
        }
    }

    /** Una olla cocida que se reparte en bowls, o null. */
    static InventoryItem pot(NpcBody her) {
        var items = her.getInventory().getAllRecurse(item -> item instanceof Food food && food.isCooked() && !food.isBurnt() && !food.isRotten()
            && item.hasTag(ItemTag.CAN_BE_DIVIDED_IN_BOWLS));
        return items.isEmpty() ? null : (InventoryItem) items.get(0);
    }

    /** Reparte la olla con la receta del juego (busca los bowls ella misma). false: no hay nada que repartir. */
    public static boolean divide(Object body, int people) {
        try {
            NpcBody her = (NpcBody) body;
            if (pot(her) == null) return false;
            CraftRecipe recipe = ScriptManager.instance.getCraftRecipe(people > 2 ? "Make4Bowls" : "Make2Bowls");
            if (recipe == null) return false;
            if (craft == null) {
                craft = NpcJobs.class.getDeclaredMethod("craft", String.class, int.class, CraftRecipe.class);
                craft.setAccessible(true);
            }
            craft.invoke(her.jobs, "bowls", 1, recipe);
            return true;
        } catch (ReflectiveOperationException | RuntimeException e) {
            System.out.println("[LX_NextGenNPCSplit] no pudo repartir la olla: " + e);
            return false;
        }
    }
}
