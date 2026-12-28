# BigWigs
BigWigs is a World of Warcraft AddOn to predict certain AI behaviour to improve the players performance.<br>
This Modification is built for Patch 1.12.1

## Requirements
| What | Needed for | Without it |
|---|---|---|
| WoW 1.12.1 client (OctoWoW) | everything | - |
| `tools\link-lod-addons.bat` run once, **or** DucielPerf 0.9.28+ with "Nested addon folders" on (see below) | every raid and dungeon boss module | no boss timers or warnings in raids; BigWigs shows a warning popup at login |
| [DucielPerf DLL](https://git.duciel.dev/duciel/DucielPerf), **2.0 or newer recommended**, with its `models` module on (default) | danger areas drawn in the world: bombs, novas, breath cones, ground fire... (see [Area drawings](https://git.duciel.dev/duciel/DucielPerf/wiki/Area-drawings)), icons over mobs and players, exact distances | BigWigs works normally, nothing is drawn in the world. An older version works too, with less ([below](#older-versions-of-ducielperf)) |
| [ClassicAPI DLL](https://github.com/brues-code/ClassicAPI), **1.17.9 or newer recommended**; [update DucielPerf first](#older-versions-of-ducielperf) | the textures of the drawings on the ground with a DucielPerf before 2.0 (see below); raid marks in the bars and messages, and mobs followed more closely | BigWigs works, with less detail |
| [SuperWoW](https://github.com/balakethelock/SuperWoW) | exact cast detection: breath cones, Whirlwinds, Razorgore's egg count, click-to-target bars, vulnerability bars with raid marks | those features fall back to the combat log or are skipped |

Download DucielPerf from its [releases](https://git.duciel.dev/duciel/DucielPerf/releases) and follow its README to install it. Everything that uses a DLL checks for it first: nothing errors when it is missing.

### Older versions of DucielPerf
**Before 2.0, the drawings on the ground can crash the game** when ClassicAPI is missing or older than 1.17.9: the game refuses the textures they use. DucielPerf 2.0 fixes it.

**Update DucielPerf first, or both together, never ClassicAPI alone**: with DucielPerf 1.0.1 and ClassicAPI 1.27.1, the game froze while entering the world, 3 times out of 3 on a test client. Other pairs of versions were not checked for this.

BigWigs tells you once at login, in the chat, when your DucielPerf is older than 2.0.

What each version adds, if you keep an older one:

| DucielPerf | Adds |
|---|---|
| 0.9.27 | danger areas (0.9.39: cones turn with the boss, areas sit exactly on the spell) |
| 0.9.28 | "Nested addon folders" |
| 1.1 | the sheltered / exposed sign during Chromaggus's breaths |
| 1.2 | spell icons over mobs and players (1.4: with the time left) |
| 1.3 | the proximity window without UnitXP_SP3, raid marks that spare the mobs already marked |
| 2.0 | lines on the ground (Buru, Ezzel), the roles set for the group |

## How to install
Clone https://git.duciel.dev/duciel/Bigwigs.git into your WoW/Interface/AddOns folder as "BigWigs" (or download the repository archive and rename the directory to "BigWigs").

Then make the raid modules visible to the game, either way:
- with the DucielPerf DLL 0.9.28 or newer: turn on **"Nested addon folders"** (settings window, Features tab, or `nestedaddons=1` in `ducielperf.cfg`), then log out to the login screen and back in. Nothing else to run. See [Nested addons](https://git.duciel.dev/duciel/DucielPerf/wiki/Nested-addons).
- without it: **double-click `tools\link-lod-addons.bat`** once and restart the game. It needs no admin rights and no PowerShell; run it again after an update that adds a new raid.

BigWigs checks at login and shows a popup if the modules are not visible, with the fix that applies to you.

The raid boss modules are load-on-demand sub-addons (`Raids\<X>\BigWigs_<X>.toc`, e.g. BigWigs_MC) that are only loaded when you enter their zone, which keeps login fast and memory low. The DLL setting, or the junctions `Interface\AddOns\BigWigs_<X>` made by the `.bat`, let the game see them. Outdoor/world bosses (`Raids\Other`) and battlegrounds still load with the core. To configure a raid's modules outside its zone, open its group under Boss options and click "Load modules".

## Patch notes
See [CHANGELOG.md](CHANGELOG.md) or the [wiki](https://git.duciel.dev/duciel/Bigwigs/wiki/Patch-notes).

## Contributing
If you would like to contribute, just open a pull request.

## Language support
Currently, only english clients are supported. In general, the Addon can work with other languages, but this support is only provided on a best-effort basis. It is much effort to support those languages. Feel free to contribute if you would like to have support for other languages.
