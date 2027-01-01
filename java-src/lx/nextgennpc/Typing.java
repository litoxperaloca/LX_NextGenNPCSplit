package lx.nextgennpc;

import zombie.GameTime;
import zombie.characters.CharacterInputMode;
import zombie.characters.IsoPlayer;
import zombie.characters.component.CharacterInputComponent;
import zombie.core.Core;
import zombie.ui.UITextEntryInterface;

/**
 * Mientras alguien escribe con el teclado, el juego deja de atender dos cosas para todos: el boton de interactuar (puertas,
 * ventanas, cercos, cortinas) y el zoom. En pantalla partida, al que juega con mando se le apagaban sin que el escriba
 * nada. El teclado en pantalla no cambia: ahi el mando esta en la interfaz y el juego ya no le atiende esos botones.
 */
public final class Typing {
    private Typing() {}

    /** Antes de mirar el boton de interactuar de ese jugador: si usa mando, lo que escribe otro no cuenta. */
    public static Object hide(IsoPlayer player) {
        UITextEntryInterface box = Core.currentTextEntryBox;
        if (box == null || !box.isDoingTextEntry() || player.getInputMode() != CharacterInputMode.GAMEPAD) return null;
        Core.currentTextEntryBox = null;
        return box;
    }

    public static void back(Object box) {
        if (box != null && Core.currentTextEntryBox == null) Core.currentTextEntryBox = (UITextEntryInterface) box;
    }

    /** Despues de mirar el zoom: con una caja activa el juego no lo miro para nadie. */
    public static void zoom() {
        UITextEntryInterface box = Core.currentTextEntryBox;
        if (box == null || !box.isEditable() || !box.isDoingTextEntry() || GameTime.isGamePaused()) return;
        IsoPlayer.visitAllPlayersWithComponent(CharacterInputComponent.class, (player, input) -> {
            if (player.getInputMode() != CharacterInputMode.GAMEPAD) return;
            if (input.isZoomInButtonPressed()) Core.getInstance().doZoomScroll(player.getIndex(), -1);
            if (input.isZoomOutButtonPressed()) Core.getInstance().doZoomScroll(player.getIndex(), 1);
        });
    }
}
