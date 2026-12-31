package lx.nextgennpc;


import llmnpc.LxBody;
import llmnpc.brain.LxBrain;
import me.zed_0xff.zombie_buddy.Patch;
import zombie.characters.IsoPlayer;
import zombie.iso.IsoGridSquare;

/** Patches de ZombieBuddy sobre las clases de NextGen NPC. Los advices solo delegan. */
public final class Patches {
    private Patches() {}

    // ---- el cerebro: mas de un jugador (ver LxBrain)

    @Patch(className = "llmnpc.brain.Narrator", methodName = "systemPrompt")
    public static class Rules {
        @Patch.OnExit
        public static void exit(@Patch.Return(readOnly = false) String text) { text = LxBrain.rules(text); }
    }

    @Patch(className = "llmnpc.brain.Contract", methodName = "validateStep")
    public static class StepExtras {
        @Patch.OnExit
        public static void exit(@Patch.Argument(0) Object raw, @Patch.Return Object[] result) { LxBrain.extras(raw, result); }
    }

    @Patch(className = "llmnpc.brain.Handles", methodName = "see")
    public static class SeePerson {
        @Patch.OnEnter
        public static void enter(@Patch.This Object self, @Patch.Argument(0) Object entity) { LxBrain.keepNumber(self, entity); }
    }

    @Patch(className = "llmnpc.brain.Interpreter", methodName = "spoken")
    public static class SayNames {
        @Patch.OnEnter
        public static void enter(@Patch.This Object self, @Patch.Argument(value = 0, readOnly = false) String text) { text = LxBrain.names(self, text); }
    }

    @Patch(className = "llmnpc.brain.Brain", methodName = "onPlayerSpoke")
    public static class WhoSpoke {
        @Patch.OnEnter
        public static void enter(@Patch.This Object self, @Patch.Argument(value = 0, readOnly = false) String who,
                                 @Patch.Argument(value = 1, readOnly = false) String text) {
            String[] said = LxBrain.speaker(self, who, text);
            who = said[0];
            text = said[1];
        }

        @Patch.OnExit
        public static void exit(@Patch.This Object self) { LxBrain.spoke(self); }
    }

    @Patch(className = "llmnpc.brain.NativeBody", methodName = "start")
    public static class OrderStarts {
        @Patch.OnEnter
        public static void enter(@Patch.Argument(0) Object call) { LxBrain.begin(call); }

        @Patch.OnExit(onThrowable = Throwable.class)
        public static void exit() { LxBrain.done(); }
    }

    @Patch(className = "llmnpc.brain.NativeBody", methodName = "send")
    public static class OrderSent {
        @Patch.OnEnter
        public static void enter(@Patch.Argument(value = 0, readOnly = false) String command) { command = LxBrain.complete(command); }
    }

    @Patch(className = "llmnpc.brain.NativeBody", methodName = "watchFollow")
    public static class FollowOther {
        @Patch.OnEnter(skipOn = true)
        public static boolean enter(@Patch.This Object self) { return LxBrain.beside(self); }
    }

    // ---- el cuerpo: cubrir y entregar (ver LxBody)

    @Patch(className = "llmnpc.NpcBody", methodName = "zombieOnPlayer")
    public static class CoverRestrained {
        @Patch.OnExit
        public static void exit(@Patch.This Object self, @Patch.Return(readOnly = false) boolean fight) { fight = fight || LxBody.threatToCovered(self); }
    }

    @Patch(className = "llmnpc.NpcBody", methodName = "shouldEngage")
    public static class CoverEngage {
        @Patch.OnExit
        public static void exit(@Patch.This Object self, @Patch.Return(readOnly = false) boolean fight) { fight = fight || LxBody.threatToCovered(self); }
    }

    @Patch(className = "llmnpc.NpcCare", methodName = "steerGive")
    public static class GiveFar {
        @Patch.OnEnter
        public static void enter(@Patch.This Object self) { LxBody.patient(self); }
    }

    @Patch(className = "llmnpc.NpcCare", methodName = "steerTake")
    public static class TakeFar {
        @Patch.OnEnter
        public static void enter(@Patch.This Object self) { LxBody.patient(self); }
    }

    // ---- las busquedas pesadas (ver Slow)

    @Patch(className = "llmnpc.NpcBody", methodName = "utilities")
    public static class Utilities {
        @Patch.OnEnter(skipOn = true)
        public static boolean enter(@Patch.This Object self) { return Slow.utilitiesFresh((IsoPlayer) self); }

        @Patch.OnExit
        public static void exit(@Patch.This Object self, @Patch.Return(readOnly = false) String text) { text = Slow.utilities((IsoPlayer) self, text); }
    }

    @Patch(className = "llmnpc.Surroundings", methodName = "water")
    public static class Water {
        @Patch.OnEnter(skipOn = true)
        public static boolean enter(@Patch.Argument(1) IsoGridSquare square, @Patch.Argument(2) StringBuilder out) { return Slow.waterFresh(square, out); }

        @Patch.OnExit
        public static void exit(@Patch.Argument(1) IsoGridSquare square, @Patch.Argument(2) StringBuilder out) { Slow.water(square, out); }
    }

    @Patch(className = "llmnpc.Surroundings", methodName = "fuel")
    public static class Fuel {
        @Patch.OnEnter(skipOn = true)
        public static boolean enter(@Patch.Argument(1) IsoGridSquare square, @Patch.Argument(2) StringBuilder out) { return Slow.fuelFresh(square, out); }

        @Patch.OnExit
        public static void exit(@Patch.Argument(1) IsoGridSquare square, @Patch.Argument(2) StringBuilder out) { Slow.fuel(square, out); }
    }
}
