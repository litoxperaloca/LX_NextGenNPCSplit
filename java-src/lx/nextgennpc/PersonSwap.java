package lx.nextgennpc;

import java.lang.instrument.ClassFileTransformer;
import java.lang.instrument.Instrumentation;
import java.lang.reflect.Field;
import java.security.ProtectionDomain;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

import net.bytebuddy.jar.asm.ClassReader;
import net.bytebuddy.jar.asm.ClassVisitor;
import net.bytebuddy.jar.asm.ClassWriter;
import net.bytebuddy.jar.asm.MethodVisitor;
import net.bytebuddy.jar.asm.Opcodes;

/**
 * Cambia en el cuerpo de Amy cada lectura de IsoPlayer.players por LXAmy.players(). Es la misma tecnica que el
 * original usa sobre el motor (NpcWorld.Swap), aca solo sobre tres clases suyas.
 */
public final class PersonSwap implements ClassFileTransformer {
    static final List<String> CLASSES = List.of("llmnpc/NpcBody", "llmnpc/NpcCare", "llmnpc/NpcHands");
    private static final String PLAYER = "zombie/characters/IsoPlayer", ARRAY = "[Lzombie/characters/IsoPlayer;";
    /** Lecturas cambiadas por clase: para el registro y las pruebas. */
    public static final Map<String, Integer> CHANGED = new ConcurrentHashMap<>();

    static void install() {
        try {
            Field field = Class.forName("me.zed_0xff.zombie_buddy.Loader").getDeclaredField("g_instrumentation");
            field.setAccessible(true);
            Instrumentation tools = (Instrumentation) field.get(null);
            tools.addTransformer(new PersonSwap(), true);
            List<Class<?>> loaded = new ArrayList<>();
            for (Class<?> c : tools.getAllLoadedClasses()) if (CLASSES.contains(c.getName().replace('.', '/'))) loaded.add(c);
            if (!loaded.isEmpty()) tools.retransformClasses(loaded.toArray(new Class<?>[0]));
        } catch (Throwable t) {
            System.out.println("[LX_NextGenNPCSplit] Amy sigue tratando solo con el jugador 1: " + t);
        }
    }

    @Override
    public byte[] transform(ClassLoader loader, String name, Class<?> type, ProtectionDomain domain, byte[] code) {
        return name != null && CLASSES.contains(name) ? change(name, code) : null;
    }

    public static byte[] change(String name, byte[] code) {
        try {
            int[] count = {0};
            ClassReader reader = new ClassReader(code);
            ClassWriter writer = new ClassWriter(reader, 0);
            reader.accept(new ClassVisitor(Opcodes.ASM9, writer) {
                @Override
                public MethodVisitor visitMethod(int access, String method, String desc, String signature, String[] exceptions) {
                    return new MethodVisitor(Opcodes.ASM9, super.visitMethod(access, method, desc, signature, exceptions)) {
                        @Override
                        public void visitFieldInsn(int opcode, String owner, String field, String type) {
                            if (opcode == Opcodes.GETSTATIC && owner.equals(PLAYER) && field.equals("players") && type.equals(ARRAY)) {
                                super.visitMethodInsn(Opcodes.INVOKESTATIC, "lx/nextgennpc/LXAmy", "players", "()" + ARRAY, false);
                                count[0]++;
                            } else {
                                super.visitFieldInsn(opcode, owner, field, type);
                            }
                        }
                    };
                }
            }, 0);
            CHANGED.put(name, count[0]);
            System.out.println("[LX_NextGenNPCSplit] " + name + ": " + count[0] + " lecturas del jugador 1 pasan por LXAmy");
            return count[0] == 0 ? null : writer.toByteArray();
        } catch (Throwable t) {
            System.out.println("[LX_NextGenNPCSplit] no pude cambiar " + name + ": " + t);
            return null;
        }
    }
}
