package lx.nextgennpc;

/** Lo llama ZombieBuddy al cargar el jar, antes de aplicar los patches. */
public final class Main {
    private Main() {}

    /**
     * Clases del juego que se tocan. Cargadas de antes, ZombieBuddy las rehace y listo; si la primera vez que se carga una es
     * mientras rehace otra (IsoPlayer arrastra a ChatElement), se le escapa y el parche no se aplica, sin ningun aviso.
     */
    static final String[] GAME = { "zombie.characters.IsoPlayer", "zombie.chat.ChatElement", "zombie.ui.UIManager" };

    public static void main(String[] args) {
        for (String name : GAME) {
            try { Class.forName(name, false, Main.class.getClassLoader()); }
            catch (ClassNotFoundException | LinkageError e) { System.out.println("[LX_NextGenNPCSplit] no esta " + name + ": " + e); }
        }
        PersonSwap.install();
        llmnpc.brain.LxBrain.teachSteps();
    }
}
