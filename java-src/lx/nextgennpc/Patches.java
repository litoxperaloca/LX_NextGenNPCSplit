package lx.nextgennpc;


import llmnpc.LxBody;
import llmnpc.LxRecipes;
import llmnpc.brain.LxBrain;
import me.zed_0xff.zombie_buddy.Patch;
import zombie.characters.IsoGameCharacter;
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

    @Patch(className = "llmnpc.Props", methodName = "scan")
    public static class Furniture {
        @Patch.OnEnter(skipOn = true)
        public static boolean enter(@Patch.Argument(1) IsoGridSquare square, @Patch.Argument(2) StringBuilder out) { return Slow.propsFresh(square, out); }

        @Patch.OnExit
        public static void exit(@Patch.Argument(1) IsoGridSquare square, @Patch.Argument(2) StringBuilder out) { Slow.props(square, out); }
    }

    @Patch(className = "llmnpc.Surroundings", methodName = "scan")
    public static class Scene {
        @Patch.OnEnter(skipOn = true)
        public static boolean enter(@Patch.Argument(0) IsoGameCharacter her, @Patch.Local("lxnnBegan") long began) {
            began = Meter.begin();
            return Slow.sceneFresh(her);
        }

        @Patch.OnExit
        public static void exit(@Patch.Argument(0) IsoGameCharacter her, @Patch.Return(readOnly = false) String text, @Patch.Local("lxnnBegan") long began) {
            text = Slow.scene(her, text);
            Meter.end("alrededores", began);
        }
    }

    // ---- lo que ve de cada zombi (ver Sight)

    @Patch(className = "llmnpc.NpcBody", methodName = "hasClearLine")
    public static class Line {
        @Patch.OnEnter(skipOn = true)
        public static boolean enter(@Patch.This Object self, @Patch.Argument(0) Object who) { return Sight.lineKnown(self, who); }

        @Patch.OnExit
        public static void exit(@Patch.This Object self, @Patch.Argument(0) Object who, @Patch.Return(readOnly = false) boolean clear) { clear = Sight.line(self, who, clear); }
    }

    @Patch(className = "llmnpc.OtherNpcs", methodName = "is")
    public static class Kind {
        @Patch.OnEnter(skipOn = true)
        public static boolean enter(@Patch.Argument(0) Object zombie) { return Sight.kindKnown(zombie); }

        @Patch.OnExit
        public static void exit(@Patch.Argument(0) Object zombie, @Patch.Return(readOnly = false) boolean npc) { npc = Sight.kind(zombie, npc); }
    }

    // ---- lo que corre aunque no haga falta

    @Patch(className = "llmnpc.NpcJobs", methodName = "warmMeaning")
    public static class Recipes {
        @Patch.OnEnter(skipOn = true)
        public static boolean enter() { LxRecipes.warm(); return true; }
    }

    @Patch(className = "llmnpc.BrainLink", methodName = "setState")
    public static class StateArrives {
        @Patch.OnExit
        public static void exit() { LxBrain.news = true; }
    }

    @Patch(className = "llmnpc.BrainLink", methodName = "addChat")
    public static class ChatArrives {
        @Patch.OnExit
        public static void exit() { LxBrain.news = true; }
    }

    @Patch(className = "llmnpc.brain.Brain", methodName = "step")
    public static class Think {
        @Patch.OnEnter(skipOn = true)
        public static boolean enter(@Patch.This Object self) { return LxBrain.nothingNew(self); }
    }

    @Patch(className = "llmnpc.NpcCare", methodName = "watchNeeds")
    public static class Needs {
        @Patch.OnEnter(skipOn = true)
        public static boolean enter() { return Slow.needsJustChecked(); }
    }

    @Patch(className = "llmnpc.brain.MiniLM", methodName = "linear")
    public static class Linear {
        @Patch.OnEnter(skipOn = true)
        public static boolean enter() { return true; }

        @Patch.OnExit
        public static void exit(@Patch.Argument(0) float[] x, @Patch.Argument(1) int rows, @Patch.Argument(2) int in, @Patch.Argument(3) float[] w,
                                @Patch.Argument(4) float[] b, @Patch.Argument(5) int out, @Patch.Return(readOnly = false) float[] result) {
            result = Fast.linear(x, rows, in, w, b, out);
        }
    }

    // ---- medidor, apagado (ver Meter)

    @Patch(className = "llmnpc.brain.MiniLM", methodName = "embed")
    public static class Meaning {
        @Patch.OnEnter
        public static void enter(@Patch.Local("lxnnBegan") long began) { began = Meter.begin(); }

        @Patch.OnExit
        public static void exit(@Patch.Local("lxnnBegan") long began) { Meter.end("significado (otro hilo)", began); }
    }

    /** Lo que cuestan los mods que escuchan eventos de jugador cuando el evento es de ella. */
    @Patch(className = "llmnpc.NpcBody", methodName = "triggerForHer")
    public static class HerEvents {
        @Patch.OnEnter
        public static void enter(@Patch.Local("lxnnBegan") long began) { began = Meter.begin(); }

        @Patch.OnExit
        public static void exit(@Patch.Return boolean hers, @Patch.Local("lxnnBegan") long began) { if (hers) Meter.end("eventos de otros mods con ella", began); }
    }

    @Patch(className = "llmnpc.NpcBody", methodName = "update")
    public static class Body {
        @Patch.OnEnter
        public static void enter(@Patch.Local("lxnnBegan") long began) { began = Meter.begin(); }

        @Patch.OnExit
        public static void exit(@Patch.Local("lxnnBegan") long began) { Meter.end("cuerpo", began); }
    }

    @Patch(className = "llmnpc.NpcBody", methodName = "updateLOS")
    public static class Looks {
        @Patch.OnEnter
        public static void enter(@Patch.Local("lxnnBegan") long began) { began = Meter.begin(); }

        @Patch.OnExit
        public static void exit(@Patch.Local("lxnnBegan") long began) { Meter.end("vista", began); }
    }
}
