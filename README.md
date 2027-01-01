<p align="center"><a href="https://github.com/litoxperaloca/LX_NextGenNPCSplit"><img src=".github/img/portada.en.jpg" alt="NextGen NPC Split. Amy cooks for both of you." width="100%"></a></p>

<p align="center">
  <a href="https://github.com/litoxperaloca/LX_NextGenNPCSplit/archive/refs/heads/main.zip"><img src=".github/img/b-zip.en.svg" alt="Download ZIP"></a>
  <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3863417760"><img src=".github/img/b-orig.en.svg" alt="Original mod"></a>
  <a href="#mods"><img src=".github/img/b-todos.en.svg" alt="All LX mods"></a>
</p>

<div align="center">

**English** · [Español](README.es.md) · [Русский](README.ru.md)

`Project Zomboid B42.21+` · `v0.7.2` · `CC0` · [What's new](CHANGELOG.md)

</div>

# LX NextGen NPC Split-Screen + Gamepad

[NextGen NPC](https://steamcommunity.com/sharedfiles/filedetails/?id=3863417760) gives you a companion run by a language model. It was made for one person with a mouse: player 2 does not exist for her, and with a controller you cannot even recruit her. This mod fixes both, and makes her lighter for modest PCs.

<table>
  <tr>
    <td width="33%" valign="top">Either of you can talk to her or send her to cover or heal the other.</td>
    <td width="33%" valign="top">Orders and chat from the emote wheel, each on their own half.</td>
    <td width="33%" valign="top">She no longer leaves player 1 when player 2 dies.</td>
  </tr>
</table>

> [!NOTE]
> **First version.** Tested with the game's Lua engine, the real NextGen NPC code and two simulated controllers, outside the game. If something looks wrong in a real game, open an issue.

<h3><img src=".github/img/t-hace.en.svg" alt="What it does" width="100%"></h3>

### For both of you

- **She knows there are two of you.** Either can talk to her, tell her to go with the other and cover them, have her carry something over, heal and be healed. When she cooks, she serves a plate to everyone in the building or nearby.
- **"This is my home" works for either player.** She takes the house, room and yard of whoever said it.
- **She does not leave player 1 when player 2 dies.**
- **Player 2's half stays clean.** Together, what she says shows only for player 1. Apart, each sees their own.
- **Each in their half.** Windows, notices and dialogs open on the side of whoever asked. It all fits in half of a 1280 × 720 screen.

### Amy

- **A wheel of her own.** Orders, where she is, quick messages, talking, health, fighting, her windows. Comma opens it on the keyboard; with a controller it is under her name in the gesture wheel (D-pad down), with the on-screen keyboard to talk to her.
- **Down is not dead.** She falls at 5 health and goes no lower. Bandages, medicine and rest get her up at 10, and you can carry her (over the shoulder with the mod [Yo Te Llevo](https://steamcommunity.com/sharedfiles/filedetails/?id=3862112484), dragging her without it).
- **"Take us to the police station."** She goes ahead by the streets to the nearest of eleven kinds of place, and waits when you fall behind. In a vehicle she points the way with an arrow.

### Lighter

- **Much lighter.** Each task runs only when it is needed. Her Lua went from 0.6–1.7 ms to 0.1 ms per frame, and a 50 ms stutter while walking outdoors is gone (i5-4440, measured outside the game).
- **Other mods stop running for her on every frame.** To the game she is one more player. Gunworks still runs while she holds a firearm.
- **Nothing of NextGen NPC is redistributed.** Its files are read from your installed copy and patched in memory. If an update changes a snippet, that patch is skipped and you are told on screen.

<h3><img src=".github/img/t-instalar.en.svg" alt="Installing" width="100%"></h3>

**Needs:** [ZombieBuddy](https://steamcommunity.com/sharedfiles/filedetails/?id=3619862853), [NextGen NPC Framework](https://steamcommunity.com/sharedfiles/filedetails/?id=3863417760), [NextGen NPC - Amy](https://steamcommunity.com/sharedfiles/filedetails/?id=3863419240) or another character.

1. **Get the ZIP.** It is not on Steam yet: [download it here](https://github.com/litoxperaloca/LX_NextGenNPCSplit/archive/refs/heads/main.zip), unzip it and copy the folder to your mods, as explained below. On Steam, subscribe to [ZombieBuddy](https://steamcommunity.com/sharedfiles/filedetails/?id=3619862853), [NextGen NPC Framework](https://steamcommunity.com/sharedfiles/filedetails/?id=3863417760) and [NextGen NPC - Amy](https://steamcommunity.com/sharedfiles/filedetails/?id=3863419240).
2. **Put LX below.** Under **Mods** in the main menu, enable them all and keep this one after ZombieBuddy, NextGen NPC Framework and NextGen NPC - Amy. `mod.info` already declares it. Enabling it once covers every player. Saves keep their own list: change it there too.
3. **Say yes to ZombieBuddy.** The first time, it asks whether it can load the Java part of this mod. That is normal: until you approve it, nothing is loaded.

The language model is the one you set in NextGen NPC's own options.

<details>
<summary><b>Installing by hand</b></summary>

1. Download [the ZIP](https://github.com/litoxperaloca/LX_NextGenNPCSplit/archive/refs/heads/main.zip) and unzip it.
2. Rename the folder `LX_NextGenNPCSplit-main` to `LX_NextGenNPCSplit` and copy it into your mods folder:
   - Windows: `C:\Users\<you>\Zomboid\mods\`
   - Linux: `~/Zomboid/mods/`
   - macOS: `~/Library/Application Support/Zomboid/mods/`
3. The result must be `...\Zomboid\mods\LX_NextGenNPCSplit\42\mod.info`. Start the game, open **Mods** and enable it.

</details>

<h3><img src=".github/img/t-opciones.en.svg" alt="Options" width="100%"></h3>

Main menu > Options > Mods > **LX NextGen NPC**

- **She joins without asking**, on by default: she waits inside her house, unlocks the door once a few zombies are down, and joins whoever comes in. Off, she comes out to fight and asks your name and whether she may come, once every zombie at her house is dead, as in the original.
- **Start next door to Amy**: the list of places to start has "Brandenburg, next door to Amy", for a new game or a new character. Once she travels with you, a new character can also start "Beside Amy".
- **Who sees her on the screen**: together only player 1 (default), always both, or always only player 1.
- **When someone dies and comes back**: Amy stays with you, and the new character is a friend of the one who died (default), with a walkie-talkie on her channel. Or the same person looking different, as in the original.
- **Key for her wheel**: comma by default. The original chat key (G) is off unless you tick its option, because it clashes with other mods.
- **She falls at 5 health and gets up at 10**, on by default. Off: the original rules.
- **Her gun**: she gets a pistol, two magazines and a box of rounds, with Aiming 3 and Reloading 3. She draws it by herself when in trouble (default), only when told, or gets none.
- **Quick messages to Amy**: 62 ready-made lines by topic (help, the other player, the base, gear, food, health, vehicle and gas, her past, what she wants). They are in her wheel, in her chat menu and on right-click.
- **Amy has wishes of her own**, on by default: one thing at a time that she wants for herself, out of her story. She brings it up, looks for it when it is quiet, and trusts you more when it comes true.
- **Compact chat**, in split screen by default: a narrow strip that shows only what is being said and goes away by itself. It opens from her wheel; history, settings and quick orders are in its menu.
- **Light mode**, off by default: for PCs with little memory. She does not keep her own piece of the map loaded, the meaning model is not loaded (90 MB less) and she looks around half as often. Applies the next time you load a game.
- **Other mods do not run for her every frame**, on by default.
- **Mods that run for her anyway**: ids separated by commas, for a mod that must act on her every frame.

### Known limits

- It does not work with four local players: her body uses the fourth slot.
- Dressing her by dragging your own clothes, moving a time already on her schedule and hiding the home area on the map are still mouse only.
- The live view needs one person at the PC.
- Carried, she cannot be put in a vehicle.
- The plan, looking at the screen and going through the bags need a local OpenAI-compatible server that answers to the model names `bueno` and `profundo`. They never go to an internet endpoint.

<a name="mods"></a>

<h3><img src=".github/img/t-suite.en.svg" alt="More mods for two" width="100%"></h3>

**Mods ask for “the player”. Player 1 always answers.** Split-screen is the mode that carries the most bugs in stable B42, and the mods worth playing with are built for singleplayer or online. On a gamepad it is worse: the new aiming will not even let you shoot a zombie on the ground. The LX mods close that gap. Each one stands alone: install only what you need.

<p align="center">
<a href="https://github.com/litoxperaloca/LX_SplitAim"><img src=".github/img/m-split-aim.jpg" alt="Split Aim. Hit the one crawling at your feet again." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_BanditsSplit"><img src=".github/img/m-bandits-split.jpg" alt="Bandits Split. Bandits finally know there are two of you." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_Extraction_mode_Splitscreen_gamepad"><img src=".github/img/m-extraction.jpg" alt="Extraction Mode. Two go in. Two come out." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_TaxiDriver"><img src=".github/img/m-taxi-driver.jpg" alt="Taxi Driver. Call a cab in the middle of the apocalypse." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_JUAN_DE_LOS_MUERTOS"><img src=".github/img/m-juan-de-los-muertos.jpg" alt="Juan de los Muertos. We kill your loved ones. How may I help you?" width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_ALifeSplit"><img src=".github/img/m-a-life-split.jpg" alt="A-Life Split. NPCs see both of you. And act on it." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_CoopFixes"><img src=".github/img/m-coop-fixes.jpg" alt="Co-op Fixes. The one to install first." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_HeliPackSplit"><img src=".github/img/m-heli-pack.jpg" alt="Heli Pack Split. Player 2 gets to fly too." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_JOYRIDE"><img src=".github/img/m-joyride.jpg" alt="Joyride Split. One drives. The other shoots from the roof." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand"><img src=".github/img/m-companion-command.jpg" alt="Companion Command. A squad for each of you." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_CONTEXTMENU_BUILDING"><img src=".github/img/m-quick-build.jpg" alt="Quick Build. Build without opening the giant window." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_WELCOME_PACKAGE"><img src=".github/img/m-starter-kit.jpg" alt="Starter Kit. Shotgun, machete and backpack from minute one." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_SKILLS_IMPROVE"><img src=".github/img/m-skills-boost.jpg" alt="Skills Boost. Start fighting, not grinding." width="15%"></a>
<img src=".github/img/m-nextgen-npc-aca.jpg" alt="NextGen NPC Split. Amy cooks for both of you." width="15%">
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_Living_NPC"><img src=".github/img/m-living-npc.jpg" alt="Living NPC Split. Two families. One screen." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_ReviveFriend"><img src=".github/img/m-revive-friend.jpg" alt="Revive Friend Split. One button to get your friend back up." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_YoTeLlevo"><img src=".github/img/m-yo-te-llevo.jpg" alt="Yo Te Llevo Split. Leg wound? Get on my shoulder." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_LAST_HOSPITAL"><img src=".github/img/m-last-hospital.jpg" alt="Last Hospital Split. One story, told to both of you." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_Stay-With-Me"><img src=".github/img/m-stay-with-me.jpg" alt="Stay With Me Split. She stays with both of you." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_GirlfriendMod"><img src=".github/img/m-girlfriend.jpg" alt="Girlfriend Mod Split. One partner each. Nobody shares." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_TheodoreSplit"><img src=".github/img/m-theodore.jpg" alt="Theodore Split. Your son finally sees both of you." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_NPCBasesSplit"><img src=".github/img/m-npc-bases.jpg" alt="NPC Bases Split. The map keeps filling up as you travel." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_HydeCoSplit"><img src=".github/img/m-underground.jpg" alt="Knox Underground Split. Go down together. One mask each." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_TEXTURE_OPTIMIZER"><img src=".github/img/m-texture-optimizer.jpg" alt="Texture Optimizer. A car shows up and the screen doesn’t freeze." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_GunworksSplit"><img src=".github/img/m-gunworks.jpg" alt="Gunworks Split. The grenade lands where you aim." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_LifestyleSplit"><img src=".github/img/m-lifestyle.jpg" alt="Lifestyle Split. Dance together. The world already ended." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_RasBodySplit"><img src=".github/img/m-ras-body.jpg" alt="ra’s Body Split. Player 2 comes back just as you left them." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_BanditsVehiclesExp"><img src=".github/img/m-bandits-vehicles.jpg" alt="Bandits Vehicles Split. They come by car. And now for both of you." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_BetterPerformanceOnLowPCs"><img src=".github/img/m-low-pc.jpg" alt="Better Performance. Don’t let the body pile slow you down." width="15%"></a>
<a href="https://github.com/litoxperaloca/LX_SPLITSCREEN_PERFORMANCE"><img src=".github/img/m-split-performance.jpg" alt="Split-Screen Performance. The game paints everything twice. This mod spreads it out." width="15%"></a>
</p>

<details>
<summary><b>What each one does</b></summary>

- [LX Split Aim](https://github.com/litoxperaloca/LX_SplitAim). Hit the one crawling at your feet again.
- [LX Bandits Split-Screen Fix](https://github.com/litoxperaloca/LX_BanditsSplit). Bandits finally know there are two of you.
- [LX Extraction Mode Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_Extraction_mode_Splitscreen_gamepad). Two go in. Two come out.
- [LX Taxi Driver](https://github.com/litoxperaloca/LX_TaxiDriver). Call a cab in the middle of the apocalypse.
- [LX Juan de los Muertos](https://github.com/litoxperaloca/LX_JUAN_DE_LOS_MUERTOS). We kill your loved ones. How may I help you?
- [LX A-Life Split-Screen Fix](https://github.com/litoxperaloca/LX_ALifeSplit). NPCs see both of you. And act on it.
- [LX Coop Fixes](https://github.com/litoxperaloca/LX_CoopFixes). The one to install first.
- [LX Heli Pack Split-Screen Fix](https://github.com/litoxperaloca/LX_HeliPackSplit). Player 2 gets to fly too.
- [LX Joyride Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_JOYRIDE). One drives. The other shoots from the roof.
- [LX Companion Command Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand). A squad for each of you.
- [LX Split-Screen Quick Build](https://github.com/litoxperaloca/LX_SPLITSCREEN_CONTEXTMENU_BUILDING). Build without opening the giant window.
- [LX Split-Screen Welcome Package](https://github.com/litoxperaloca/LX_SPLITSCREEN_WELCOME_PACKAGE). Shotgun, machete and backpack from minute one.
- [LX Split-Screen Skills Boost](https://github.com/litoxperaloca/LX_SPLITSCREEN_SKILLS_IMPROVE). Start fighting, not grinding.
- [LX Living NPC Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_Living_NPC). Two families. One screen.
- [LX Revive Friend Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_ReviveFriend). One button to get your friend back up.
- [LX Yo Te Llevo Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_YoTeLlevo). Leg wound? Get on my shoulder.
- [LX Last Hospital Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_LAST_HOSPITAL). One story, told to both of you.
- [LX Stay With Me Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_Stay-With-Me). She stays with both of you.
- [LX Girlfriend Mod Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_GirlfriendMod). One partner each. Nobody shares.
- [LX Theodore Split-Screen Fix](https://github.com/litoxperaloca/LX_TheodoreSplit). Your son finally sees both of you.
- [LX NPC Bases Split-Screen Fix](https://github.com/litoxperaloca/LX_NPCBasesSplit). The map keeps filling up as you travel.
- [LX HydeCo Underground Split-Screen Fix](https://github.com/litoxperaloca/LX_HydeCoSplit). Go down together. One mask each.
- [LX Split-Screen Texture Optimizer](https://github.com/litoxperaloca/LX_SPLITSCREEN_TEXTURE_OPTIMIZER). A car shows up and the screen doesn’t freeze.
- [LX Gunworks Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_GunworksSplit). The grenade lands where you aim.
- [LX Lifestyle Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_LifestyleSplit). Dance together. The world already ended.
- [LX ra's Body Mod Split-Screen Fix](https://github.com/litoxperaloca/LX_RasBodySplit). Player 2 comes back just as you left them.
- [LX Bandits Vehicles Split-Screen + Gamepad](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_BanditsVehiclesExp). They come by car. And now for both of you.
- [LX Better Performance on Low PCs](https://github.com/litoxperaloca/LX_BetterPerformanceOnLowPCs). Don’t let the body pile slow you down.
- [LX Split-Screen Performance](https://github.com/litoxperaloca/LX_SPLITSCREEN_PERFORMANCE). The game paints everything twice. This mod spreads it out.

</details>

Found a bug? [Tell me here](https://github.com/litoxperaloca/LX_NextGenNPCSplit/issues) and attach the end of your `console.txt` file.

If these mods made your co-op run work, you can buy me a coffee.

<a href="https://ko-fi.com/T2O829VMQJ"><img src=".github/img/b-cafe.en.svg" alt="Buy me a coffee"></a>

### License

**CC0 1.0 Universal**, public domain. Do whatever you want with it: copy it, change it, put it in a modpack, publish it, sell it. No permission needed, no credit required (though it is always welcome). See [`LICENSE`](LICENSE).

How it is built, for anyone reading the code: [in Spanish](README.es.md).

<p align="center"><sub>Mods made by <a href="https://github.com/litoxperaloca">litoxperaloca</a>, not affiliated with The Indie Stone. Project Zomboid is theirs, and each original mod belongs to its author.</sub></p>
