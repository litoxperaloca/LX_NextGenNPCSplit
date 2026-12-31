package llmnpc;

import java.io.DataInputStream;
import java.io.DataOutputStream;
import java.io.File;
import java.io.IOException;
import java.lang.reflect.Method;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import llmnpc.brain.LxBrain;
import llmnpc.brain.MiniLM;
import zombie.ZomboidFileSystem;
import zombie.scripting.entity.components.crafting.CraftRecipe;

/**
 * El original calcula en cada partida el significado de todas las recetas (cerca de 0,1 s de procesador por receta) y
 * cada 30 s vuelve a armar la lista en el hilo del juego. Aca se calcula una vez, se guarda en Lua/llmnpc y la
 * proxima partida se lee; si hay recetas nuevas, se calculan solo esas.
 */
public final class LxRecipes {
    private LxRecipes() {}

    static final int MAGIC = 0x4c584d31, SIZE = 384;
    private static boolean started;

    /**
     * Antes de que arranque su cerebro: en modo liviano el modelo que hubiera quedado de otra partida se suelta (90 MB),
     * y fuera de el se descarta el que se dejo sin cargar para que se cree uno de verdad.
     */
    public static void beforeStart() {
        try {
            MiniLM meaning = BrainLink.meaning();
            boolean drop = meaning != null && (lx.nextgennpc.Light.on ? meaning.ready() : meaning == lx.nextgennpc.Light.unloaded);
            if (!drop) return;
            java.lang.reflect.Field field = BrainLink.class.getDeclaredField("meaning");
            field.setAccessible(true);
            field.set(null, null);
            started = false;
        } catch (ReflectiveOperationException | RuntimeException e) {
            System.out.println("[LX_NextGenNPCSplit] el modelo de significado queda como estaba: " + e);
        }
    }

    /** En lugar de NpcJobs.warmMeaning. */
    public static void warm() {
        if (started) return;
        MiniLM meaning = BrainLink.meaning();
        if (meaning == null || !meaning.ready()) return;
        started = true;
        List<CraftRecipe> recipes = NpcJobs.jobRecipes();
        File file = new File(ZomboidFileSystem.instance.getCacheDir() + "/Lua/llmnpc/lx_recetas.bin");
        Thread worker = new Thread(() -> {
            try {
                Method text = NpcJobs.class.getDeclaredMethod("recipeText", CraftRecipe.class);
                text.setAccessible(true);
                List<String> texts = new ArrayList<>();
                for (CraftRecipe recipe : recipes) texts.add((String) text.invoke(null, recipe));
                String done = fill(meaning, texts, file);
                System.out.println("[LX_NextGenNPCSplit] recetas: " + done);
            } catch (Exception e) {
                System.out.println("[LX_NextGenNPCSplit] recetas: " + e + "; se buscan solo por nombre");
            }
        }, "lx-nextgen-recetas");
        worker.setDaemon(true);
        worker.setPriority(Thread.MIN_PRIORITY);
        worker.start();
    }

    /** Deja en la memoria del modelo los vectores de esos textos: los del archivo y, los que falten, calculados. */
    public static String fill(MiniLM meaning, List<String> texts, File file) throws Exception {
        Map<String, float[]> known = read(file), all = new LinkedHashMap<>();
        int fresh = 0;
        for (String text : texts) {
            float[] vector = known.get(text);
            if (vector != null) LxBrain.remember(meaning, text, vector);
            all.put(text, vector);
        }
        for (Map.Entry<String, float[]> e : all.entrySet()) {
            if (e.getValue() != null) continue;
            e.setValue(meaning.vector(e.getKey()));
            if (++fresh % 200 == 0) write(file, all);
        }
        if (fresh > 0) write(file, all);
        return all.size() + " en total, " + fresh + " calculadas ahora";
    }

    static Map<String, float[]> read(File file) {
        Map<String, float[]> out = new LinkedHashMap<>();
        if (!file.isFile()) return out;
        try (DataInputStream in = new DataInputStream(new java.io.BufferedInputStream(Files.newInputStream(file.toPath())))) {
            if (in.readInt() != MAGIC) return out;
            for (int n = in.readInt(); n > 0; n--) {
                String text = in.readUTF();
                float[] vector = new float[SIZE];
                for (int i = 0; i < SIZE; i++) vector[i] = in.readFloat();
                out.put(text, vector);
            }
        } catch (IOException e) {
            out.clear(); // a medio escribir: se calcula de nuevo
        }
        return out;
    }

    static void write(File file, Map<String, float[]> all) throws IOException {
        file.getParentFile().mkdirs();
        File next = new File(file.getPath() + ".tmp");
        try (DataOutputStream out = new DataOutputStream(new java.io.BufferedOutputStream(Files.newOutputStream(next.toPath())))) {
            out.writeInt(MAGIC);
            out.writeInt((int) all.values().stream().filter(v -> v != null).count());
            for (Map.Entry<String, float[]> e : all.entrySet()) {
                if (e.getValue() == null) continue;
                out.writeUTF(e.getKey());
                for (float f : e.getValue()) out.writeFloat(f);
            }
        }
        Files.move(next.toPath(), file.toPath(), StandardCopyOption.REPLACE_EXISTING);
    }
}
