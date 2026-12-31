package lx.nextgennpc;

/** Lo llama ZombieBuddy al cargar el jar, antes de aplicar los patches. */
public final class Main {
    private Main() {}

    public static void main(String[] args) {
        PersonSwap.install();
        llmnpc.brain.LxBrain.teachSteps();
    }
}
