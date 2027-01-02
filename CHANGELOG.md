# Patch notes

OctoWoW fork of BigWigs (from the prodigeomix/pepopo978 forks), hosted at
https://git.duciel.dev/duciel/Bigwigs. Newest first. "Not tested in game" means
the change was checked against combat logs but not yet seen in a raid.

Thanks to lebron (https://gitea.com/lebron/BigWigs): many of the fixes and additions
from 2.0.8 to 2.0.14 come from his OctoWoW fork of BigWigs, ported here by hand.

## 2.0.106 (2027-01-02)

Lower Karazhan Halls: an alert for the heal of the Grellkin Channelers. And who places the world markers of Firemaw is now told
right. From 2.0.105, /reload is enough.

- **Grellkin Heal** (2.5 s cast, about 6000 health to one of the monsters): a big icon "Interrupt the heal!" and a sound, for those
  who can interrupt it. **Off by default**: turn on "Grellkin Heal Interrupt Alert" in the options of the Grellkin Channeler. Like
  the other interrupt alerts, the raid leader has the sound without the icon. No bar, no message. Its own option, apart from
  Grellfire's. Off, Grellfire's alerts are as if there were no heals.
- **Grellfire on you comes first**: while it is cast on you, a heal changes neither its large text, its bar nor its icon, and makes no
  sound. Grellfire on someone else: the icon of the heal takes its place for the heal, then it comes back.
- **Not a continuous noise**: one sound every 5 seconds at most for the heals. Nothing while your interrupt is on cooldown.
- Why: in 13 raids of our logs, 254 of 354 heals landed and 54 were interrupted (the others: the Channeler died), about 27 heals a raid.
- After an interrupt, the big icon of another Channeler's cast goes too if your interrupt is no longer ready.
- **Firemaw, world markers on floor zones**: the description said "Raid leader or assist". By default only the raid leader places them
  (in a party, its leader); an assist does only if they set "Who places markers" to assist. The same for the description of "Place World
  Markers". Only the texts change.
- Checked by tests (`test_grellkin_channeler.lua`). Not seen in game.

## 2.0.105 (2027-01-02)

Areas on the ground and around players: the code is now in seven files instead of one. Nothing changes in game. Files are added:
**restart the game** after the update.

- Why: the game's Lua refuses a file with more than 200 local variables at once. `Plugins/Areas.lua` had 189: a few more
  spells or options and the file would not have loaded any more, so no area at all. The most in one of its files is now 64.
- The code is moved, not rewritten. The drawing itself, the options and what is saved are the same.
- Should a game go on without the new files (an update, then a /reload only), no area is drawn and a line in the chat asks to
  restart it. The fights and their bars go on.
- A test now fails when a file of the addon goes over 120 local variables (`test_file_limits.lua`).
- For modules: nothing to change. A new ground spell goes in `Plugins/AreasGround.lua`, a new cast in `Plugins/AreasCasts.lua`.
- Checked against the old version: 115 of the 124 functions compile to the same code, the 9 others only read a shared value
  from a table. The same made-up fights, with three ages of the DLL, give the same log of 7348 lines. In game, on a test client:
  a Flamestrike on the ground and a circle on the player, drawn and removed as before, at the same cost. Not seen: a real raid.

## 2.0.104 (2027-01-02)

The spoken countdown: choose its voice and where it starts (issue #211). Files are added: restart the game, /reload is not
enough. Nothing changes until you touch these settings, but for the overlaps and the Twin Emperors below.

- **General settings, Sounds, "Spoken countdown"**: the voice (the one of today, or David or Jim, two men), where it starts
  (3, 5 or 10) and a Listen button. In the chat: `/bw`, sounds, countdown.
- It applies to every ability whose countdown is on and to `/pull`, which still counts from 5 at least.
- **Never two countdowns at once.** The one that ends first is heard. The other is silent until it is over, then is heard again
  only if it still has its whole "3, 2, 1" to say. Before, both were heard on top of each other.
- The countdown stops with its bar. A bar shorter than the start you chose is counted from what is left. After a /reload it
  goes on, and a number that came due during the loading is not said late.
- **The Twin Emperors**: "10, 3, 2, 1" before the teleport is now the countdown of that ability, on by default, no
  longer part of its Sound setting. Who had turned that sound off still hears nothing. The second countdown, at the latest time of the
  teleport, which was off by default, is gone.
- The voices are recordings by davidbain and tekgnosis, in the public domain (CC0): Sounds/license.txt.
- For modules: `Countdown(barText, time, 10)` also says "10" alone; `StartCountdown` is for what is not an ability
  (documentation/API.txt).
- Checked by tests (`test_voice_countdown.lua`). In game, on a test client: the settings, the three voices
  (every number recorded, on its second), `/pull` and two overlapping countdowns. Not seen: a real raid, a real /reload in a fight.

## 2.0.102 (2027-01-01)

Lower Karazhan Halls: an alert for Grellfire, the big Holy spell of the Grellkin Channelers (6 s cast, over 2000 damage to one
player). Asked for by a player. A file is added: restart the game, /reload is not enough.

- **On you**: large text "Grellfire on YOU in 6 s: HIDE!", the frame around the screen, its sound and a red bar of the cast.
  Hiding works: the server looks at the line of sight again when the cast ends. Seen in game: behind a wall at 27 yd the cast
  failed, in sight at 26 yd it hit for 2130.
- **On someone else**: a message with their name, without a sound, and a yellow bar. Nothing is sent to the raid.
- **For those who can interrupt it**: a big icon "Interrupt!" and a sound (the raid leader has the sound too). Its own option.
- Each Channeler has its own bar, with its raid mark. Interrupted, dead or landed: its bar, large text and icon go at once, those
  of the other Channelers stay.
- Who it is cast on needs SuperWoW. Without it: a bar and a message without a name.
- The names of the monster and of the spell are known in the other languages (the server has the monster's in Chinese only).
- For modules: `RemoveOnYou` takes a large text off before its time (documentation/API.txt).
- Checked against the 245 casts of 7 combat logs, by tests (`test_grellkin_channeler.lua`) and in game alone with two Channelers
  on GM Island. Not seen: a real group, a real interrupt by a player (a stun was used), a client not in English.

## 2.0.101 (2026-12-30)

Ragnaros: the lava alert is gone. From 2.0.95, /reload is enough.

- **"You're standing in lava!" is removed**, with its option (Touching Lava Alert): no message, no icon, no sound. The other
  alerts of Ragnaros do not change. A setting saved for it is ignored.
- Checked by tests, not tested in game.

## 2.0.100 (2026-12-30)

Ragnaros: fewer sounds when the tank changes, and no more tanks that do not exist. Asked for after a raid. From 2.0.95,
/reload is enough.

- **"X is tanking" has no sound any more** when X is someone else. After each Wrath of Ragnaros the tanks change two or three
  times in a few seconds, and each change rang on top of the knockback's own sounds. The message stays. "YOU are tanking"
  keeps its sound, and so do the Wrath alerts. A sound you chose yourself for Tank Swap Alert is still played for everyone.
- **False tank changes**: a swing absorbed in full was read as a tank named "X absorbs all the", which was sent to the raid:
  one alert for that name, another when the real one came back, and the skull and the knockback alerts lost their tank in
  between. Seen twice in that raid. Swings resisted in full had the same fault; those on an immune target were not read.
- The false names still sent by the players who have an older version are ignored.
- Checked against the logs of that raid and by tests, not tested in game: `test_ragnaros_tanks.lua`.

## 2.0.99 (2026-12-30)

Clients not in English: the yells of the bosses, checked for the first time against real ones. A Russian player sent the
chat and combat logs of two raids, Zul'Gurub and Upper Blackrock Spire. From 2.0.95, /reload is enough.

- **Seven yells of Zul'Gurub in Russian**, as his server (Nighthaven, not OctoWoW) says them: the start of Jeklik, Mandokir,
  Mar'li, Arlokk and Jin'do, Venoxis' second phase and Mar'li's spider phase. That server has its own translations, so none of
  them was known. The official ones stay.
- **The same yell can have several texts in the server's database**: one for a man and one for a woman, or one in each of its
  two tables. Only one of them was kept. 123 more texts, all from that database: 51 in French, 56 in Simplified Chinese, a
  few in the other languages. Among them, Venoxis' second phase and Mar'li's spider phase in French and Chinese, and a man
  coming back to life in Thekal's fight, in French and Russian.
- **Jeklik's start** in every language, and **Mandokir's "DING!"**: they had no translation at all.
- **Jeklik**: the bats' Throw Liquid Fire was missing in the names of spells. No "Move away from Fire!" on a client that is not
  in English.
- **Renataki**: his Ambush out of Vanish comes from "Unknown", a word the client translates too. Found in the code, not in
  these logs.
- **Rend, in every language**: "THIS CANNOT BE!!!" (Gyth comes) and the first yell now also count when Nefarius says them
  instead of yelling, as on that server.
- In these logs, every yell and every line of the combat log that a module waits for is now read, and the fights give the same
  bars, messages, signs and sounds in Russian as in English. Not in the logs, so still not checked in Russian: Thekal's yells,
  Jeklik's bat swarm, Rend's first yell, and everything about Solakar and Gahz'ranka. Nothing was seen in game.
- Tests: `test_yell_texts.lua`, with the yells of these logs.

## 2.0.98 (2026-12-28)

Clients not in English: twenty names of spells were missing in the table that puts the combat log into English (2.0.90).
Found by playing back the combat logs of two raids of a Russian client, Molten Core and Ruins of Ahn'Qiraj. From 2.0.95,
/reload is enough.

- **Ossirian**: his weaknesses (Fire, Frost, Nature, Arcane, Shadow). No weakness alert, no Supreme bar and no "Crystal or
  die" bar after a crystal.
- **Ancient Core Hound**: its six debuffs. No bar and no alert after the first bar of the pull.
- **Chromaggus** (his five breaths, and Curse of Doom, Starfire and Thunderfury for his vulnerability), **Death Talon
  Wyrmguard** (the same three) and **Ley-Watcher Incantagos** (Ley-Line Disturbance): the same gap, found in the code. Not
  in these logs.
- The names come from the client's Spell.dbc, in its seven languages besides English.
- **Ossirian, in every language**: "Detect Weakness", which players put on him, no longer starts the Supreme bar again.
- In these two raids, the Russian client now gives the same bars, messages, signs and sounds from the combat log as an
  English one. The logs hold no yells, and nothing was seen in game.
- Tests: `test_spell_names_in_code.lua`, with lines of these logs.

## 2.0.97 (2026-12-28)

DucielPerf 2.0 or newer is now the recommended version. From 2.0.95, /reload is enough.

- **One line in the chat at login when your DucielPerf is older than 2.0**, with the address of the releases. No window, no
  sound, and not again at a /reload. Nothing without DucielPerf, nor with 2.0 (its release candidates included).
  - It speaks of a crash only when ClassicAPI is missing or older than 1.17.9: the game then refuses the textures of the
    drawings on the ground of DucielPerf before 2.0, and can crash later. Otherwise it only says that a newer version is
    recommended.
  - Nothing changes in what is drawn.
- README: DucielPerf 2.0 and ClassicAPI 1.17.9 recommended, what each older DucielPerf gives in a table.
- Seen in game on a test client, with the real DLLs. DucielPerf 1.0.1 without ClassicAPI (an empty DLL in its place): the
  line about the crash at login and after the character screen, nothing at a /reload. 1.4 with ClassicAPI 1.17.8: the same
  line; with 1.27.1: the other one. 2.0-rc5: nothing.
- Tests: `test_ducielperf_notice.lua`, `test_ducielperf_notice_reload.lua`.

## 2.0.96 (2026-12-28)

Death Talon Wyrmguard (Blackwing Lair): the War Stomp bar of the pull only for the Wyrmguards that are fighting. With
SuperWoW; without it nothing changes. From 2.0.95, /reload is enough.

- **No bar for the other packs.** At the pull, every Wyrmguard seen so far had a bar and a countdown of 7.9 seconds, also
  those of a pack the raid walks around. Now a Wyrmguard has it when it enters combat itself. A raid mark is not enough,
  unlike for the vulnerability bars: one that is not pulled does not stomp.
- **Each from its own pull**: one pulled later has its own bar, of the right length. One whose pull was not seen (already
  fighting when first seen, pulled out of sight or during a /reload) has none until its first real stomp.
- The bar goes at death, and about a second after an evade. The bars that follow a real War Stomp are as before.
- Works with the vulnerability and Bronze options off. The area on the ground already followed each mob's own pull.
- Seen in game on a test client, alone, with summoned mobs: no bar for one marked but not pulled, and one for each of two
  pulled 4 seconds apart, whose stomps came 8.0 s after their own pull; gone after an evade and at death. Not seen: a
  /reload in the fight, the real packs of the place, a real raid.
- Tests: `test_wyrmguard_bars.lua`.

## 2.0.95 (2026-12-28)

New texture files: restart the game after the update. Without ClassicAPI a /reload is not enough: the medallion has no
digit at any size until the restart.

- **Medallion of the /pull without ClassicAPI**: made larger than 260 pixels on the screen (the default is about 160 on a
  1080p screen), it had no digit, no swords and no glow, only its ring. The 1.12 client without ClassicAPI refuses a
  texture with a side above 512 pixels, and `PullMedallionDigits` was 1024 x 512. It is now cut in two, with the same
  pixels: the look, the size and the animation do not change.
  - Seen in game on a test client, without ClassicAPI nor VanillaHelpers and with both: 5 to 1, the swords, the glow, the
    ring and the fade at the end, small and large. Not seen: a real /pull in a raid, other screen resolutions, a client with
    only one of the two DLLs.
- `tools/pull_medallion_textures.py` runs to its end again (a name used twice stopped it).
- Tests: `test_textures.lua` fails if a texture of the addon has a side that is not a power of two from 8 to 512;
  `test_pull_medallion.lua` checks the file and the cell of each digit.

## 2.0.93 (2026-12-28)

Death Talon Wyrmguard and Overseer (Blackwing Lair): the packs the raid walks around no longer fill the screen with
vulnerability bars. From 2.0.90, /reload is enough.

- **A bar only for a mob with a raid mark or in combat.** Its school is still read and told to the raid as soon as someone
  sees it, but only remembered. The bar comes at once with a mark, and within half a second of the start of its combat.
  - It goes away 5 seconds after the mob was last seen marked or in combat: mark taken off, evade, or out of sight (a
    marked pack left behind). It comes back if the mob does. At its death it goes at once, as before.
  - The same for what other raiders tell, with this version or an older one: the messages between raiders are the same.
  - "Nature Vulnerability 2": the numbers count the bars, not the mobs remembered.
- **Bronze Wyrmguard**: its orange bar, message, sign and sound follow the same rule, and are told once per mob until it dies.
- The icons over the mobs do not change: they are there before the pull.
- Without SuperWoW, a mob is seen only while someone of the raid targets it: its bar is held 30 seconds instead of 5. The
  guess from the damage is as before, and is no longer held back by a school that has no bar.
- At the end of a fight the living mobs stay remembered, so a marked pack keeps its bars with nobody looking at it.
- Seen in game on a test client, alone, with summoned mobs: no bar for a pack seen; a bar with a mark and one in combat;
  gone after the mark, after an evade, at death and when far away; back near a marked one. Bronze only with a message
  written by hand, as the test server gives these mobs no Brood Power. Not seen: a /reload in the real place, another
  raider's client, a real raid.
- Tests: `test_wyrmguard_bars.lua`, and two Wyrmguards in `test_reload.lua`.

## 2.0.92 (2026-12-27)

Three defects seen in game on 2026-12-27. From 2.0.90, /reload is enough.

- **Incantagos, Guided Ley-Beam** (issue #56): the alert never started, as it waited for "gains" where the game writes
  "is afflicted by". It now comes as the beam starts: "LEY-BEAM on YOU" in large letters with your /say, a usual message
  when it is on someone else, and a bar of 10 s (13 before).
  - The player comes from the cast itself (SuperWoW), else from the combat log 0.3 s later. The beam stays on the ground:
    someone who walks into it is not taken for a new target, and starts neither the bar nor the /say again. If it is you,
    "IN BEAM, MOVE" as before; that sign no longer comes on top of the large alert when the beam is on you.
- **Viscidus, "Globs remaining"**: the bar always counted 18 globs. The server makes one for each whole 5% of the health he
  has when he explodes: 19 at 97%, 8 at 43%. The bar counts those. If his health was never seen, 18 as before.
- **Back after a disconnection, with the boss more than 100 yards away**: the bars were given up when nobody in sight had
  him as a target for 5 s. He is now waited for during 2 minutes, the time to run back to him. Once he is seen, the raid is
  asked again, so the bars are those of that moment and not the old ones. If the raid was out of combat meanwhile, if the
  boss is dead or if the fight began at another time than the first answer said, nothing comes back.
- Seen in game on test clients: two real beams on me with the cast, one with the combat log alone, then out of the beam and
  in again; 8 globs at 43.7% (the explosion was started by a command); with two players, back at the entrance of Onyxia's
  lair, 170 yards away: the bars came 4 s after I got near her, within 0.02 s, and nothing after a wipe meanwhile.
  Not seen: the beam on someone else with the real boss, and none of it in a real raid.
- Tests: `test_ley_beam.lua`, `test_viscidus_globs.lua`, and the far boss in `test_rejoin.lua`.

## 2.0.91 (2026-12-27)

The alerts about you, second lot (issue #210): 43 more boss and trash modules show in large letters, with the frame and
the sound of their own, what is on you and asks you to act. Before, those were usual messages, lost among those of the
raid. From 2.0.90, /reload is enough.

- **Under you** (its own sound): Lightning Cloud (Rajaxx, Wushoolay), Toxic Vapors, the Blizzard of the Twin Emperors,
  the toxin of Viscidus, Conflagration of someone beside you (Razorgore, Drakkisath), Flamestrike (Drakkisath), Rain of
  Fire (Grizikil), the lava of Ragnaros, the zone of Thaurissan with Rune of Detonation, Mana Storm (Azuregos), Spore
  Cloud (Emeriss), Poison Cloud (Taerar, Venoxis), Liquid Fire (Jeklik).
- **On you**: your spell reflected (Anubisath Guardian, Defender and Sentinel, Azuregos), Retaliation (Hive'Zara Soldier),
  Brood Affliction: Bronze, the sparks of Ebonroc, the class call of Nefarian, a mind controlled player you are hitting
  (Nefarian, Lucifron), Arcane Overload (Anomalus), Dark Subservience (chess), Mark of the Highlord (Kruul), Phase Shift
  (Sanv Tas'dal), the stacks of Howlfang, the charge of a Lava Surger, the runes of Thaurissan, the wrong golem (Twin
  Golems), Ragnaros on you without fire resistance, Locust Swarm (Anub'Rekhan), Mana Burn (Heigan, Feugen), Poison Charge
  (Venom Stalker), the breaths when you stand in front (Azuregos, Emeriss, Lethon, Taerar, Ysondre, Gahz'ranka), Mark of
  Kazzak, Karrsh, Kronn, Ormanos, Rotgrowl, the shades and the pit of Jin'do.
- Two of them say it to you with a sentence of their own, no longer with your name: Mark of Arlokk, and the bombs of the
  Karazhan trash (Mana Buildup, Unstable Mana).
- **Your charge on Thaddius**: in large letters when it changes ("You changed to a Negative Charge!"), as you have to
  move; still a usual message when you stay. The first charge of the fight is in large letters too, "You are Positive -
  take your side!", and its voice no longer says to switch sides. With the large text only the voice is heard.
- **Stacks** are in large letters at the count that matters and each time as many more, not at each one: Firemaw (8, 16...),
  Golemagg (12, 24...), the acid of C'Thun and the Sunder of Mandokir (5, 10...). The others stay usual messages.
- The bars, the icons, the /say, the raid warnings, the options and what the others see do not change. With the large text
  turned off, the usual message is back.
- Left as they were: the moons of Gnarlmoon, which the whole raid gets at once, what you can't act on (asleep in Dream
  Fog), what comes again and again (tail sweeps, parries, low mana), and what is told to those who dispel.
- Fixed: with "Only when it is on me", the stacks of acid in the stomach of C'Thun were never told.
- Fixed: with "Their own sound" off, Alchemist's Fire and Withered Defiling played the raid warning over "Run away".
- Seen on a test client with the real lines of the game: Brood Affliction: Bronze, 8 stacks of Flame Buffet, Blizzard, Mark of
  Arlokk, Locust Swarm. Not seen in a boss fight; the charge of Thaddius not seen in game at all.
- Tests: `test_on_you_modules.lua`, each one on me, on someone else, with the large text off and with its option off.

## 2.0.90 (2026-12-27)

Clients that are not in English: the combat log and the yells now reach the boss modules in English, so their timers and
alerts start (issue #182). **New Lua files: restart the game, /reload is not enough.** Nothing changes on an English
client: none of this is loaded there.

- The game writes its combat log with its own sentences, the name of a spell and the name of a creature. A line is read
  with those and written again in English before a module gets it. One reader for all the modules: no boss module changed.
- Spell names and schools of damage are those of the client's files, creature names those of the server.
- Yells and emotes: the 163 texts of the server the modules wait for, in the languages its published database has.
- Tried in game on a test client, alone, in the 7 other languages of the launcher: Lucifron in each of them, Shazzrah in
  Spanish and Korean, Majordomo's yell in Chinese and French. Bars, alerts and the death are there. Not seen in a raid.
- Share of the 1,038 combat sentences found, before -> after (checked outside the game, with the client's own files):

  | German | Spanish | Chinese | Russian | Portuguese | French | Korean |
  |---|---|---|---|---|---|---|
  | 0 % -> 99.9 % | 0 % -> 100 % | 23 % -> 99.7 % | 0 % -> 99.6 % | 0 % -> 100 % | 0 % -> 100 % | 0 % -> 99.9 % |

- The Chinese, German and Spanish combat sentences the modules had are no longer used: three Chinese ones out of four were
  not what the client writes. Their translated yells still are.
- Yells and emotes with a text in the server's database: 144 of 202. The others (Karazhan, The Black Morass, Ostarius,
  Dark Reaver, Timbermaw Hold...) are waited for in English, as before: the server has no translation, so it should say
  them in English.
- Known limits: two spells with the same name in a language cannot be told apart, except by what the boss is known to do
  (Chromaggus' Frenzy and Enrage in German and Russian). A client with an old Spell.dbc in an added patch file may have no
  name for some spells (all of them in French and Korean): it writes no line for them, so there is nothing to read.
- Alterac Valley: the deaths of the captains and of Korrak are seen in every language.
- Cost on such a client, measured in game: 0.05 to 0.09 ms per combat line, once for all the modules, and 6 to 9 ms for the
  first one.

## 2.0.88 (2026-12-27)

Back after a disconnection, or a game started again, in the middle of a boss fight: your bars, the phase and the counters
of the boss come back, given by another player of the raid (issue #206, part 2). **A new Lua file: restart the game,
/reload is not enough.**

- When you enter the world while the raid is fighting, Big Wigs asks who can tell. One raider with the same version, who saw
  the fight begin, sends what their Big Wigs knows; the bars are there about 4 seconds later. If they do not answer,
  another one is asked, three in all. A line says it: "<boss>: timers back, given by <player>".
- The bars have the time they really have left: the clocks of the computers are not used, and the time the messages take
  is counted. The bars of the start of the fight do not start again, and no engage is sent to the raid.
- In your language and with your settings: what is sent is the names of the texts, never the texts. Your colors, your
  sounds and the abilities you turned off are yours.
- What is on that player (a debuff, an alert about them, their role) is not given to you.
- When in doubt nothing comes back: raiders who disagree about the fight, another version, a message cut or changed, the
  boss dead or out of combat, another zone. When a fight is going on and its timers could not come back, the module waits
  for the next pull instead of starting its first bars in the middle. When nobody answers, it is as before.
- Cost, in a simulated raid of 40: 6 to 14 messages for one player back (0.4 to 1.8 kB), 19 at most when 10 to 39 are back
  at once. One player answers, and all those who are back use the same answer.
- Nothing changes for the older versions and the other forks: these messages are on a channel they do not read, and
  they are not asked. It works from two players with this version on.
- A /reload is as in 2.0.80: its own record is used and nothing is asked, unless it is no longer good.
- For the authors of modules: a third argument of `keep` ("time", "mine", "text") and `module.raidMarks`, see
  documentation/API.txt. A test refuses a time without its mark.

Tried in game on two test clients in a raid, on Onyxia in phase 2: a client killed and started again (27 s away), then a
player cut off by the server and back. The whelps' bar and the start of the fight came back within 0.02 s of the other
client's, the wave after it too, and nothing was asked after a /reload nor once the fight was over. Not tried in game: a
real raid, two clients in different languages, several players back at once (these are tested automatically only).
Without ClassicAPI a login is told from a /reload by its length (20 s) only.
## 2.0.87 (2026-12-27)

Loatheb: the Corrupted Mind bar only starts with a heal, and a rotation for the healers (part of issue #224, asked for by
gamemazahist; idea from BigWigs_LoathebHealers by Vnm-Kronos, written anew). Naxxramas is not open yet: tried on two test
clients of a private server, partly in front of Loatheb.

- Fixed: the 60 s bar "Your Corrupted Mind" started about 5 s after the pull, before any heal. Two debuffs have this name: one
  that Loatheb puts on every healer and that only waits for a heal, and the one that forbids to heal for 60 s. The bar and
  the icon at its end are now for the second one only.
- The raid leader or an assistant sets the order of the healers: `/bwheal Name1 Name2 Name3`, or `/bwheal auto` for every
  healer of the raid. Also `add`, `remove`, `clear`, `say`, `show` and `hide`. The others are not listened to. It is kept over
  a /reload, and who comes later gets it by themselves.
- The list: whose turn it is, who is next, the seconds left before each one can heal again, ready, dead or offline. For the
  healers of the rotation, the raid leader and the assistants, once Loatheb is targeted. Move it with the mouse.
- "Your turn: heal!" in large letters, and "Get ready" when you are the next one.
- The dead, the offline and those who can't heal yet are passed over. Who heals out of turn does not change the turn; the next
  one healing early does.
- The healers without Big Wigs are followed too: their debuff is read on them, without a DLL. A healer far away, on
  another map, may need Big Wigs to be followed.
- Off by default, for the raid leader and the assistants: whisper the healers in turn, and say who healed in a channel
  (`/bwheal channel <name>`).
- Older versions of Big Wigs do nothing with the new messages.
- A /reload is enough from 2.0.85. From 2.0.76 or older, restart the game.
- Not tested: with real healing classes (Loatheb puts nothing on the others: the debuff was put by hand), with more than two
  players, the death of a healer in game.

## 2.0.86 (2026-12-27)

Instructor Razuvious: which Deathknight Understudy can be controlled again, and the Taunt of the Understudies on him (part of
#224). Spells and times from the client's data and the server's script, then tried in game on a test client.

- New option "Understudy Ready Alert": "Skull can be controlled again in 5 seconds", for each Understudy. For the priests who
  know Mind Control and for the raid leader. In its settings, "Even when I can't answer it" shows it to you too.
- New option "Understudy Taunt Timer": a 20 s bar when an Understudy taunts Razuvious. Another Taunt starts it again, one that
  fails starts nothing, that of a warrior (3 s) is not counted. A bar only: the alert at the end of the Shield Wall stays the
  one that calls for the next control.
- The "Can't MC" bar no longer needs the priest to have Big Wigs: with SuperWoW or nampower, Mind Exhaustion is seen on the
  Understudy itself, and told to the raid members who have neither.
- Understudies without a raid mark each have their own bar: "Can't MC Understudy", "Can't MC Understudy 2"... It was one bar for
  all, "Can't MC NoIcon". The number is the order in which they were released, it is not written on the monster: marks are
  still better.
- The bar of an Understudy that dies goes away (nampower).
- Without any DLL in the raid: "Can't MC" as before, 1 s later, only from the priests who have Big Wigs. The Taunt bar comes after
  4 s, with the right end: the game writes the same line for a warrior's Taunt, and nothing for a Taunt over a running one.
- Older versions get the same syncs as before, and ignore the two new ones.
- Not tested: in a real raid, with several priests, a Taunt cast by an Understudy itself (the test client can't turn it to face
  him: the same spell was cast by a player), one that fails, a client without DLL, a Chinese client.

## 2.0.85 (2026-12-26)

Ostarius: his danger areas on the ground, the Frost Breath of the Defense Sentries, Sonic Burst, and Earthquakes told at the
right health. Spell numbers, times and distances from the recording of a kill (26 Dec 2026), then tried in game on two test
clients. The drawings need the DucielPerf DLL, the cones and the storm SuperWoW too.

- Fixed: the warnings that depend on his health (phase 2, traps, earthquakes) never came. The game gives his health in
  points and not in percent.
- Rain of Fire (8 yards, orange) and Blizzard (10 yards, blue) of the Defense Sentries are drawn. The Blizzard drawn until
  now was that of two spells nobody casts there.
- Frost Breath: a cone in front of a sentry, 20 yards and 120 degrees, from its Blizzard until it breathes, about 3 s later.
  The sentry breathes the way it faced when it appeared, even when you see it turned elsewhere. If you stand in the cone, or
  walk into it, you are told once (new option "Frost Breath Alert"); nobody else is.
- Defensive Storm: two pink circles around him, 15 yards (silence and slow) and 10 yards (damage), until he loses it at 30%.
  Right too when you arrive during the fight or after a /reload.
- Earthquake: told at the start of the last phase, then when he has 2% left to lose before the next one, with an 18 yard
  yellow circle around him until it comes. There is no fixed health: the next one is 10% under the last one, wherever that
  was (27.6%, 17.0% and 6.2% in the recording), no more 32, 22 and 12%.
- Sonic Burst: bar "Possible Sonic Burst", 10 s after the start of the last phase, then 25 to 53 s after each one. Healers
  and caster damage dealers within its 30 yards are told 2 s before it is possible. It may come up to 28 s later. The message
  of a player hit now says 30 yards, not 20.
- Debilitating Devices: a green circle of 10.8 yards around each (10 yards from your edge to its edge), one outline for those
  that touch, gone when it is disarmed. In the Areas options: "Draw ground areas".
- New option "Draw Danger Areas" for the cones, the storm and the earthquake, on by default.
- A /reload is enough (from 2.0.83 or 2.0.84). **From 2.0.76 or older, restart the game**: there are new files.
- Not tested: in a real raid. The 18 yards of the Earthquake were hit at 17.5 in game and missed from 19.8 in the recording,
  nothing in between.

What needs a DucielPerf DLL newer than 1.4, the last one released (2.0 is only out as a release candidate). With 1.4, an older
one or none, this is what you do not have:

- The lines on the ground of Buru and Ezzel (2.0.73): no line is drawn, the rest of these bosses is the same.
- The roles set for the group (2.0.78): Big Wigs does not know them. Your role then comes from "Your role" in the options
  (/bw role), else from your class and your talents, for the taunt alerts and the danger areas kept for some roles.
- Everything else that uses DucielPerf works with 1.4: the danger areas (also those of Axelus and Ostarius), the world icons,
  the distances. Without the DLL there is no area nor icon in the world; the bars, messages and sounds stay.

## 2.0.84 (2026-12-26)

The medallion of a `/pull` is half as big: 120 units wide in the place of 240. The disc, the ring, the digits and the
swords keep their proportions.

- Options window > Raid > Pull Timer > Scale: 0.5 is now the usual size, and 1 gives back that of 2.0.82. From 0.3 to 2.
  If you had chosen a size yourself, it stays; if not, the medallion is smaller without a thing to do. "Reset" gives 0.5.
- Three more textures, the same ones at half their size: the large ones made that small had jagged edges. The addon takes
  those that fit the size on the screen (your scale, the interface scale, the resolution).
- Its usual place is 11 units higher, so that its edge does not touch the large text "on you" under it. If you moved it,
  it stays where you put it.
- A /reload is enough: tried in game, the new textures are found.

## 2.0.83 (2026-12-25)

Broodcommander Axelus: Commanding Shout, which interrupts every cast within 10 yards of him. New option, on by default.

- It goes off in 0.05 s: nobody can react to it, so it is told ahead. A bar "Possible Shout" ends when the
  next one becomes possible, 12 s after the pull and after each shout, then fades until 18 s (24 fights, 142 shouts:
  12.0 to 18.2 s).
- He never shouts during the 5 s of the Chains cast. When that cast ends 13 s or more after the last shout, the next
  one follows at once (66 times out of 66, within 1.2 s; 57 within 0.6 s): the bar becomes "Shout after
  Chains" and ends with the cast.
- Healers and caster damage dealers (not warriors, rogues, hunters, tanks nor melee) within 10 yards of him are
  told once for each shout, "Commanding Shout possible - stop casting": when it becomes possible, or 3 s before the end of
  the Chains cast when it comes with it.
- A 10 yard circle on the ground around him, that follows him, from that same moment until he shouts: for those same
  players, near him or not, so that those outside stay there. Its own option, "Draw Danger Areas", on by default; it needs the
  DucielPerf DLL.
- 10 yards from his centre to yours, neither one's size is added. In the logs, 71 hit of 80 at 9.6-10.0 yards, 7 of 31
  at 10.0-10.2, 2 of 124 from there to 11; on the test server, hit at 9.67 yards and not at 10.32. The warning and the circle
  use the same distance. It is measured with DucielPerf, else UnitXP_SP3; with neither, the client's own check at 9.9 yards.
- The settings of the ability (bar, message, sound, color) and a /reload in the fight work as for the others.
- Tried in game on a test client, with the boss summoned and his spells cast by command: both bars, the warning, the
  circle (following him, its option off and on, his death, a /reload). The class of the player was simulated (a mage). Not
  tried in a raid.
- No new file in the game's folders: a /reload is enough.

The large text "on you" has another place: just above the usual messages, under the medallion of a `/pull`, which it
used to cover. If you moved it yourself, it stays where you put it.

- In "Move displays" the box "On you" is on the right of its text, so that it no longer covers the medallion and its box.
  Once dropped, an example shows where the text will be.
- They can still meet: the text enlarged above 1.1 (1.4 with the medallion at 2), or a second sentence about you at the
  same time, during the last 5 seconds of a pull. Both can be moved.

After a /reload in a fight, three things a boss module had running did come back (2.0.80), but were emptied at once by
the plugin that shows them, which clears everything after a loading screen:

- the areas kept on the ground (the circle of Axelus, Onyxia's tail, Garr's Eruption...);
- the debuffs of the players: their bar and sign came back, but no longer stayed until the end of the debuff when the boss
  died before it;
- the world icons that follow an aura from the pull on (the shields of the Death Talon Wyrmguards).

An error at the logout or at a /reload with BigWigs off, that is outside a raid group, is gone (`AceDB-2.0.lua:1150:
attempt to index field 'currentProfile'`, since 2.0.80). It came once all the settings were ready to be saved: none was lost.

## 2.0.82 (2026-12-24)

The last 5 seconds of a `/pull` are a big gold digit in a medallion, in the upper middle of the screen.

- A bar first, as before. From 5 seconds on, the medallion: 5, 4, 3, 2, 1. The gold ring around the digit starts dark
  at each digit and fills clockwise from the top in one second; when it is full the next digit comes, with a flash.
  After the 1, the full ring brings two crossed swords, which fade away.
- The medallion takes the place of the messages "Pull in 5" to "Pull in 1", so that nothing is shown twice. The voice
  (five, four...) is unchanged and falls on the digits. The message and the flash of the start, "Pull!" at the end, the
  bar and what is sent to the other players (any version of Big Wigs, the other forks) have not changed.
- Options window > Raid > Pull Timer: "Big numbers" off gives back the messages as they were; "Show anchor" shows a
  box to drag, with a still medallion on it, a "Test" button (a 6 second countdown on your screen only, nothing is
  sent) and a scale from 0.5 to 2. "Move displays" at the bottom of the options window shows this anchor with the
  others, and "Reset all" puts it back.
- It follows the clock, not the number of frames: the same digit and the same ring at 5 frames per second as at 100.
  A countdown shorter than 5 seconds, or received late, starts at the right digit with the ring as full as it should
  be. Cancelled or started again, the medallion goes at once. Nothing runs before the last 5 seconds nor after the
  end, and the medallion never takes a click.
- Lua and three textures of the addon only: no DLL is needed (not ClassicAPI, not DucielPerf). The 1.12 client can
  neither rotate nor clip a texture, so the gold ring is cut into 60 sectors shown one after the other, the newest
  one fading in. The digits are drawn from Yeseva One (SIL Open Font License); `tools/pull_medallion_textures.py`
  draws the three textures again.
- New files (`Plugins/PullMedallion.lua`, three textures): restart the game after the update, a /reload is not enough.

Tried in game on two test clients in a raid group: `/pull`, a short one, cancelled, started again, the option off,
the anchor, the scale, the place kept after a /reload, interface scales 0.64 and 1, and a client slowed down to 9
frames per second. Not tried in a real raid, nor in game without ClassicAPI (the automatic tests run without it).

## 2.0.81 (2026-12-24)

Spoken words (issue #208). **Off by default. Six new sound files: restart the game, /reload is not enough.**

- Options, Sounds, "Spoken words" (/bw sounds words): the alerts that ask you to act say it, in the place of their usual
  sound: "run away" (where the run-away sound was, and on bombs and the like), "move" (what is on the ground under you),
  "interrupt", "dispel" (curses, magic, poisons and diseases), "stop attacking" (reflections, Retaliation, a
  mind-controlled player you are hitting) and "taunt". English only.
- "interrupt", "dispel" and "taunt" are only said to who can do it now (your spells, your interrupt's cooldown, your
  role). The raid leader, who sees every alert, hears the usual sound for the others'.
- A sound chosen for an ability (Customize) stays, and so does "No sound". An alert that plays two sounds says its word
  once.
- The six files are a free synthetic voice (Piper, LJ Speech): credits and licenses in Sounds/license.txt.
- Not tested in a raid.

## 2.0.80 (2026-12-24)

After a /reload in the middle of a boss fight, your bars come back where they were (issue #206, part 1). **A new Lua file:
restart the game, /reload is not enough** (this time).

- Back: the bars (also intervals, counters, health bars, bars to click), the alerts still to come, the phase and the
  counters of the module, the marks to give back at the end, the length of the fight for the records, the proximity
  window and the danger areas kept for the whole fight. Your settings for each ability apply to them.
- The bars of the start of the fight do not start again, and nothing is sent to the raid: no engage, no sync.
- When in doubt nothing comes back, as before: more than 20 seconds away (that is a login, not a /reload), another
  character, zone or version of BigWigs, the computer restarted, nobody fighting any more, the boss dead or out of combat.
- What came due while the interface was loading is where it would be: a delayed bar is that much shorter; a message or a
  sound more than 2 seconds late is not played.
- What the boss did during those few seconds reaches the game all at once just after, and nothing says when it happened. It
  counts for the phase and the counters, but starts no bar and is not told to the raid: the bar of that ability ends, and the
  next cast starts it again.
- A line in the messages says it: "<boss>: timers back after the /reload".
- Not back: the big icon and the icons over the players' heads at that moment, an area drawn for a few seconds, the bars that
  are not a boss's (pull timer, buffs of the raid). A break already came back by itself.
- A disconnection is not covered yet (part 2 of the issue).
- Seen in game on a test client, alone with the boss: Gehennas (5 /reload in a row, the bar ends at the same instant),
  Onyxia in phase 2 (her whelps' bar and the wave after it), a curse cast during the loading, a fight that ends during it.
  Not seen yet: a real raid, with the syncs of the others.
- For the authors of modules: `module:KeepOnReload`, see documentation/API.txt. A test refuses a module that forgets a variable.

## 2.0.79 (2026-12-24)

An alert about you no longer looks like an alert about the raid (issue #210). **A new Lua file and two sounds: restart
the game, /reload is not enough.**

- What is on you is written in large letters on a dark band above the middle of the screen, a colored frame lights up
  around the screen, slowly, twice, and a sound of its own is played. Example: "You are the bomb - RUN AWAY!".
- The usual message is not shown a second time to you. The others see it as before, the raid warnings of the raid leader
  say the same as before, and the bars, the big icons, the /say and the voices ("Run away") do not change.
- Several alerts at once: up to three sentences, the last one in place, the others above it.
- In the options, "On you" (/bw onyou): the large text, the frame and the sound are turned off one by one; size, duration,
  test, and an anchor to move it (also with "Move displays"). Without the large text the usual message comes back.
- The settings of each ability apply: message off, no large text nor frame; its color and its sound are those you chose.
- 23 modules use it: Buru, Rajaxx, Anubisath Guardian and Defender, C'Thun, Blackwing Alchemist, Ezzel, Vaelastrasz,
  Kromcrush, the Chess event, Echo of Medivh, Incantagos, Rupturan, Geddon, Grobbulus, the Four Horsemen, Kel'Thuzad,
  Sapphiron, Axelus, Ostarius, Twilight Corrupter, Timbermaw trash, Mandokir.
- New for you there, where only an icon or nothing told you: Rajaxx' Attack Order, C'Thun's Eye Beam, Ezzel's charge,
  Rupturan's Dirt Mound, Kromcrush's Retaliation hitting you, the Conflagration of Ostarius, the Creature of Nightmare,
  the cloud Grobbulus' injection leaves under you.
- "Priest Healer Profile" turns the frame off, as it does for the other flashes.
- Sounds: "Short Ping!" and "Anime jump" by unfa (Freesound), public domain (CC0). They can be chosen for any ability.

Seen in game on a test client, in Molten Core: a real Living Bomb on the player and a simulated one on someone else,
three alerts at once, the frame over the lava, sizes from 0.6 to 2, the large text off and the frame off, the anchor, the
options, position and options kept through /reload. The client draws letters 32 pixels high at most: larger ones are
enlarged, a little less sharp. Not seen: a real raid, the bosses other than Geddon.

## 2.0.78 (2026-12-23)

Interrupt, dispel and taunt alerts are for those who can answer them (issue #212). **A new Lua file: restart the game,
/reload is not enough.**

- What decides is your spellbook, no longer your class: interrupt (and only when it is ready, or within 2 seconds of it),
  dispel magic, a curse, a poison, a disease, an enemy's magic, Tranquilizing Shot. A warlock's felhunter counts.
- Taunt alerts are for the tanks. Your role is, in this order: "Your role" in the options, the role set for the group with
  a DucielPerf newer than 1.4 (nothing else is needed; with an older one this step is skipped), else your talents. Without
  a role in a group that uses them you are a damage dealer; if nobody has one, your talents decide. When only the talents
  tell, a warrior, druid, paladin or shaman who can taunt still gets them, unless they are a healer or a caster.
- For the others: no message, no sound, no big icon. The bars stay for everyone. Syncs, /say and raid marks are sent as
  before.
- The raid leader (not the assistants) sees and hears all of them, to call them out: messages and sounds, whatever their
  class, role and spells. Also those kept for some classes that are not about an answer: the reflections of Majordomo,
  Azuregos, Moroes, Chronar and the Sanctum Dragonkin, Shazzrah's Counterspell, Ragnaros' knockback, Golemagg's enrage,
  Hakkar's Cause Insanity, Kel'Thuzad's Detonate Mana, Kromcrush's Retaliation, the traps and earthquakes of Ostarius. The
  big icon stays for what they can answer themselves. Their own settings come first: "Customize", and an option they
  turned off.
- Options off by default only because of the class are on while you lead the raid: Kel'Thuzad's Frostbolt, Frost Blast
  frame, Shadow Bolt Volley, Guardians and shackles, Gluth's frenzy, Ursol's Command, Ancient Rage, Black Boils and
  Foulheart Siphon in Timbermaw Hold, Charming Presence and the decurse bar of the Chess event, Kruul's Remorseless Strikes.
  Nothing is saved: when you lead no more they are as your class has them. The options window says so, and one you turn off
  stays off. One of these that you had turned on and then off before 2.0.78 may come back once when you lead: such a choice
  was not saved.
- Raid warnings ("Broadcast", off by default): what is sent no longer depends on the class or the spells of the leader or
  assistant who broadcasts.
- When in doubt (talents or spellbook not readable yet, an error) the alert is shown. Those that everyone saw until now
  are still shown to whoever they are about (the boss turns on you, for example).
- "Only the alerts I can answer" (/bw rolefilter) turns this off: every alert, for everyone, also those that were kept for
  some classes until now.
- In "Customize", "Even when I can't answer it" shows one ability whatever you can do.
- "Your role" moved from Areas to General (/bw role). Your choice is kept.
- Fix (since 2.0.77): an alert shown later than it is decided (warnings a few seconds ahead, delayed bars and big icons,
  and with SuperWoW the messages of casts such as Lucifron's mind control or Sulfuron's heal) forgot what was chosen for
  its ability. Bar or message turned off, color, sound, big icon and the alerts kept for those who can answer now apply.
- Fix (since 2.0.77): Moam's "in 60, 30, 15, 5 seconds" are for the raid warnings again, not for your screen.
- Fix: a raid mark before the name of a monster also shows in messages sent later, and "Mark in 5 sec" of the Four
  Horsemen no longer beeps, as was meant.

You see less than before if you can't answer: Princess Yauj's heal, Jeklik's heal, Mar'li's Drain Life, Death & Decay of
Epochronos, Wushoolay's Chain Lightning, Kel'Thuzad's Frostbolt with your interrupt on cooldown; the curses of Moroes and
Howlfang, Rend's freeze; "Taunt now!" of Ebonroc, Firemaw and Flamegor, Shadow of Ebonroc, Howlfang's tank swap; the big
icon of Ragnaros' Magma Blast for healers. You see more if you can: shamans, shadow priests, feral druids and
warlocks with a felhunter get the interrupts kept until now for warriors, rogues and mages.

Seen in game: the options, roles given and removed by the group's leader, alerts shown and hidden, a spell learned and
unlearned, an interrupt on cooldown; in a raid of two, what the leader, an assistant and a member see, the lead given
and taken back, an option turned off by the leader and kept through /reload; alone, with a real cast of Lucifron's guard and delayed
alerts of Lucifron and Incindis: message, bar and sound turned off, color and sound chosen. Not tested on a boss in a raid.

## 2.0.77 (2026-12-23)

Settings of each ability (issue #209), for all raids, dungeons, world bosses and trash. Nothing changes until you set
something: the alerts are the same as before and your options are kept.

- In the options window (/bw), "Customize" on the right of an ability opens its settings under its line: bar, message,
  big icon, countdown 3, 2, 1, sound, color. Only what the ability really shows is offered. "Reset this ability" puts
  it back.
- "Only when it is on me", for the abilities whose target is known (Living Bomb, mind control, Lava Surge, the tank
  alerts of Ragnaros...): on someone else no message, no sound, no big icon and no countdown. Its bar stays.
- Countdown: a voice counts the last three seconds, off by default. Shazzrah's Counterspell and Chromaggus' breaths
  count as before, and can now be turned off.
- On your client only: the syncs and the raid warnings to the others are sent as before. The /say, raid marks, areas and
  world icons have their own options.
- A sound chosen for an ability replaces all of its sounds. The settings are saved with the profile.
- An alert kept for some classes (Impending Doom's message for priests and paladins) stays so.

Alerts shown although their option was off. The option now hides them on your screen; with it on, nothing changes, and
what is sent to the raid stays the same.

- Huhuran: the icons of Noxious Poison and Wyvern Sting on you.
- Grobbulus: the icon and the sound when a cloud hits you.
- Ayamiss: the bar of the first larva.
- Sanctum Wyrm: the message and the sound of the Poison Bolt Volley that hits you.
- Karazhan trash: "Mana Buildup dispelled".
- Incantagos (curse at 38%), Razuvious (first shout) and Clawlord Howlfang ("Stacks gone"): only when the option was
  turned off during the fight.

Tried in game on a test client: the window, also in 1024x768, the settings after a /reload, Living Bomb on the player
and on someone else from simulated combat log lines, Lucifron's Curse from real ones. Not seen in a real raid.
## 2.0.76 (2026-12-23)

The version query shows which DLLs each raider has (issue #192). Nothing becomes mandatory and nobody is warned about a
missing DLL: it is there to count them.

- Version query window: for each player nampower, SuperWoW, ClassicAPI, DucielPerf and UnitXP_SP3, with the version,
  "absent", "present" (its version can't be read) or "?" (unknown: no answer, or a Big Wigs older than this one). The
  totals of each DLL are above the players. A player who doesn't answer is never counted as absent.
- The last known state of each raider and its date are kept in the saved variables (500 players at most).
  Options window > Raid > Version Query > "DLL record" prints the totals and the versions of the last 30 days.
- One more short message by player and by query, nothing outside of a query, nothing sent in test mode. Older versions
  and the other forks ignore it; their own answer hasn't changed.
- The players are in alphabetical order, and the window opens even when nobody answers.

Tried in game on a test client with simulated answers, not in a real raid.

## 2.0.74 (2026-12-23)

- Ezzel Darkbrewer: an error at each charge and when his health is read, without SuperWoW. It was there before the
  lines on the ground and does not depend on the DucielPerf DLL.
- Checked in game on a client without the DucielPerf DLL: Buru, Ezzel and Axelus, no error, no line drawn. Without
  SuperWoW: checked with the tests only.

## 2.0.73 (2026-12-23)

Lines on the ground: who the boss chases or is about to charge (issue #207). They need SuperWoW and a DucielPerf DLL
newer than 1.4, which is not published yet. Until then nothing is drawn and nothing else changes.

- Buru the Gorger (Ruins of Ahn'Qiraj): a red line from Buru to the player he is chasing. It follows his real target,
  goes when an egg stops him and is not drawn any more from 20% health.
- Ezzel Darkbrewer (Blackwing Lair): a red line from Ezzel to the player he is about to charge, during the 8 seconds he
  prepares it (10 with Curse of Tongues). It goes when he leaves.
- One option for each, "Line to Chased Player" and "Line to Charged Player", on by default. Areas > Draw areas off
  turns the lines off too.
- A line goes at once when one of the two dies, when the fight ends and when the module is turned off.

Fixes
- Broodcommander Axelus: the end of Searing Chains and of Searing Wound on another player was not recognized in the
  combat log (the final dot was read as part of the name).
- An error in the version check when the player was missing from the raid's list.

Tried in game on test clients: Buru in his instance, up to the end of the chase, and the drawing on flat ground, slopes
and stairs. Ezzel: his target was the player he charged in 29 charges out of 29 in raid recordings; the line was seen
with a simulated cast. Not seen in a real raid.

## 2.0.72 (2026-12-23)

Nothing to set: bars look the same as before and the kill records are kept. Everything below is in the options
window (/bw).

- Boss statistics, at the top of the page of each boss: kills, best time, wipes, best attempt and last attempt with
  the health the boss had left. Attempts of less than 30 seconds are not counted. Several bosses: the average of
  their health (0% for a dead one).
- "Bomb 3", "2", "1" in /say before the player explodes, with the option that already says it: Living Bomb (Baron
  Geddon), Mutating Injection (Grobbulus), Burning Adrenaline (Vaelastrasz). Stops when the debuff goes, when
  the player dies and when the fight ends.
- /break 5 (or /bwbreak 5): a break for the raid, with a bar and messages before the end. /break 0 stops it. For
  the leader and the assistants, like the pull timer. It goes on after a /reload.
- The taskbar button of the game flashes at a pull timer, at the end of a break and at a ready check when the game
  is in the background. Needs ClassicAPI or UnitXP_SP3.
- Bars: width, height, font, text size, space between bars, seconds left when they are emphasized. Seen at once on
  the bars that are up.

Tried in game on test clients, two players in a raid for the break, the flash and the /say of Baron Geddon. Not seen
in a real fight: Grobbulus, Vaelastrasz, the statistics of fights with several bosses.

## 2.0.71 (2026-12-22)

Monsters of the same name: the raid mark (skull, cross...) of the one that acts, live in its bars and in its
messages. Needs SuperWoW. When nothing tells which monster it is, no mark is shown.

Each its own bars, side by side ("Fear CD", "Fear CD 2")
- Ahn'Qiraj: Anubisath Warder, Anubisath Defender, Qiraji Champion. Ruins: Anubisath Guardian.
- Naxxramas: Deathknight Captain (whirlwinds), Crypt Guards of Anub'Rekhan (web, enrage).
- Karazhan: Dark Rider Champion, Phantom Servant, Crumbling Protector. Zul'Gurub: Gurubashi Berserker.
- Emerald Sanctum: Sanctum Dragonkin, Sanctum Wyrm. Timbermaw Hold: Roar of the Ursa, Euyonalia.

In their messages
- Living Monstrosity (Lightning Totem), Hive'Zara Soldier (Retaliation), Qiraji Mindslayer (under 20%),
  the spider of High Priestess Mar'li, Timbermaw Hold (illumination, blessing, Ursol's Command, Ancient Rage).

One bar, with the mark of the only one it can be
- Anubisath Sentinel: "Sentinel has Thorns" with its mark now, in place of "Skull has Thorns", which stayed
  wrong when the mark changed. The name of the mark is kept when marks are not shown.
- Reflections of the Anubisath Defenders and Guardians; Manascale Drakes; Rend and Gyth.

Checked by tests outside the game. Tried in game on a test client, two of each summoned and marked by hand:
Gurubashi Berserker, Anubisath Warder, Anubisath Defender, Deathknight Captain. The rest not tested in game.

## 2.0.70 (2026-12-22)

A review of the whole code. Checked outside the game by tests; the timer bars and
the Dark Reaver were also tried in game on a test client. The rest was not tested in game.

Boss modules that stopped or stayed stuck
- "Priest Healer Profile" switched off Target Monitor, which starts the boss modules by target. It keeps
  it now.
- Ancient Core Hound, Lava Surger, Firelord, Flesh Hunter, Anubisath Guardian, Living Monstrosity,
  Gurubashi Berserker, Twin Golems: the module lasts until the last one dies, not the first.
- Skeram, Solakar and Razorgore: nothing is left over from the try before, or from a lost orb.
- Keeper Gnarlmoon: no more "Owls Enraged!" once the owls are dead. Incantagos: the Guided Ley-Beam
  alert, never sent until now. Mephistroth: the mark of Doom is given back. Karrsh: alerts past their time.

Options
- Alerts follow their own option, and only this one: Loatheb (first bars), Gothik (Teleport), Kel'Thuzad
  (Frost Blast frame), Baron Geddon and Mandokir (circles, mark), Thaurissan (runes on you), Anubisath
  Defender and Guardian (your own reflected spell), Jeklik, Rend, Chromaggus (tranq call-outs), Chess, Rupturan.
- Pull Timer, Soulwell, the anchor of the warning signs and Emphasize: options that did nothing work.
- Removed, as they never had an effect: RaidWarn's "Whisper" and "Show whispers", Common Auras' "Broadcast".

Raid marks
- Dark Reaver of Karazhan: the bar and the message of a Lurking Shadow show the raid mark of this shadow.
- Lord Blackwald II, Rajaxx and Anubisath Guardians: the player gets their own mark back.
- Anubisath Sentinels: the bar names the mark really put ("NoIcon has Knockback"); the assistants leave
  the leader 1 s to mark. Rend and the Brood Queen's eggs: only the right target is marked.

Small corrections: Warning Sign, Tranq, Spell Requests, Proximity, Mage Tools, Colors, Farclip, Threat,
Combat Announcement, Sound; Kel'Thuzad, Thaddius, Kazzak, Nerubian Overseer, Captain Kromcrush, Taerar, Wushoolay, Jin'do,
Hazza'rah, Sulfuron, Anomalus, Chess, Nefarian, Axelus. Kurinnaxx, Drifting Avatar of Sand, Partath and
Karrsh: the same news told by several raiders is handled once per second.

Less work for the game
- Timer bars are drawn again only once they moved by a quarter of a point: about half the time in game
  (5 bars: 6.1 -> 2.8 microseconds per frame). A bar started again after a pause no longer shows "0".
- Combat lines are compared faster, UNIT_AURA is not received unless Zombie Food is on, the proximity
  window and Onyxia's breath read less.
- Dead code removed, with the Raid Officer plugin: the game already lets assistants move players between
  groups, and what the plugin added changed nothing (tried in game).

## 2.0.69 (2026-12-22)

Modules no longer read a creature's target, health or presence over and over: with ClassicAPI and
nampower the client tells each change, and the module reacts at once instead of at its next look
(0.25 to 1 s later). Without these DLLs it is looked at as before. Same alerts, bars and marks, except:
- Marks on a boss's target (Ouro, Twin Emperors, Broodlord, Gri'lek): the leader or assist who puts
  them no longer has to target the boss.
- Thaddius, Concavius, Thekal, C'Thun's stomach and Four Horsemen health, Thaurissan's floor warnings
  and Shazzrah's Blink: with a DLL that gives GUIDs, nobody in the raid needs to keep the mob targeted
  once it was seen.
- Axelus: no more Lua error in the Onyxian Warder marks while a Searing Chains mark is on a player.

Changed the same way: Razuvious, Ezzel, Incantagos, Keeper Gnarlmoon and Kronn (health or target);
Nefarian's totems, Firelord's Lava Spawns, Golemagg's Core Ragers, Shades of Taerar, Firemaw's jets, the
Dark Reaver's shadows, the Ancient Core Hounds and Mar'li's spiders (seen as they appear).

For modules: `self:WatchCreature(id, names, { target, health, died, gone })` (Plugins/CreatureWatch.lua)
and `self:MarkCreatures(id, names, marks)` (Core.lua).

The follow-up itself was checked in game on a test client, on ordinary monsters: target, health and
death told in the same frame as the change, out of sight and back, a /reload in the middle of a fight,
and the same without the DLLs' functions. The boss modules were only checked outside the game
(tools/tests/test_watched_modules.lua, test_creature_watch.lua); not yet tried in a raid.

## 2.0.68 (2026-12-22)

New alerts. None was tried in game. All are on by default, except the two marked "off by default".

Timers from the logs and recordings of the real server
- Ragnaros: a warning when nobody is in his melee range and he starts throwing Magma Blasts (his yell
  "MY PATIENCE IS DWINDLING!", or the casts themselves with nampower). The text of the yell comes from
  the server's script; one log has the casts, 2.5 s apart.
- Majordomo: Teleport. He has two timers, so there are two bars, each restarted by its own casts:
  10-30 s after the pull, then 20-30 s (16 fights). Each cast moves two players in the same moment, so
  the player moved does not tell which timer it was: the one that has waited the longest is. Message:
  the threat on him is dropped. Needs SuperWoW on one raid member.
- Onyxia: the whelps of phase 2. 16 of them 17 s after her yell, the next wave 38 s later, then one
  every 33 s, until phase 3 (9 fights).
- Nefarian, phase 1: Lord Victor Nefarius' next Shadow Bolt Volley, every 15 s (21 fights).
- Jin'do: Banish, 15-30 s after the pull, then 15-35 s (15 fights), and who is in the skeletons' pit.
- Thekal: Zealot Zath's Sweeping Strikes, 13 s after the pull, then 22-26 s (14 fights). Off by default.
- Mandokir: Mortal Strike, 5 s on its victim, 15 s before he can use it again. Off by default.

From the server's scripts only (no log)
- Gehennas: new module. Gehennas' Curse (5-10 s after the pull, then 25-30 s; mages and druids are told
  to decurse), and a warning when you stand in Rain of Fire.
- Moam: Arcane Eruption, when his mana is full. Ayamiss: Enrage at 20% health. Rajaxx: Enrage at 30%.

## 2.0.67 (2026-12-22)

Corrections after a night of checks on the test server. Order of trust: logs and recordings of
OctoWoW, then what was seen in game on the test server, then the server's scripts alone. The bosses
of AQ20, AQ40, Naxxramas, Emerald Sanctum, upper Karazhan and the world bosses have no OctoWoW log
yet: their changes rest on the test server. Not tested in game.

Missed or wrong alerts
- Kurinnaxx, Fankriss, Gluth: the first Mortal Wound (told without a number) counts too.
- The Prophet Skeram: the real one is told from his images by his maximum health; also marked in
  raids of any size.
- Viscidus: 150 hits, physical abilities counted with the white hits; the count is set again by the
  50 and 100 marks (crack, shatter) and he thaws after 15 s.
- Thaddius: phase 2 is announced only when both adds die within 5 s; it starts, with the 5-minute
  enrage, 4 s after the emote of the tesla coils (was 3).
- Loatheb: Inevitable Doom every 15 s from the 7th on.
- Ezzel: found by his name in every language. Howlfang: his 50% yell no longer announces Bloodfrenzy.
- Rend: the module starts afresh on the try after a wipe. Drakkisath: a guard dead before the pull
  counts. Emberseer: only his own Fire Nova.
- Berserk of the Twins, Grobbulus and Hakkar, Vengeance of the Bug Family (when Vem dies), berserk
  of Lord Kazzak (his three yells): the sentences the server really sends.
- The Bug Family: the 15-minute enrage bar is gone (no such enrage). Twins: Berserk after 1 hour.
- Emeriss: new option, warns when you stand in a Spore Cloud.
- Ouro: with SuperWoW, his submerge is told by its cast instead of by nobody targeting him.
- Mossheart: Dredge Sickness is told before 50% and before 25% of his health.
- King Gordok: only his own War Stomp, Mortal Strike and Charge.

Timers from the logs
- Axelus: Warders at 15 s then every 45 s, one more with his yell (it no longer moves the bar); his
  last words are recognized.
- Hazza'rah: Sleep 12-15 s, Chain Burn from the pull. Lord Blackwald II: adds at 31 s then 44-51 s; the
  Boon is a message, no longer a 15 s bar. Araxxna: eggs at 30 s then 28-34 s. Howlfang: curse 50 s.
- Rend: the 7 waves come every 34 s, whether the last one is dead or not.
- Epochronos: Death & Decay (2 s cast, damage on you), Devouring Plague 24 s. Antnormi: roar 5 s after
  the emote, every 25 s.

Timers measured on the test server
- Keeper Gnarlmoon: Lunar Shift 26 s. Incantagos: Ley-Line Disturbance every 30 s, no Ley-Beam bar
  (it comes at random).

Timers from the server's scripts only
- Huhuran (Frenzy, Noxious Poison; no more 5-minute enrage), Anubisath Warder and Defender, Lord
  Kazzak, Erennius, Sanctum Wyrmkin, Captain Kromcrush, King Gordok, Solakar's waves, Noth's 4th
  balcony, Mephistroth's Shackles.

Removed, because the server never sends them: Gri'lek's Sweeping Strikes, Thekal's Frenzy, Heigan's last
emote, Kel'Thuzad's speed run yell, a second yell of Ysondre, the 5-minute mine bars of Alterac Valley.

Texts: Cause Insanity on Chinese clients, Nefarian's priest call, the Lava Spawn marks option, Alterac
Valley closing in "seconds".

## 2.0.66 (2026-12-21)

Icons with the time left over four more bosses (World Icons option of each module; the time needs
DucielPerf 1.4, an icon without time 1.2).

- Baron Geddon: the Inferno icon over him with the 8 s it lasts (Spell.dbc; 7.92-8.02 s from the
  aura's gain to its loss in 14 Molten Core logs). Shares the module's World Icons option with Living
  Bomb. Seen in game over a summoned Geddon: the icon sits just over his head.
- Azuregos: the Reflection icon over him with the 10 s it lasts (Spell.dbc; no log of him).
- Brood Queen Araxxna: an icon over each of the two Skitterweb Eggs with the time until they hatch
  (the server's eggs hatch 20 s after they appear; in the logs an egg was seen 19.4 s before its
  spider). The eggs are found as they appear (Skitterweb Egg added to the creature numbers). Needs
  the Egg Spawn Alert option too.
- Chromaggus: the icon of the next breath over him from 10 s before it, with the time left (the
  breaths come every 30.0 s, ±0.1 s, in the Blackwing Lair logs), then a bigger icon with the 2 s of
  the cast. Same clock as the breath bars; a question mark until the breath is known. Needs the
  Breaths Alert option too.

Tested off-game (tools/tests/test_spell_icons.lua). The heights of the Azuregos, egg and Chromaggus
icons were not seen in game (summoning Chromaggus outside Blackwing Lair crashes the server).

## 2.0.65 (2026-12-21)

Two fixes in Ruins of Ahn'Qiraj, from the server's scripts (no AQ20 log or test in a raid yet).

- General Rajaxx (#65): the module now ends after a wipe, never between two waves. The raid leaves
  combat between the waves, so the usual check stays off; instead the module ends when Rajaxx yells
  "Run if you want cowards! It will do you no good!" (the server resets the event when a mob of a
  wave evades), when the whole raid is dead, or when no raid member has been in combat for 4 minutes
  (the server sends the next wave at the latest 180 s after the last one, and puts the zone in
  combat with it). Andorov's yell starts the next attempt as before.
- Ayamiss (#63): the larva bar goes when Paralyze fades (the events were not listened to). The larva
  only walks to a player who has Paralyze: once it fades (10 s, a death, a broken stun) the larva
  stops and can hurt no one. The Chinese client's Paralyze sentences, which were the English ones.

## 2.0.64 (2026-12-21)

Naxxramas, from the server's script (not tested in game: Naxxramas isn't out on the server yet).
- Grand Widow Faerlina: a silence (Widow's Embrace) 60 s or more after the last enrage showed
  nothing; it now shows the message and the Boss Silenced bar, and the enrage bar says 30 s, as the
  server does (the next enrage comes in the time left, but never sooner than 30 s). After her Enrage
  is taken away, the next one is counted from when it came (60 s), no longer 61 s from the silence.
  The silence is also seen with the mind control bars turned off.
- Sapphiron: the Enrage alert (off by default) now fires, on her emote "Sapphiron enrages!" or the
  Berserk buff line; it never could before.

## 2.0.63 (2026-12-21)

Incindis' eggs and Viscidus' globs are found sooner, through a new tool shared by the boss modules:
`self:OnCreatureAppear(id, names, handler [, seconds])` (Plugins/CreatureAppear.lua) tells a module
once about each living creature of some names in sight, those already there at once, then each one
that comes, until the module stops it, its time is up or the fight ends. With DucielPerf after 1.2 it
asks the DLL only for these creatures, by their number, every 0.1 s; with an older DLL it reads the
list of every creature around every 0.2 s, as before; without the DLL, the targets of the raid.

- Incindis: each egg gets its circle and its icon within 0.1 s of coming (0.2 s before), for the same
  3 s at most. Alerts, bar and timers do not change.
- Viscidus: the glob count starts when the first glob comes, and the frost count when Viscidus comes
  back, found by the DLL too (before: only when a raid member targeted one, every 0.5 s). The glob bar
  no longer starts over while the globs live.
- The numbers of Viscidus (15299) and of the Glob of Viscidus (15667), from the server's database.

## 2.0.62 (2026-12-21)

No spell name over the taunt icons any more: on a pack, the "Challenging Shout" of each mob covered
the screen. The icon, the time left and who taunted stay, for single-target and AoE taunts; target
dummies keep their name, and the bar and the message of the AoE taunts don't change. Only tested
off-game.

## 2.0.61 (2026-12-21)

A monster's raid mark (skull, cross...) beside its name, in the bars and the messages on the screen.
Tried in game on a test client, alone: the Twin Golems and two Flamewaker Priests with their real
spells, marks set, changed and removed, two monsters of the same name, narrow, wide and reversed
bars, messages in the raid warning frame and in MSBT. The other bosses below were only tested
off-game, and none of it in a raid.

- Bars: the mark stands before the text, and follows the monster's while the bar is up. On a bar too
  narrow for it, it goes to the left of the spell's icon. Messages: the mark at the time they appear.
- Bosses: Twin Golems, Lucifron (Dominate Mind), Sulfuron (Dark Mending), Lava Surger, Ancient Core
  Hound, Bug Family, Four Horsemen, Thaddius (Stalagg and Feugen), Thekal, Rajaxx, Solnius and
  Erennius, King (Karazhan chess). The Wyrmguards' bars had one already: it is now before the text,
  and their Bronze message has it too.
- Never a guess: when several living monsters have the same name and nothing tells which one it is,
  there is no mark. Same thing while two priests cast at once.
- Texts, bar names, syncs and what is sent to the raid don't change. New option "Show raid marks"
  ("Mob Marks" in the general settings, /bw mobmarks), on by default.
- Needs SuperWoW, and ClassicAPI for the mark inside a text (without it, the mark is on the left of the
  bar's icon and messages have none). Nothing changes without SuperWoW.
- With SuperWoW, the "Interrupt!" messages of Dark Mending and Dominate Mind come 0.05 s later, the time
  to know who casts.

## 2.0.60 (2026-12-21)

The time left over whoever has a dangerous effect, for 9 spells of Molten Core, Blackwing Lair and
Onyxia's Lair. Tried in game on a test client, alone: Molten Bulwark, Dark Mending and Searing Chains
with the real spells, the height over Ezzel with a simulated cast. The others were only tested
off-game, and none in a raid.

- New icons over the players hit, one each, with their name and the time left: Burning Adrenaline
  (Vaelastrasz, 20 s), Alchemist's Fire (Alchemists, 8 s), Dominate Mind (Lucifron, 15 s), Shadow
  Command (Nefarian, 15 s), Conflagration (Razorgore, 10 s) and Searing Chains (Axelus, 12 s). They
  stand over the raid mark, and go as soon as the effect is dispelled or ends.
- New icons over the monster: Molten Bulwark on the golem that has it (15 s), Dark Mending on each of
  Sulfuron's priests while they cast (gone if interrupted), and Transmute to Gold over Ezzel (the real
  length of the cast, longer with Curse of Tongues).
- Each has its own option, on by default ("... World Icon"). Icons go on death and at the end of the
  fight, except the debuffs that stay after the boss dies.
- Needs the DucielPerf DLL 1.2 or newer (1.4 for the time); nothing changes without it. Dark Mending
  also needs SuperWoW: without it, nothing tells which priest is casting.
- Axelus: the warning on your screen when you are chained had an image the game doesn't have. It now
  shows the spell's own image.

## 2.0.59 (2026-12-21)

Incindis: the time left over the eggs and over him. Tried in game on a test client, alone (3 eggs,
one of them killed, 2 Fire Novas); not in a raid.

- New icons, with the new "Egg and Fire Nova World Icons" option: over each egg with the time before it
  hatches (larger over the large one), and over Incindis while he casts Fire Nova. They end with
  the bar and the circle, and an egg found late shows the time really left.
- An icon goes when its egg hatches or dies, when the cast is cut, and at the end of the fight.
- Icons and circles work without each other. The eggs' icons also need the "Incendic Eggs" option.
- Needs the DucielPerf DLL 1.2 or newer (1.4 for the time), and SuperWoW for Fire Nova.

## 2.0.58 (2026-12-21)

Incindis' eggs (2 small and 1 large, once per fight, at 50%). Tried
in game on a test client, alone: alerts, circles, an egg killed, the 3 hatching; not in a raid.

- New alerts, with the "Incendic Eggs" option: "EGGS! Kill them or stay 10 yards away!" with a sound
  when they come, and "Eggs hatch in 3 sec - GET AWAY!" with the "run away" voice 3 s before their
  explosion. One of each per wave.
- New areas, with "Draw Danger Areas": the 10 yards of the explosion around each egg, yellow for the
  small ones (2000 fire damage), purple for the large one (2750). An egg's circle goes when it dies
  or hatches, and all of them at the end of the fight. Needs the DucielPerf DLL.
- The start of the eggs' cast never came in the raid recordings (6 waves): they are found in
  DucielPerf's list of the mobs around, by number with a DLL after 1.2, else by name.

## 2.0.57 (2026-12-21)

Lava Surger: one alert for each Surge, for the player it charges, no more for everyone it hits.
Tried in game on a test client, alone with one Surger; not in a raid.

- Measured in the Molten Core logs of 23 evenings (522 charges): a Surge hits 5.5 players and pets on
  average, up to 27. It gave about 5.4 messages a charge, and the sound and "S T A C K" sign to all of
  them. The target now comes from the cast, as it leaves: before the hits, and in any language.
- Two Surgers charging at once give one alert each. A charge that crits or is resisted counts too.
- When nobody in the raid can tell the target (no SuperWoW, nampower, or too far): one "Someone
  failed to stack on the Surger" for the charge, without a name, sound or sign.
- Raids with several versions: the messages of older versions (one for each player hit) are ignored.
  Raiders with an older version keep the old alerts until they update.

## 2.0.56 (2026-12-21)

Ebonroc's Shadowflame Spark waves (issue #179), measured in 22 Blackwing Lair fights (169 waves).
Not tested in game.

- The "Sparks (N)" bar and message came 2 s early from the 2nd wave on: the second wave comes 10 s
  after the first (which is still 16 s after the pull), then every 8 s.
- A Wing Buffet cast over a wave (the third one, at 90 s) delays the next one by 1 s: the bar
  follows, even with the Wing Buffet alert off. It was 3 s early from the 11th wave on.
- A late frame no longer adds up from wave to wave.

## 2.0.55 (2026-12-21)

Clients not in English, tried in game (issue #147):

- A boss turns its module on, and its death ends it, under the name the server gives it. The names of
  creatures come from the server, and many are not those of our translations (Maexxna, Grobbulus and
  Heigan in Chinese, the Firelords of Molten Core in most languages): their module never came on.
  The new `MobNames.lua` has the server's names for the creatures BigWigs looks for, and all the
  modules use it: activation, wipe and death checks, marks, world icons, areas, health bars, clicks
  that target a mob, Nefarian's drakonids and corrupted totems.
- French and Korean clients have no zone names in their files: the game says "" everywhere, so no
  raid pack was loaded and BigWigs stayed off in Stratholme, Dire Maul and The Black Morass. The zones
  are now known by their number there, and whenever the client gives a name BigWigs does not know
  (Portuguese). It needs ClassicAPI, which the OctoWoW client has.
- Tried on a test client in French, German, Spanish, Russian, Korean, Simplified Chinese, Portuguese
  and English: login, options window, Test, every raid pack, Stratholme outside a group, and bosses
  of Molten Core (Naxxramas in Chinese) targeted and killed. Not in a real raid.
- No change for English clients. The sentences of the fights are still mostly in English only: the
  timers that wait for a translated sentence do not start in another language.
- For modules: compare a mob's name with `BigWigs:IsMob(UnitName(unit), "English name")`, its death
  line with `BigWigs:IsMobDeath(msg, "English name")`, and target it with `BigWigs:MobName("English
  name")`; tools/tests/test_mob_names.lua checks it.

## 2.0.54 (2026-12-21)

Alerts that fired wrongly, or without their option. Measured on raid recordings and covered by
tools/tests/test_false_alerts.lua; not yet tested in game.
- Onyxia, Fireball: the bar, raid mark and sign go to the player the Fireball is cast at. They were
  read 0.1 s after the cast starts, when Onyxia often looks at the next target already (right in only
  107 of 225 Fireballs in 8 recordings; right in all of them when read at the start). With her target
  unknown, nobody is marked or warned (it was the previous target again, issue #49). The marks go back
  5 s after the last Fireball of a series, no longer at the end of the fight only.
- Onyxia: with Fireball off, no more raid mark or sign (issue #70).
- Chromaggus: a "???" from a raider without nampower, arriving up to 5 s after the shield told the
  school, no longer removes the vulnerability bar (issue #39). Without nampower in the raid, nothing
  changes.
- Lord Kazzak: "Healed Lord Kazzak by dying!" only for raid members, not for pets or players outside
  the raid, also when an older version sends it (issue #107).
- Buru: new option "Raid Icon on Watched Player", on by default, for the skull (issue #70). The
  player's own mark comes back afterwards.

## 2.0.53 (2026-12-21)

- Ebonroc: the Shadow of Ebonroc CD bar starts again after each application (it was shown at the
  pull only, issue #36): 8 s after the pull, 10 s after the first one, then 8 s. Measured in the logs
  of 22 pulls, 201 casts. Wing Buffet can delay a cast by up to 1 s; after a resisted one (1 of the
  201) there is no bar until the next.
- Firemaw: the first Shadow Flame bar is 16 s instead of 14 s (issue #32; 15.8-16.0 s in 22 pulls).
- Not tested in game; tools/tests/test_drake_timers.lua.

## 2.0.52 (2026-12-21)

Zul'Gurub. Checked against 3 recorded raids, 16 Chronicle logs and the server's script; tests in
tools/tests/test_zg_modules.lua. Not tested in game.
- Jeklik: "Swarm of Bats! AoE!" had no trigger. It now comes from her emote ("Jeklik emits a
  deafening shriek, calling for help."), and the "Bat Swarm" bar starts again: 40 s after the pull
  (was 45), then every 65 s, until phase 2. The sentence and the times come from the server's script:
  in every logged fight she was under 50% before 40 s, so no swarm has been seen (#50).
- Mar'li: the spiders that come 20 s after the pull are announced, and one gets the Skull, as soon
  as someone targets one. Before, it took the death of one of them. With "Spider Adds Alert" off,
  no Skull is put any more (#57).
- Gurubashi Bat Rider: the explosion alert only looks at the end of the emote, so it works whether
  or not the server puts his name in it. It does today: the alert already worked in English (#61).
- Gri'lek: the Skull on his target is asked once per target instead of every 0.5 s; fixed on
  19 Dec, now covered by a test (#60).

## 2.0.51 (2026-12-21)

- New: `/bw testmode`, a test mode to try a boss module alone (issue #144), also in the options
  window (General). Off by default, kept per character, no effect in a raid group. Outside one:
  - BigWigs stays on, after a /reload or leaving the group too. A chat line says so each time, and
    the icon's tooltip shows it. Turning it off outside a raid group turns BigWigs off, as before.
  - A module enabled while you are in combat looks for its boss at once instead of at the next pull.
    Only in test mode: in a raid, a /reload during a fight would start its timers late, for every
    raider whose module is not engaged.
  - Nothing is sent to other players: syncs only work for you, and the say, raid or whisper lines
    are printed in your chat window instead.
- The raid zone is read again when BigWigs comes on, so that targeting a boss enables its module even
  when the zone's name was not known yet (login or /reload in the instance).
- For modules: send chat with `BigWigs:SendChat(msg, channel)`, not `SendChatMessage`.
- Checked in game on a test client, alone in Molten Core with a summoned Lucifron: BigWigs on, also
  after a /reload; the module engaged at the pull, and at once when enabled during the fight;
  nothing sent; BigWigs off again with the mode. Not seen in a real raid group.

## 2.0.50 (2026-12-21)

- Onyxia, Deep Breath: the band turns red on the line she breathes along, from her "takes in a deep
  breath" emote to the end of the fire (about 9 s). It left that line when the fire started: the 12
  Heated Ground areas were taken for her flight path, but they are always in the same places, in the
  egg pits (19 breaths in 7 recordings, 3-21 Dec). They now only tell when the fire starts and ends;
  the place comes from the spot she hovers at. The emote or the fire alone is enough.
  Checked with the recording of the 21 Dec raid, played back in a test client and in
  tools/tests/test_onyxia_breath.lua (its 4 breaths); not yet in a live raid.

## 2.0.49 (2026-12-21)

Clients not in English: zones were compared to their English name in many places, so part of BigWigs
never started there (issue #147). Zone names taken from the client's own files (AreaTable.dbc,
WMOAreaTable.dbc). Checked outside the game for the 8 languages; not yet tested in game on such a
client. Nothing changes on an English client.
- The Black Morass, Dire Maul and Stratholme turn BigWigs on outside a raid group; the Alterac Valley
  and Arathi Basin modules start in their battleground.
- Timbermaw Hold: 8 of its boss modules were never enabled. Upper Karazhan: The Rock of Desolation
  is recognized.
- Zones with two names in one language, depending on the part the player is in: both are accepted
  (German: The Black Morass, Blackrock Spire; Spanish: these two, Blackwing Lair, Dire Maul,
  Timbermaw Hold). French Feralas corrected.
- Modules enabled or reset by a part of the instance: Ragnaros, Sapphiron, Kel'Thuzad, Gothik,
  C'Thun, Emberseer, Rend, Solakar, the Mad Servants, Atiesh.
- Danger areas, view distance in Karazhan, Razorgore's orb, Kronn's health frame and the Blood Ring
  announcements know the zone too.
- Lua errors at the start of a fight: the four Dragons of Nightmare, the Twin Emperors and the
  Mindslayers looked for other modules by their English name. Same for the Test button in Spanish.
- For modules: `BigWigs:InZone("English name"[, text])` instead of comparing `GetRealZoneText()`,
  `GetZoneText()` or `GetMinimapZoneText()` (Zones.lua).
- Still missing: most combat sentences in every language but English and Chinese, so the timers
  that read them don't start; no official zone names were found for Traditional Chinese.

## 2.0.47 (2026-12-21)

A boss module turned off then on again gets all its events back (issue #162). Reproduced and checked
on the mock client; not tested in game.
- C'Thun, Ragnaros, Gothik, Sapphiron, Kel'Thuzad, Atiesh, Emberseer, Rend, Solakar and the Mad
  Servant follow the part of the zone you are in, to start by themselves or to reset after a wipe.
  This stopped working until a /reload once the module had been off (boss dead, raid group left).
  Kel'Thuzad's engage yell had the same problem.
- A module stopped then started again by hand (/bw, options window) sees the pull, the wipe and the
  deaths again.
- A module you stop by hand (options, or Alt-click on the minimap icon) is not started again by the
  zone or by Kel'Thuzad's yell. Targeting the boss, or another raider's BigWigs, still starts it.
- For module authors: events registered in `OnRegister` are put back by the core. Turn a module off
  from code with `DisableModule`: `ToggleModuleActive(module, false)` counts as stopped by hand.

## 2.0.46 (2026-12-21)

Ezzel Darkbrewer: "CoT missing!" is harder to miss (issue #164). Not tested in game: checked on the
mock client.
- From 15% health until Transmute to Gold begins, the icon stays as long as Curse of Tongues is not
  on the boss. It was looked at once, at 15%, and shown for one second: a curse that fell off
  later was never reported.
- The icon goes within half a second once the curse is on, and at once when Transmute begins or
  the fight ends.
- One sound per absence.
- Rank 1 of the curse counts too: it raised a false alert.
- The acid and charge icons still show over this one, which comes back after them.
- The "Curse of Tongues Alert" option turns it all on or off, as before.

## 2.0.45 (2026-12-21)

The icons over the units of four bosses show the time left, like the taunt icons. Needs DucielPerf
1.4; an older one shows the icons alone, as before. Not tested in game: checked on the mock client,
and the durations against the Molten Core logs of December 2026 (none of Grobbulus yet).
- Baron Geddon: the time before the Living Bomb goes off, and the player's name.
- Grobbulus: the time before the Mutating Injection ends, and the player's name.
- Majordomo: the time left on Magic Reflection and Damage Shield, over each add that has it.
- Shazzrah: the time left on Deaden Magic (with SuperWoW: he can renew it, and without it nothing
  tells).
- The time is counted from the cast (SuperWoW), else from your own combat log. When your client saw
  neither (only another raider's sync, a unit that has just come into view), the icon has no time.
- The icons still go with the debuff or the buff, never with the time.
- For other modules (Plugins/WorldIcons.lua): `keepCountdown` in an icon spec.

## 2.0.44 (2026-12-21)

The taunt icons say when the mob is free again and who taunted it. Needs DucielPerf 1.4; an older
one shows the icon alone, as before. Not tested in game: checked on the mock client, and the
timing rules against 50 combat log files (9 to 20 December 2026).
- On the icon: the taunt's name above, the time left in the middle with a clock, the player who
  taunted below. For a target dummy: its name and the time, no player.
- The server never sends the time an aura has left on a mob: it is counted from the taunt that
  hit. A taunt by another tank starts it again, with their name; a resisted one changes nothing.
- When the start was not seen, or can't be told for certain, the icon is shown without a time.
- The icon still goes with the aura, never with the time: at zero only the text goes.
- Best with nampower 5 (resisted taunts) and its aura events, that Chronicle Companion turns on
  (`NP_EnableAuraCastEvents`): without these events, two AoE taunts of the same spell within
  6 seconds leave the icon without a time until the first is over.
- For other plugins and modules (Plugins/WorldIcons.lua): `text`, `topText`, `bottomText` and
  `countdown` in an icon spec, `timing` in a `TrackAuraIcons` spec. No boss module uses them yet.
- The test icon of the world icons shows these texts.

## 2.0.43 (2026-12-21)

Razorgore: some eggs were counted twice (issue #167). Reproduced on the mock client with the casts
of the raid of 2026-12-20; not tested in game.
- The cause: prodigeomix's BigWigs 2.0.7 uses the same sync as this fork, but without a count
  ("one more egg"). When it came just after the egg had been counted, the egg counted again, for
  the whole raid. It was a matter of milliseconds, so only some eggs were doubled.
- An interrupted Destroy Egg no longer counts: a raider without SuperWoW sees only the start of
  the cast, and guessed an egg for 14 of the 18 interrupted casts in the logs. The clients that
  see the casts (SuperWoW) now say so, and their count wins over a guess and corrects it.
- Any other report adds one egg at most, and none less than 9 s after the last one (two eggs are
  always 10 s apart). "20/20 Eggs Destroyed" can no longer show twice.
- Without SuperWoW: no egg when the orb is lost during the cast, and Mind Exhaustion ending
  during a cast no longer loses the egg.
- After a `/reload` in the fight the count is taken back from the raid. A raider who turned the
  "eggs" option off still sends the right count to the others.
- Works with raiders on older versions (the module's sync names are unchanged, one was added),
  but their own counter can still be wrong until they update.
- `/bwrazordebug eggs` lists every egg counted or refused since the pull, and who reported it.

## 2.0.42 (2026-12-20)

Taunt icons: the icon of the taunt over every mob that is taunted, for as long as the taunt
lasts (issue #166). Needs the world icons (DucielPerf DLL 1.2 or newer); without them nothing is
shown. Not tested in game: checked on the mock client only.
- Single-target taunts (Taunt, Growl, Hand of Reckoning, Earthshaker Slam, Mocking Blow), AoE
  taunts (Challenging Shout, Challenging Roar) and target dummies (Target Dummy, Advanced Target
  Dummy, Gizlock's Dummy), on trash and bosses, wherever BigWigs is on.
- Only a taunt seen on the mob counts: nothing for a resisted taunt or an immune boss. The icon
  goes when the aura fades or the mob dies. With several taunts on one mob, the newest is shown.
- With SuperWoW each mob has its own icon, even among mobs of the same name. Without it, a taunt
  is only recognised on a mob someone targets, and its texture counts only after the combat log
  has named that taunt on that mob (other debuffs share these textures).
- The icon sits above the icons a boss module already shows over that mob.
- Options in "General settings", "In the world", "Taunt Icons": on/off, and one switch for each
  kind (all on by default). `/bw taunticons` from the chat.
- Cheap in crowded rooms: a single-target taunt reads its mob only; every hostile mob around is
  read only for the few seconds after an AoE taunt or a dummy.
- Not shown, as they put no taunt aura on the mob: Masterwork Target Dummy, pet Growl, Torment,
  Suffering, Stoneclaw Totem.
- For other plugins and modules: `TrackAuraIcons` takes `hostile = true` to follow any hostile
  mob nearby, with `WatchAuraMobs` to name the mobs to read (Plugins/WorldIcons.lua).

## 2.0.41 (2026-12-19)

An options window replaces the cascading menus of the BigWigs icon. Checked in game, at 1920x1080
and 1024x768, out of combat; waiting for the end of a fight and the targeted boss were checked on
the mock client only.
- Right-click on the icon (minimap or FuBar), or the new `/bw options`, opens it. Raids and their
  bosses are on the left; the options of the selected boss, each with its description, on the
  right. It can be moved and keeps its place; Escape closes it.
- Search finds a boss by its name and an option by its name or description. The boss you target is
  on top of the list, and is selected when you open the window on it.
- A raid not loaded yet shows its bosses and is loaded when you open it. In a fight it waits for
  the end of the fight, and the window says so.
- For each boss: whether its module is running, how many options are not at their default, Start
  and Stop, and "Default options", which asks first and changes that boss only.
- "General settings" holds the options of BigWigs itself and its plugins, sorted by what they are
  about. "Move displays" shows every anchor to drag, with "Reset all"; "Edit" on an anchor opens
  the options of that display.
- Settings and the other /bw commands are unchanged.

## 2.0.40 (2026-12-19)

Outside a raid group BigWigs turns itself off, and what it had registered for was lost with it.
Checked on the mock client, not in a raid.
- A player who entered a raid before joining the group got none of its boss modules enabled by
  targeting their boss, until a /reload (seen in game on Incindis: no bar, no area). The modules
  loaded while BigWigs was off are read again when it comes on.
- After BigWigs had been off once (logging in outside a raid is enough), a boss's pull yell no
  longer enabled its module. It does again.
- Bar textures added by another addon while BigWigs was off are now listed in the bar settings.

## 2.0.39 (2026-12-19)

The areas announcing a mob's first spell after its pull (Death Talon Wyrmguard, Lava Elemental,
Smoldaris, Molten Giant, Molten Destroyer, Majordomo Executus, Ancient Core Hound, Flameguard)
were never drawn. Checked on the test server with summoned mobs, several pulled together: the
first spell of each of these eight came inside its area's time (Molten Giant and Smoldaris after
the changes below). Not tested in a raid.
- Each pulled mob now gets its area (a Lua 5.0 loop variable was nil when the drawing came).
- Nothing is drawn any more for a mob that died or left combat meanwhile, after a loading screen,
  or with "Draw cast areas" or "Draw areas" turned off; turning "Draw cast areas" off also
  removes the cast areas already drawn. A mob first seen already fighting (/reload, joining a
  fight) gets none: its pull time is unknown.
- Molten Giant: the first Smash's area shows 4.5 s after the pull instead of 6.5 (it came at
  6.3 s on the test server, before its area).
- Smoldaris: Gout of Flame is a channel, which was not heard: its area now stays while he
  breathes and the next one is announced.

## 2.0.38 (2026-12-19)

Uses two functions of the DucielPerf DLL that came after its 1.2. Without them, distances are
measured as before. Checked in the game client on a recording of a Zul'Gurub raid: same distances as
UnitXP_SP3 and same window text, every mark read right. Marks put, taken and given back in a live raid
were only checked outside the game (tools/tests/test_one_call_reads.lua).
- Proximity window (C'Thun, Kel'Thuzad, Sapphiron, Ragnaros, Four Horsemen, Incantagos, Kruul):
  the whole raid's distances are read in one call (DP_ScanPlayers), ten times a second, instead
  of one UnitXP_SP3 call per raid member. The alert comes at the same distance as with
  UnitXP_SP3: from edge to edge, both combat reaches taken off. It now works without UnitXP_SP3
  too, where it used the game's rougher inspect / trade / duel ranges.
- Raid marks put by BigWigs: a free mark is used while there is one. Marks worn by living mobs
  count as taken, even when nobody targets the mob (DP_GetRaidTargets); marks left on dead or
  despawned mobs count as free. The reading is checked against the game's own answers; when they
  differ, or without SuperWoW, the raid members and their targets are gone through instead.
  There, a raid member without a target no longer makes a free mark look taken.
- When all 8 marks are taken, BigWigs no longer gives up: it takes one put before, the least
  important first (Star, Circle, Diamond, Triangle, Moon, Square, Cross, Skull last). It never
  takes a mark it has in use itself, nor one the module leaves alone (Skull and Cross for the
  Blackwing Alchemists). This is with any DLL version, or none.
- A mark taken this way goes back when the effect ends: to the raid member, also when they were
  marked themselves meanwhile; to a mob still alive and in sight with the new DLL only.
- Blackwing Alchemists and the Timbermaw trash give marks back through the Core's functions.
- For modules: `proximityYards` (and `proximityFilter`) replace `proximityCheck`, which still works.

## 2.0.37 (2026-12-19)

Ground areas (Rain of Fire, Flamestrike, Molten Ground, Onyxia's Heated Ground...) show and go in
the very frame the server sends them, with a DucielPerf DLL newer than 1.2 (not published yet).
Before, they were looked for 4 times a second: 0.13 s late on average, 0.23 s at worst. Nothing
changes with DucielPerf 1.2 or older.
- The areas are still checked once a second: one the DLL did not tell of is drawn all the same,
  one gone without a word is removed. If that happens, BigWigs looks 4 times a second again until
  the next /reload; /bwareasdebug says so.
- Onyxia's Deep Breath band is drawn 0.1 s after the last of its Heated Ground areas.
- Checked in game on the test server with a player's and a Blackwing Spellbinder's areas: drawn and
  removed in the frame of the call, also when going away and coming back and after a /reload. Not yet
  seen in a raid; Onyxia's breath was only checked outside the game (tools/tests/test_area_calls.lua).

## 2.0.36 (2026-12-19)

Monsters are told by their number instead of their name, with a DucielPerf DLL newer than 1.2
(not published yet). Nothing changes with DucielPerf 1.2 or older, or without it.
- Areas, icons and marks on monsters found around you (cleave range, breaths and stomps before
  they come, Garr's Firesworn, Dream Fog, Corrupted Totems, Majordomo's adds, Core Ragers,
  Shadowflame Sparks...) also work on a client that is not in English, and on a monster the
  client still calls "Unknown".
- The end of a fight with several monsters of the same name (Blackwing Alchemists, AQ40 trash...)
  finds those still alive in any language too.
- The targets of cleaving monsters, Core Ragers and Shadowflame Sparks are read in one call
  instead of one per monster; a cleaving monster that comes into range gets its circle within
  0.25 s instead of 1 s.
- The numbers (Plugins/CreatureIds.lua) come from the server's combat logs and its published
  database; a monster without a sure number is still found by name.
- Checked in game on the test server, English client: numbers and targets read, and DucielPerf 1.2
  as before. Other languages were only checked outside the game (tools/tests/test_creature_ids.lua).

## 2.0.35 (2026-12-19)

BigWigs loads on clients that are not in English. Before, French, German, Russian, Korean and
Chinese clients got more than 50 errors at login and no BigWigs at all; Spanish ones lost part of
it. Checked outside the game for the 8 languages (tools/tests/test_locales.lua); not yet tested in
game on such a client.
- Translation tables: no more entries that stop the file (a value left to `true`, or a key English
  does not have), in Babble-Boss, Babble-Spell, the Messages and Range plugins and 51 boss modules.
- Boss, spell and zone names that existed in English only and stopped The Black Morass, Emerald
  Sanctum, Karazhan, Upper Blackrock Spire and the Common Auras plugin: added in every language.
- Zones: names corrected to what the client shows, or the boss modules of the zone did not load
  (French: Zul'Gurub, Ahn'Qiraj, Ashenvale; German: Ashenvale; Spanish: Blasted Lands; Russian:
  Blackrock Spire and seven outdoor zones).
- King Gordok and Onyxia: clients in a language these modules do not have show English, not Chinese.
- The three Babble libraries have a higher revision and load even after a broken copy of them in
  another addon.
- No official name was found for these, left in English: Hand of Protection and Grace of the Sunwell
  (French, Korean, Traditional Chinese; the second in Russian too), six zones in Traditional Chinese,
  a few options of Messages (German, Spanish) and Range (German, Korean).

## 2.0.34 (2026-12-19)

The last three modules with their own death check use the one of the Core. Checked outside the
game (tools/tests/test_last_mob_death.lua); not yet tested in game.
- Anubisath Sentinel: the module ends half a second after the last Sentinel dies. Before, it
  ended at the fourth death counted: your own killing blows were not counted, a pull with fewer
  than four left only ended with the wipe check, and a fifth one still alive was ignored. The
  next pack enables the module again when someone targets it.
- Deathknight Captain: same check as Deathknight Cavalier. A Captain just killed no longer
  counts as still fighting, and a living one is also found by its nameplate (SuperWoW) or nearby
  (DucielPerf), not only when someone targets it.
- Azuregos: he is alone, so his death ends the module at once. Before, the module could stay on
  after his death if a raid member's target still showed him in combat.

## 2.0.33 (2026-12-19)

Vaelastrasz and Nefarian: the raid marks on players use the shared functions of the core, as
Baron Geddon and Lucifron do since 2.0.30. Same marks (Burning Adrenaline: Square on the tank,
Skull on anyone else; Nefarian's mind control: Triangle), same options, still for the raid
leader and the assistants. Nefarian's marks on the totems do not change. Checked outside the
game (tools/tests/test_player_marks.lua); not yet seen in a raid.
- When the Burning Adrenaline or the mind control ends, the player gets back the mark they
  wore before, instead of losing it. If the module took its mark from someone, they get it
  back.
- A mark someone puts on the player meanwhile is left alone.
- If the end of the spell is not seen, the mark goes back 1 s after it should have ended, and
  at the latest at the end of the fight.
- Turning the option off during the spell no longer leaves the mark on the player. For
  Vaelastrasz, the bar, the circle and the sign go away as well.
- Nefarian: a death in the raid no longer takes the mark off a player who was not
  mind-controlled.

## 2.0.31 (2026-12-19)

One death check for the mobs that come several at a time. Checked outside the game
(tools/tests/test_last_mob_death.lua); not yet tested in game.
- Twelve modules use the Core check of 2.0.24 (`multipleMobs`) instead of their own copy:
  Hive'Zara Soldier, Qiraji Brainwasher, The Prophet Skeram, Sanctum Dragonkin, Dreamer,
  Supressor, Wyrm and Wyrmkin, Dark Rider Champion, Phantom Servant, Deathknight Cavalier and
  Gurubashi Bat Rider. The end now comes half a second after the last death. A mob just killed
  no longer counts as still fighting, and a living one is also found by its nameplate
  (SuperWoW) or nearby (DucielPerf), not only when someone targets it.
- Skeram: his own death still ends the module at once, at his yell; the check is for his images.
- Deathknight Cavalier: a Death Lord killed last by someone else ends the module too. Before,
  only your own killing blow on him did.
- All modules: your own killing blow is recognized with the client's own sentence, also where
  our translation of it was wrong (Chinese, German, Spanish).

## 2.0.30 (2026-12-19)

Baron Geddon and Lucifron: the raid marks on players use the shared functions of the core.
Same marks (Skull on the bomb, Triangle on the mind-controlled player), same options, still
for the raid leader and the assistants. Checked outside the game
(tools/tests/test_player_marks.lua); not yet seen in a raid.
- When the Living Bomb or the mind control ends, the player gets back the mark they wore
  before, instead of losing it. If the module took its mark from someone, they get it back.
- A mark someone puts on the player meanwhile is left alone.
- If the end of the spell is not seen, the mark goes back 1 s after it should have ended,
  and at the latest at the end of the fight.
- Turning the option off during the spell no longer leaves the mark on the player.
- Lucifron: a death in the raid no longer takes the mark off a player who was not
  mind-controlled.
- Core, for every module: when the same mark goes to two players at the same instant, before
  the server has answered, the first one also gets their own mark back.

## 2.0.29 (2026-12-19)

Cleanup after the code audit. Nothing changes in the fights. Checked outside the game
(all the test suites, with and without ClassicAPI); not yet tested in game.
- "Priest Healer Profile" asks for a confirmation: it replaces many of your settings, and one
  click was enough. Nothing changes if you refuse.
- The AutoReply plugin is removed: it never sent any reply. Its old saved settings are ignored.
- Dead code removed: functions nothing called, syncs handled but never sent, event
  registrations without effect, unused constants, icons and texts.
- Sentinels: the bars cleared at the start of the fight are written as one loop instead of 81
  lines.

## 2.0.28 (2026-12-19)

Fixes from a code audit. Checked outside the game (tools/tests/test_fight_end.lua); not yet
seen in a raid.
- Thaddius: every polarity change is announced, at once. Before, any buff or debuff changing
  on you during the 3 s cast made him say "you stayed Positive", then nothing when you became
  Negative. "You stayed..." now comes 1 s after the shift, when it is certain. Nothing is
  sent to the raid for it any more.
- The end of a module (kill, wipe, disable) no longer closes what another running module
  shows: proximity window, Frost Blast window, warning sign, raid icons. Each still goes
  with its own module.
- Axelus: no longer takes raid marks off the chained players at the end of the fight, nor
  during it a mark someone else put.
- Gri'lek and Mandokir: the Skull no longer blinks with "Sticky Markers" off, is sent once,
  and no longer changes the pfUI focus. Lucifron: his mark is taken off once.
- Kel'Thuzad: the combat log ranges are at their maximum during the fight only, and yours
  come back after a kill, a wipe or a logout. After his death, the view distance changes
  only if the Farclip plugin had lowered it.
- C'Thun: the map is updated 10 times a second instead of at every frame.
- Version query: no longer answers "missing module" for a raid pack loaded after the login.
- Wormhole alert: the player's name when the destination is unknown, instead of an empty or
  earlier text.
- Respawn timers: two kinds of packs killed close together both keep their messages.

## 2.0.27 (2026-12-19)

Chromaggus: while he casts a breath, a sign says whether you are sheltered from it ("SAFE")
or not ("EXPOSED"), and follows you as you move. Needs the DucielPerf DLL 1.1 or newer;
without it, with an older one or when the line of sight is unknown, nothing is shown and
nothing else changes. Information only. Option "Sheltered or exposed", on by default.
- Checked against the server's own hits in his room, on the test server: the DLL's line of
  sight gives the same answer up to 0.1 yard from the edge of a wall, as long as the client
  has him where the server has him. The two can be 0.1 to 0.35 yard apart.
- "SAFE" is therefore only said 1 yard or more inside the shelter, twice in a row (0.2
  seconds). Closer to the edge it says "EXPOSED", even if the breath would miss you.
- Seen in game alone, standing still; not yet seen in a raid, nor while running.
- Time Lapse: only the players who are sheltered see the sign, since the raid stays out.
- A hunter's "TRANQ NOW!" keeps the place of the sign while it is up.
- The shared part is Plugins/Shelter.lua, for other bosses with the same kind of cast.

## 2.0.25 (2026-12-19)

World icons: spell icons in the world, over the mob or the player a mechanic is on
(DucielPerf DLL 1.2.0 or newer). No raid lead or assist needed, and no raid mark used.
Tested in game on the test server, alone, with spawned mobs; not yet seen in a raid.
Without the DLL, with an older one or with its models module off, nothing is shown and
nothing else changes.
- New plugin "World Icons" (on/off, size, test icon) and one option per module below.
  Icons over mobs go when the effect ends, at the mob's death and at the end of the
  fight; icons of a debuff on a player go with the debuff (below). They come back when
  the mob or player returns in range.
- Majordomo: Magic Reflection and Damage Shield over each add that has it. With SuperWoW
  (or nampower) every add's own buffs are read; without it, only adds targeted by you or
  the raid can get an icon.
- Nefarian: during the Shaman class call, the icon of its kind over each Corrupted
  Totem, through walls and units, with or without the raid marks option.
- Wyrmguards and Overseers: the school each one is vulnerable to. Needs SuperWoW or
  nampower; no icon otherwise.
- Baron Geddon: Living Bomb over the player who is the bomb. Grobbulus: Mutating
  Injection over each injected player.
- Shazzrah: Deaden Magic over him; on by default for priests and shamans only.

Debuffs on players: what shows one (bar, warning sign, ground shape, world icon, and
Grobbulus's "Poison Cloud under Me!" alert) now lasts as long as the debuff, not as long
as the fight. Before, the boss's death or a wipe removed it while the debuff was still
running (Living Bomb, Mutating Injection...).
- It goes when the debuff fades, at the player's death, when the debuff's time is over
  (30 seconds after the fight at most) or at a loading screen. The boss's own bars,
  signs and scheduled alerts still end with the fight.
- All modules were checked; 64 use it, for 105 debuffs: Plague, Mortal Wound, Noxious
  Breath, Conflagration, Burning Adrenaline, Veil of Shadow, Arcane Overload, Mark of the
  Highlord, Detonate Mana, Web Wrap, Mark of Arlokk, Hex...
- Not changed, since the boss's death ends them or they are not about one player: mind
  controls, channels (Mind Flay, Drain Life, Blizzard), Threatening Gaze, class calls,
  bars without a player for a raid-wide debuff, and everything on mobs.
- Modules: new functions DebuffBar, DebuffSign and PlayerDebuff (Core.lua).
- Baron Geddon: the bomb's warning sign on you goes when the bomb is gone early.
- Azuregos: your own Chill is announced with your name; the bar was never started from
  your client.

Alerts missed with Cursive (#146). Cursive adds "(1)" to the combat lines of a first aura
application for every addon ("You are afflicted by Living Bomb (1)."), and the 144
triggers comparing the whole line never matched (Living Bomb, Deaden Magic...).
- Core: each module now gets the client's own line, whatever the client's language. Real
  stacks ("(2)" and more) are unchanged, and a trigger that reads the count still gets
  "(1)". Nothing changes without Cursive.
- Atiesh: his Unholy Aura starts the fight without Cursive too.

## 2.0.24 (2026-12-16)

AQ40 trash: the Mindslayer, Warder, Champion and Defender modules no longer switch
off at the first death when several of them are pulled (#120). Tested in game on
the test server (two and three Qiraji Mindslayers, two Anubisath Warders).
- Core: a module marked `multipleMobs` sends the death sync half a second after a
  death line only if no other mob of the same name is still alive and in combat.
  It looks at the target, mouseover, the pet's, party's and raid's targets, and
  with SuperWoW at the mobs with a nameplate and (DucielPerf) every mob within 100
  yards (`BigWigs:IsMobInCombat`). The module ends at the last death, or at the
  wipe check (reset) as before.
- Mindslayer: its own in-combat check was never called; it is replaced by the Core
  one (its check also ended the module at a Qiraji Champion's death).

## 2.0.23 (2026-12-16)

Raid marks: the modules now give the raid back the marks it wore before. Not
tested in game (checked in the test client, with a raid leader and an assistant).
- Core: the functions that remember and restore a player's mark now work for an
  assistant too, not only for the raid leader. A mark is given back only if the
  player still wears the module's mark: a mark someone put during the effect is
  kept, and a previous mark now worn by someone else is not taken back from them.
  A raid member a mark was taken from gets it back when it is free. Several
  BigWigs clients (leader and assistants) can mark at once without leaving a wrong
  mark. At the end of the fight the marks still placed are given back, then the
  raid members get the mark they wore at the pull.
- Icon() (Four Horsemen, Onyxia) gives the previous mark back instead of clearing it.
- Tower of Karazhan: the fade lines no longer keep the final period of the name,
  so the Anomalus, Chess, Echo of Medivh and Kruul marks, the Manabound Strikes
  entries and the Chess decurse bar are cleared on fade. Your own Corruption fade
  (Echo) gives your mark back, and party members' fades are seen (#13).
- Kel'Thuzad, Grobbulus: the Chains of Kel'Thuzad, Detonate Mana and Mutating
  Injection marks give the previous one back; a death no longer clears a player's
  mark (#84).
- Four Horsemen: the Void Zone Diamond is removed after 5 s and the player's mark
  given back (#89).
- Lord Kazzak, Twilight Corrupter, Doctor Weavil: a death no longer clears the
  player's mark; Mark of Kazzak, Twisted Reflection, Creature of Nightmare and
  Mental Domination marks give the previous one back, also at the end of the
  fight (#105, #106).
- AQ40: Skeram, Mindslayer and Brainwasher mind controls, the Defender Plague
  Skull (on fade or after 40 s), and the Twin Emperors' and Ouro's target marks
  give the previous mark back, also for an assistant (#131).
- C'Thun: the last phase 1 Eye Beam Skull goes back when the Eye dies (#132).

## 2.0.22 (2026-12-16)

Not tested in game (read from the code).
- Captain Kromcrush: the Retaliation, Adds and Fear options now turn their alerts
  off (#10). No Lua error on pull for a raid leader or assist without KLH Threat
  Meter (#11).
- Thaurissan: the "Floor Zone moving soon" check no longer stops for the whole
  fight when nobody targets the boss for a moment (#21).
- Axelus: the 30 s Warder bars now start when the first one ends, at 15 s, instead
  of leaving a 15 s gap (#43).
- Solnius: the "Solnius is Immune" bar (600 s) and message now appear below 59%
  health, with Transitions Alert on (#9). Never seen in game yet.

## 2.0.21 (2026-12-16)

Not tested in game. Dead code removed from boss modules; no new alert (#26, #34,
#45, #53, #54, #59, #66, #68).
- Razorgore: the "Raid Icon on Dominate Mind" option is gone, it never placed an
  icon.
- Ebonroc, Axelus, Jeklik, Venoxis, Hakkar, Rajaxx, Moam: removed warnings,
  bars, timers, a trigger and a range check that nothing used.

## 2.0.19 (2026-12-16)

Not tested in game. Syncs that carry a player name (or another argument) are no
longer lost when two of them come within the throttle window (#16, #41).
- The sync throttle (Plugins/Comm.lua) is now per sync name and argument: two
  players afflicted, chained, mind controlled or freed together each get their
  bar, mark, message or /say, in every raid (Axelus chains, Twin Golems Slam,
  Fankriss Wound, Skeram MC, Black Morass and Karazhan debuffs...). On Twilight
  Corrupter, a death no longer hides the fade of the Mind Controlled player.
  Counters (adds killed, eggs destroyed) no longer lose a kill that comes within
  0.5 s of the previous one.
- Unchanged: syncs without an argument, and the same sync with the same argument
  sent by the whole raid, still go through once per window. Kronn's health,
  Thaddius' tank threat and Perotharn's shield keep the old per-name throttle
  (their value changes all the time). Raiders on an older version still drop
  the second player, for themselves and in what they send.

## 2.0.18 (2026-12-16)

Not tested in game. Fixes found by reading the code of the AQ40, Naxxramas and
world boss modules (options without effect, state never reset, timers not
cancelled, Lua errors). Raid mark restoring is not changed here.
- Kel'Thuzad: one Mind Control bar/mark slot per player (duplicate syncs no
  longer fill the four slots), a fade frees its own slot, "Raid Icon on Mind
  Control" works without "Clickable Bars", the speed-rod 160 s phase 1 is kept
  for one pull only.
- Heigan: Decrepit Fever and Mana Burn bars come back after each dance;
  eruption order restarts at every phase change.
- Grobbulus: the enrage emote is listened to (same emote as Patchwerk).
- Razuvious: no Lua error when a Mind Control taken before the pull fades.
- Thaddius: phase 2 waits for both Feugen and Stalagg; "Phase Alerts" off only
  hides phase messages (enrage and Polarity Shift bars still start); "Mana Burn
  Alerts" works.
- Sapphiron: "Deep Breath Alert" off no longer breaks the ground phase.
- Loatheb: "Your own Corrupted Mind Timer" works.
- Maexxna, Fankriss: your own Web Wrap / Entangle fade removes your bar.
- Four Horsemen: Meteor / Holy Wrath / Void Zone times also follow the syncs
  (correct bar when you retarget a horseman out of say range); "Meteor Window
  Timer" off also hides the pull Meteor bar.
- Faerlina: the enrage big icon and sound follow their own options.
- Ysondre: the Dreamers yell is matched (no pattern), Silence on other players
  is detected. Emeriss, Taerar, Ysondre: "Adds Soon" once per threshold.
- Emeriss: the dead "Spore Cloud Alert" option is hidden.
- Atiesh: your own Breath of Sargeras fade removes your bar.
- Lord Kazzak: "Raid Icon on Mark target" works; no low mana spam in bear or
  cat form; "Healed Lord Kazzak by dying!" only during the fight.
- Nerubian Overseer: "Poison Cloud Alert" works.
- Concavius: the phase 2 switch no longer depends on "Shadow Shock Alert".
- Ostarius: phase tracking and the portal loop no longer depend on "Phase
  Alert" / "Activation"; no portals after the Rain of Fire phase; Earthquake
  warnings come back on every pull.
- Dark Reaver, Doctor Weavil: debug "test" engage removed; Dark Reaver's spirit
  delay is reset at each pull.
- Sartura: the Enrage warning shows. Twin Emperors: the Exploding Bug alert
  fires. Mindslayer, Brainwasher: your own Mind Control is detected.
- Anubisath Sentinel: reflect bars from your own spells (they named the
  Defender) and the reflect guards (parentheses).
- C'Thun: "Dark Glare ends in 5 sec" shows on screen; Eye Beam options also
  gate the sign and /say on yourself; no stale Eye Beam target; "Second
  Tentacle at 20%" once.
- Viscidus: the Toxin, frost counter and glob options are respected.
- Anubisath Defender: the Plague icon option says it needs Plague Alert.
- Fankriss: no Lua error on names with spaces, one Wound bar per player at any
  stack count, option renamed "Mortal Wound stack bars".
- Ouro: submerging cancels the pending submerge sign/sound and cooldown bars;
  an early emerge cancels the collapse message and sign; submerge detection
  keeps looking until Ouro is targeted.
- Huhuran: no Frenzy CD bar after Berserk. Bug Family: enrage countdown
  messages cancelled at the enrage. Skeram: unused Split strings removed.

## 2.0.17 (2026-12-16)

Not tested in game. Fixes found while writing the wiki (MC, BWL, Onyxia, ZG, AQ20),
limited to the ones that need no check in game; each was run on the mock client.
- Options that did nothing now work: Golemagg "Magma Splash Alert", Vaelastrasz
  "Flame Breath DoT Alert" (the DoT bars followed "Flame Breath"), Nefarian
  "Landing Party Alert", Thekal "HP Bars in Phase 1", Gurubashi Bat Rider
  "Toggle bars".
- Alerts now follow their own option: Mar'li spider count (Spider Adds),
  Jin'do "decursed" (Curse), Gahz'ranka "Mana Burned" (Frost Breath).
- Turning a phase or wave option off no longer breaks the other alerts:
  Onyxia still records phase 3 and starts the first Fear bar (Fear option);
  Venoxis still shows the Parasitic Serpent bar; Mar'li still clears the troll
  phase bars at the spider phase and the spider bars at the troll phase;
  Rajaxx's waves still start the Fear, Shockwave, Slam and Thundercrash bars;
  Ossirian's Supreme bar and the "Supreme timer unknown" fallback follow
  "Supreme Alert" only, and the state they use is kept whatever the options.
- Shazzrah: the Blink check stored your own target's target instead of the raid
  member's, which could give false Blink alerts; the Deaden Magic cooldown bar
  no longer gets negative times when the buff lasted more than 7 s.
- Core Hound: "Corehounds despawned" is shown when the 11 s bar ends, not when it
  starts.
- Lava Surger: a Surge that crits is announced too.
- Razorgore: your own Dominate Mind is seen by your client (the line was compared
  without its final period).
- Rajaxx: leaving the Lightning Cloud removes its warning sign (same cause).
- Jeklik: the end of Mind Flay removes the Mind Flay sign (it removed the Great
  Heal one).
- Arlokk: the "Re-Appear Soon..." bar no longer shows after she came back early.
- Moam: the countdown messages of the previous phase are cancelled when the phase
  ends early.
- Gahz'ranka: a debug handler left on (/say lines were read as combat log) is off.

## 2.0.16 (2026-12-16)

Not tested in game: fixes found by reading the code while writing the wiki, none
of them depends on combat log text or changes what other raiders see.
- Tower of Karazhan: Anomalus no longer removes your "Manabound stacks expire"
  bar when any other aura fades from you. Keeper Gnarlmoon's Blue Moon sign
  shows its "BLUE" text, like the Red Moon one. The Chess option "Mark Mind
  Controlled Target" now says it marks Charming Presence (what it does). Trash:
  without SuperWoW, the Manascale Drake pull is detected when either drake
  option is on, so "Manascale Threat Drop" works on its own.
- Lower Karazhan Halls: Grizikil no longer reads /say (a debug leftover that let
  any player trigger alerts), and the "Get out of Rain of Fire!" alert follows
  the "Rain of Fire" option. Lord Blackwald II's first "Summons add" bar follows
  the "Summon" option.
- Timbermaw Hold: Ursol's bars keep their white, green and orange colours.
- Upper Blackrock Spire: Solakar's wave messages and bars follow the "Waves"
  option. Drakkisath's Flamestrike aura alert and "Conflagration hits you" alert
  follow their options (and the option name says "Conflagration").
- Black Morass: Antnormi's first "Fear CD" bar follows the "Fear" option.
  Time-Lord Epochronos's Death & Decay damage warning follows "Death & Decay".
- Arathi Basin: an assault by a player outside your raid shows the enemy banner
  (it was always Alliance for Alliance players).
- Alterac Valley: graveyard, tower and mine bars follow their options; the
  "Resurrection Timer" and "Lords" options, which did nothing, are gone; the
  health message says "Vanndar".

## 2.0.15 (2026-12-15)

The thanks to lebron at the top now covers the whole port, 2.0.8 to 2.0.14.

## 2.0.14 (2026-12-15)

Not tested in game. These BWL additions are ported from lebron's fork
(https://gitea.com/lebron/BigWigs), many thanks to lebron for them. Each timer
was checked against our BWL Chronicle logs before being kept.
- Nefarian, class call: the called class gets its own instruction (message,
  "YOU: ..." bar for the call's 30 s, warning sign; longer sign and alarm for
  priests, shamans, mages, warriors and druids). A "Next Class Call" bar
  (24-35 s, logs: 25.2-35.0 s between calls) starts with each call, and the
  "possible in 3 seconds" warning follows it. New "STOP DPS" option: a warning
  when your own damage hits a mind-controlled raid member.
- Nefarian, landing: with nampower his phase 2 timers start from his landing
  cast (22985) instead of the yell: Veil of Shadow 18.5 s, Shadow Flame
  22.5-28.3 s, Bellowing Roar 30.5-33.2 s, first class call 28.5-37 s (7
  landings in the logs; the fork had 28.5 s for the roar, the logs say 30.5).
  The yell stays the fallback.
- Wyrmguards / Overseers: the elemental vulnerability is read from the mob's
  Elemental Shield aura (22277-22281) as soon as it is seen as target, mouseover,
  a raid member's target or a nameplate (SuperWoW and nampower: a Wyrmguard's
  nameplate now enables the mod, no need to target one), instead of waiting for
  damage, which stays the fallback without them; one bar per mob, with its raid mark. Bronze and Brood Power (Blue,
  Red...) are shown on the bar. Clicking a vulnerability bar now announces it in
  raid chat ("Skull: Nature vulnerability"): a plain click only targeted the mob
  (Alt-click still does). War Stomp has a bar per mob (8-13.5 s, logs), the first
  7.9 s after the pull. Killing them no longer ends the encounter (no victory,
  no boss-death check).
- Chromaggus: the vulnerability comes from his shield aura with nampower; frenzy
  and breath bars are anchored on his aggro (first frenzy 14.85 s, first breath
  29.85 s, logs); tranquilizing shot rotation announced ("Tranq: Name"). The
  fork's change reserving Tranq to hunters in the Tranq plugin was not taken.
- Vaelastrasz: Blaze of Glory (52755) bar every 15 s (logs: 15.0-15.1) and its
  stacks; Burning Adrenaline on you keeps a warning sign up for its whole duration.
- Broodlord: Serrated Wound CD bar (20-25 s, logs 20.3-24.8 s); the skull is set
  only when he does not already have it (no more marking loop).
- Razorgore, phase 3: Fireball Volley CD 12.5-17.5 s and Conflagration CD 6-14 s
  (logs: 16.7-19.6 s and 16.8-22.3 s cast to cast). His first War Stomp stays
  anchored on his first Conflagration (10.0 s after it in the logs).
- Ebonroc: Shadow of Ebonroc on a pet (Felguard, hunter pet) is now reported.
- Flamegor: first Shadow Flame bar 13-16 s (logs: 15.8-15.9 s after the pull).
- Bars: a module can take plain left clicks on its bars (used by Wyrmguards).

## 2.0.13 (2026-12-15)

Molten Core additions ported from lebron's fork (https://gitea.com/lebron/BigWigs),
which times OctoWoW's fights from Chronicle logs too. Many thanks to lebron for this
work. Not tested in game.
- Ragnaros:
  - He submerges at 50% health: "near 50%, get ready to STACK UP" warning from 56%
    (shared with the raid), and at the submerge a STACK UP sign and sound. Crossing
    50% stands in for the submerge yell.
  - Emerge from the 10th Son of Flame's death (his 2.9 s emerge cast starts), confirmed
    by the end of that cast with nampower (SPELL_GO 20568); the target check stays the
    backup.
  - The knockback (Wrath of Ragnaros) cooldown stands still while he is submerged and
    resumes with the time it had left when his emerge cast ends (3 kills: 26.9, 27.8,
    28.5 s run in total).
  - Exact knockback from its cast with nampower (SPELL_GO 20566), with the knockback's
    own combat-log line and the yell as backups.
  - Majordomo's intro bars now run to the moment Ragnaros can be attacked, with a
    "Ragnaros attackable" bar (10.2 s) from the engage yell or Majordomo's death.
  - The first knockback timers start at his pull (24 s + 6 s, warning and range at 21 s),
    no longer at the engage yell, which can come long before the pull.
  - Fix: an Elemental Fire fade sync restarted the player's bar instead of removing it.
- Twin Golems: "WRONG TARGET" alert while you hit the golem that has Molten Bulwark
  (its tank is left alone), with the list of raid members still on it. Crushing Slam
  bars (first 14-18 s, then 16-19 s) and Gout of Flame bars (first 10-14 s, then
  11.5-15.5 s, 8 s channel).
- Lucifron: "STOP DPS" message, sign and sound when your own hits or DoTs land on a
  mind-controlled raid member. Warning before the Flamewaker Protectors enrage (Lucifron
  at 20%, +25% damage, -40% damage taken), dead Protectors counted out of 4, first
  Dominate Mind bar 10.5-13 s, Shadow Shock every 6 s (first 4.9-6 s).
- Shazzrah: "STOP CASTING" 3 s before Counterspell, with a 3-2-1 voice countdown; the
  sign stays up until the Counterspell lands.
- Incindis: Incendic Eggs warning at 56% and a 10 s hatch bar when they come at 50%.
- Thaurissan: Mirror Image warning at 56% and alert at 50%.
- Garr: each Firesworn death says what Garr has left (-5% damage taken per Firesworn
  alive, +9% attack speed per dead one).
- Golemagg: first Earthquake bar 7-11.5 s after his Enrage.
- Magmadar: first Frenzy bar 14-15.5 s.
- Sulfuron: Inspire bars (first at 12 s, then 10.5-15 s after it ends), Inspire text
  gives its -30% damage taken, and "Flamewaker Priests" in the add counter.

## 2.0.11 (2026-12-15)

Not tested in game. Everything below except the fixes we made while porting comes
from lebron's OctoWoW fork, https://gitea.com/lebron/BigWigs: thank you, lebron!
We ported it by hand; his timers are checked against Chronicle kills.
- Karazhan, Clawlord Howlfang: tank swap call ("Name has 13 stacks (armor -65%) -
  TAUNT SWAP!") at 13 Terrifying Presence stacks on the tank he is hitting, then
  every 3 (16, 19...). The tank's stacks are read from the combat log of any raid
  member, so it works when the tank has no BigWigs. A damage dealer attacking him
  gets a "step out" sign at 20 own stacks (repeated every 5 s; the debuff drops
  10 s after the last stack). "Bloodfrenzy soon" warning at 36%, Bloodfrenzy
  itself read from the buff line (30%). Shadowbane Curse bar (first 49 s, then
  48 s). New options Tank Swap Alert and DPS Stack Reset Alert. The swap call
  no longer needs the Terrifying Presence bar option: they are independent (in
  the fork the call was lost when that option was off).
- Karazhan timers: Araxxna (Volley 9-12 s, eggs 28.5 s then 28-36 s), Grizikil
  (Flamewave 30-32.5 s then 27-30.5 s, Rain of Fire 14.3 s then 11-15.5 s, with
  its cast bar), Lord Blackwald II (Blackwald's Blessing and Boon bars, Empowered
  Soul bar, Reaver Storm 5.5 -> 4.5 s), Moroes (Dust 20-26 s, Smoke Bomb 15-18 s).
- UBRS, Rend: the waves are counted as logged on OctoWoW (whelps/dragonspawn/
  handlers 5/1/0, 5/1/0, 4/1/1, 4/1/1, 5/1/1, 4/2/1, 4/2/1; it was 3,3,2,2,3,2,0),
  and a wave counts as cleared with `>=` its adds dead, so an extra kill no
  longer stalls the chain. The Gyth bar after the waves used a colour key that
  returned nil (`flamebreathCd`). Flame Breath 12 s, first Whirlwind ~24 s after
  the dismount, Freeze also read from the damage line (no aura on OctoWoW).
- UBRS: Beast (first Terrifying Roar 9.5 s, then 16-18 s), Emberseer (first Fire
  Nova 6 s after he is freed), Drakkisath (Flamestrike also read from the damage
  line; two players hit by Conflagration together are no longer merged into one
  alert).
- Black Morass: Antnormi Fear 20 -> 12.5 s; Epochronos starts the Sand Breath bar
  when his own Banish ends, not when a short player Banish does.
- New plugin Gear Check (Plugins/GearCheck.lua): before the pull, a red bar
  "No Ony Cloak: A, B, C +N" while a tank (on Nefarian also a rogue) in your
  group does not wear the Onyxia Scale Cloak (Firemaw, Ebonroc, Flamegor,
  Nefarian). Item ids checked on OctoWoW: 15138 and its 1015909 and 1026871
  copies; the fork's 13472, 118064 and 131994 are left out. `/bwtank <name>`
  (or `target`, `clear`, nothing to list) edits the tank list; the raid leader
  and assists share their marks with everyone running the plugin (addon channel
  `BWGCTank`, kept 6 h). It also reads Cursive's and GudaPlates' tank lists when
  those addons are loaded (hooked as soon as they load, not only at startup).

## 2.0.8 (2026-12-15)

Not tested in game. Bug fixes carried over from the lebron/BigWigs fork; each
was a real bug here too.
- Kromcrush: `SendSay` does not exist, so "Retaliation hurt" raised a Lua error;
  it now uses `Say`.
- Ayamiss: the Larva bar never showed (`timer.larva` was nil), and `p2` was
  declared inside OnEngage so the phase flag leaked as a global.
- Black Morass: Mossheart's Moss Covered Hands lasts 18 s, not 180 s; Epidamu
  warned every class except Paladins about Drain Mana (`~=` for `==`).
- General Rajaxx and Solnius: their own HOSTILE_DEATH handler skipped the boss
  death check, so the kill was never detected. Both now call it.
- Living Monstrosity: the Lightning Totem death is read through OnEnemyDeath,
  because Core re-registers the death event after OnEnable.
- Chess fight (Karazhan): the bishop debuff scan was started in OnEnable but
  cancelled by OnDisengage, so it never ran again after the first pull; it now
  starts in OnEngage. The chat wrapper is restored on disable even if
  "throttle bow" was switched off meanwhile.
- Nil keys: Concavius (option keys `voidbolt` and `piercingshadow` were looked up
  in camelCase, the Void Bolt icon key), Ysondre (Lightning Wave bar colour),
  Twins (`targeticon` option) and Mar'li (first webs bar colour) all passed nil.
- Accidental globals made local: Ayamiss, C'Thun (`cthunmap`), Loatheb
  (`buffName`), Maexxna (`cocoonedPlayer`), Solnius (`isImmune`), Arlokk
  (`vanished`), Mar'li (`watchForSpawn`).
- Bars: `BigWigs_StartBar` dropped colour 7 when registering the bar, shifting
  colours 8 to 10; CandyBar wrote colour 7's green into `gtable[3][2]`.
- SpellRequests: `CastSpellOnPlayer` cast the spell twice with SuperWoW.
- Core: `CancelAuraId` without SuperWoW printed its warning and went on to call
  a nil `GetPlayerBuffID`; it now returns false.
- RaidWarn: the self-sent whisper filter now applies to
  `CHAT_MSG_WHISPER_INFORM` only; before, an identical line was hidden in every
  chat channel.
- AceEvent: `UnregisterAllEvents` indexed with an undefined `event` ("table
  index is nil"); `UnregisterAllBucketEvents` compared `v == self` instead of
  `v[self]`, so buckets outlived their addon.
- Deformat: a pattern without any format code crashed (nil curry called); it is
  now cached as "no match".
- RosterLib: the unit iterator leaked the globals `prefix`, `limit`, `unitIndex`
  and `petIndex`.

## 2026-12-11

Not tested in game.
- Range checks use the UnitXP_SP3 mod when it is loaded: the exact distance in
  yards instead of the client's CheckInteractDistance brackets (9.9, 11.11 and
  28 yd), which stay the fallback without it. One helper in Core.lua
  (`BigWigs:CheckInteractDistance`, `BigWigs:IsUnitInRange`,
  `BigWigs:GetUnitDistance`), used by the Proximity frame and every boss module
  that checked a distance (C'Thun, Sapphiron, Kel'Thuzad, Horsemen, Hakkar,
  Incantagos, Kruul, Rupturan, Kronn) and the Fire Resist buff macro. With
  UnitXP_SP3 the Proximity frame shows each player's distance ("Name 7y G3"),
  and its Test option says which method is used.
- Ragnaros: new "Proximity Warning Frame (mana users)" option, the C'Thun frame
  but counting only players whose power bar is mana (no warriors, rogues, or
  druids in bear or cat form), within 10 yards of you. On by default, like C'Thun's.
- Incindis: the Fire Nova circle (15 yd) now goes up with Quaking Stomp, which pulls
  everyone in, instead of when the nova's cast starts ~1 s later (0.93-1.04 s in the
  logs), and stays until the nova goes off. With SuperWoW it comes from the stomp's
  cast event, else from the stomp in the combat log (any raid member's). 15 yd
  checked against the MC logs: 25 novas, hits up to 15.8 yd, none beyond.
- Areas, Garr's Firesworn (and the Dream Fog clouds): a followed mob's circle goes
  only when that mob itself is dead, out of sight or (Firesworn) healed back over
  20%, read on its own GUID. It used to go as soon as one scan of the mobs around
  missed it, so a scan made while another Firesworn died could take every
  Eruption circle away with the dead one's.
- With ClassicAPI, the modules that look for mobs by their nameplate (Corrupted
  Totems, Lava Spawns, Onyxian Warders, Lurking Shadows, Shades of Taerar) read
  the nameplates directly instead of going through every frame of the screen
  several times a second.

## 2026-12-06

Not tested in game.
- Ragnaros: the first knockback (Wrath of Ragnaros) bar, "Melee Out" warning and
  range were started by his engage yell, 38 s before the knockback. The yell comes
  ~10 s before he can be attacked, and when the raid waits before pulling him (51 s
  and 95 s in the last two MC logs) all of it ran out long before the knockback.
  They now start when he is pulled (his first melee swing, shared with the raid, or
  his health going down) and end 30 s later: in 15 kills the first knockback came
  25.2-29.8 s after the pull.

## 2026-12-04

Not tested in game.
- Areas: the circle around a player who has a dangerous debuff went away with the
  mob that put it, while the debuff was still on them. When a module's fight ends
  (boss killed, trash mob dead, wipe, module turned off) every area it drew was
  removed, including those. Areas around a player now say which debuff they show
  (new `aura` field of the spec) and outlive the fight: they go when the debuff
  fades from that player (combat log), the player dies or goes out of sight, or
  their duration ends. Shapes on the mobs themselves (cones, novas, Tail Sweeps,
  followed mobs) still go with the fight. Done for Alchemist's Fire (BWL
  Alchemists), Living Bomb (Geddon), Conflagration (Razorgore), Burning Adrenaline
  (Vaelastrasz), Volatile Infection (Emeriss) and Mark of Kazzak. `/bwareasdebug`
  lists these areas (debuff, player, owner, time left, kept after the fight or
  not) and the last ones kept after a fight and how they went.
- Blackwing Alchemists: the first Alchemist of a pack to die ended the module
  ("Blackwing Alchemist dies." is the module's own name), which removed the fire
  circles and left the other Alchemists' fires without warnings until someone
  targeted one again. It now ends only when no living Alchemist is left around
  (DucielPerf's mob list, else the group's targets), like the other trash modules.
- Razorgore: his first Conflagration of phase 3 had no cone. The Areas plugin draws
  a recurring spell (`every`) only as a prediction made from the cast before it, so
  the first cast of each mob was never drawn unless a "first cast after the pull"
  window was given, and Razorgore's pull is minutes before he is free. The module
  now asks the Areas plugin (new `ExpectCast`) to draw the cone on him from phase 3
  until it comes, for up to 13 s (2.1-6.1 s after the 20th egg in the Chronicle
  logs, but 8.1 and 11.9 s in the two replay recordings: the first version drew it
  for 6.5 s only, gone before the cast in the replay). If Razorgore still shows
  friendly or can't be found when phase 3 starts, it is tried again every 0.25 s.
  `/bwareasdebug` tells whether it was drawn, and `/bwrazordebug` (new) when phase
  3 and his first Conflagration came.
- Razorgore: phase 3 also starts from the 20th Destroy Egg cast (SuperWoW), not only
  from the emote (0.2 s later in the recordings). Its "Conflagration
  CD" bar at phase 3 was a 5 s bar with a broken icon (a `Bar` given both ends of an
  interval): now a 2-12 s interval bar, skipped if the Conflagration already came. The
  first War Stomp bar of phase 3 is set 10 s after his first Conflagration (every
  kill in the logs).
- Areas, first casts after a pull, measured on the Chronicle logs: Death Talon
  Wyrmguard War Stomp (7.8-8.0 s, 94 pulls), Cone of Fire of Ancient Core Hounds
  (4-7 s) and Flameguards (11-14.3 s), Majordomo's Blast Wave (9.9-10.0 s). Their
  first one was never drawn before. New `firsts` field for spells cast by several mobs.
- Areas, first casts after a pull: Smoldaris' first Gout of Flame window ran to
  14 s, the logs have it up to 14.1 s: now 14.5. Lava Elementals' first Pyroclast
  Barrage is drawn from 4.5 s instead of 6 (most come 4.7-9.7 s after the pull).
- Areas, Emerald Dragons' Dream Fog clouds (and Garr's Firesworn): a mob followed by
  name (TrackMobAreas) kept no shape once its first one was lost. The mob was marked
  as drawn as soon as the draw was asked for, so a shape the DLL refused, a draw that
  waited for its unit longer than 30 s, or a shape dropped while the cloud was out of
  sight for a moment was never drawn again: the clouds, which wander off and come
  back, ended up with none. Every scan now draws again the shape of a followed mob
  that has none.
- Areas: Dream Fog clouds are summoned creatures (GUID 0xF140...) for which UnitExists
  is false, so their circle waited for a unit that "did not exist" until the draw ran
  out. Followed mobs (TrackMobAreas) are now attached by the GUID the DLL's creature
  scan gives, without that check (seen with /bwareasdebug on Emeriss, 2 clouds found,
  both "exists false").
- Areas: `/bwareasdebug` lists what the mob tracking sees around you (creature names the
  DLL gives, followed mobs, whether each has its shape), to find out why a cloud
  gets none.

- Onyxia, Deep Breath prediction: the faint band was missing when she hovers at
  the far-south spot. Its position was guessed (10 yd off the real one, past the
  5 yd match range); now taken from the Nov-Dec logs. Not tested in game.

- Venoxis: the Venom Spit alert for druids, paladins and shamans had no text; it
  now says "Venom Spit on Name - Dispel!".

## 2026-11-27

- Areas: cleave range circles are off by default (too much clutter). Turn them
  back on with "Draw cleave range" in the Areas plugin. A profile that already
  saved this option keeps its setting.

## 2026-11-26

Not tested in game.
- Shorter freezes on boss pulls: timers that come due together and ground areas
  are spread over several frames (8 ms each at most). The mobs around are listed
  once for all the areas, with DucielPerf 0.9.64 or newer in a single call.

## 2026-11-25

Not tested in game.
- Garr: Eruption's range (15 yd) is drawn under each Firesworn once it is at 20%
  health or less, until it dies and explodes. The logs show Eruption only on death
  (80 casts in 10 MC logs, 90% of the hits within 14.7 yd). New option "Draw
  Eruption" in the Garr module.
- Areas: mobs followed by name (TrackMobAreas) can be limited to the ones under a
  health %, checked every scan (0.25 s) instead of every second.

## 2026-11-24

After the 24 Nov ZG. Not tested in game.
- Areas: nothing is drawn for a mob on our side, i.e. enslaved by a warlock or
  mind-controlled (ZG's Mad Servant imps and their Flamestrike, cast or left on the
  ground). Checked when it casts, before each predicted cast and at its pull; what
  was drawn on it goes when it turns friendly. Areas cast by players (the tank's
  Brood Power: Bronze spin) and by hostile mobs nobody can target are unchanged.
- ZG: Razzashi Adder's Venom Spit cone removed.
- Mandokir: the next Whirlwind is a window, 18.4-22.6 s after the last one (10 in
  the ZG logs, median 21), instead of a fixed 20. Its range (8 yd; hits seen up to
  7.3) is now drawn by BigWigs: from 3 s before the first is due, then from 1 s
  before each next window, and while he winds it up, until the hit 2.1 s later.
  The circle seen in the 24 Nov ZG, late and lingering, was patch-O's spell decal,
  not BigWigs. Option "Draw Whirlwind".

- Dark Reaver of Karazhan: the raid leader marks each Lurking Shadow as it appears
  (Skull, Cross, Square... skipping marks on players and living shadows) and
  announces it in raid warning with its mark and class, e.g. "{skull} SHAMAN
  Lurking Shadow!". Options "Mark the Lurking Shadows" and "Announce the Lurking
  Shadows". The shadow is found among nearby mobs (DucielPerf), raid targets and
  nameplates; with several new ones, the one next to the player named in the
  emote. Not found within 6 s: announced without a mark. Needs SuperWoW to mark.
  Not tested in game (no log of this fight).

From the MC, Onyxia and BWL accuracy check against the November Chronicle logs.
Not tested in game.
- Onyxia: the phase 3 fear bar is a window, 15.5-31 s after the cast (fears came
  17-29 s apart; the bar said 16.5). New Flame Breath bar: 10-19 s after the pull,
  then 9-18 s after each breath; dropped while she flies.
- Vaelastrasz: Flame Breath comes 3.8-8 s after the cast (bar was 5-10, so it
  opened after the earliest breaths). Over half his breath casts fail: the logs
  count from cast starts.
- Onyxia, Deep Breath band: 36 yd either side (was 40); 18 yd behind where she
  starts (hits seen up to 15.5) and 30 past the far end. The band now knows which
  end she starts from.
- Baron Geddon: Living Bomb bar, 15.5-19.5 s after the pull, then 11.9-14.8 s.
- Incindis: Quaking Stomp + Fire Nova bar, 24-30 s after the pull, then 25-29.5 s
  (only 4 repeats seen).
- New danger areas: Molten Giant's Smash (10 yd) and Molten Destroyer's Massive
  Tremor (13 yd), from their first cast after the pull and then before each next
  one; Flamewaker Healer's Shadow Shock (20 yd), Flamewaker Elite / Majordomo
  Blast Wave (10 yd), Cone of Fire (20 yd, 120°) and Death Talon Wyrmkin's Blast
  Wave (10 yd) before each next one; Sulfuron's Flame Spear (10 yd on its target,
  from the cast until it lands); Intense Cold (8 yd) kept on each Blackwing
  Alchemist while it pulses; Cindarion's Flame Breath (45 yd cone) during the cast,
  width not measurable from the logs.

- Timers corrected from the MC and BWL Chronicle logs (1-23 Nov, 10 pulls each):
  Lucifron's Shadow Shock comes every 6 s (bar was 10-20 s); Broodlord's first
  Mortal Strike at 25 s (bar was 30, so it ended 5 s after the hit); Sulfuron's
  first Hand of Ragnaros at 6 s (bar and area were 2 s early). Not tested in game.
- Tools: chronicle_areas.py `timings` lists each spell a boss casts with its first
  cast after the pull and its recast; debuffs (fears) count as hits, and spells
  asked for with --spell are measured whoever casts them (Living Bomb).
- Onyxia, Deep Breath: the band has diagonal warning stripes (3 yd every 10 yd)
  to stand out on the lair's floor; the faint prediction has them too, with a
  dashed edge. Needs DucielPerf 0.9.63; older DLLs draw the plain band as before.
  Not tested in game.
- Tools: `tools/chronicle_areas.py` measures mob abilities from Chronicle logs
  (D:\OctoWoW\CustomData): hit distances from the caster and its target, angles
  off its facing, cast and recast times, players hit per cast. `compare` checks
  the cast areas Areas.lua draws against them, `missing` lists multi-player hits
  BigWigs doesn't mention. Positions at each hit are interpolated (logged once a
  second); no verdict under 30 samples. `tools/spell_table.ps1` writes
  `tools/spell_table.tsv` (spell names and client radii, from Spell.dbc) for it.
  First findings, not acted on: Onyxia's Fireball splash reaches 15-20 yd for a
  quarter of its hits (drawn 8); Intense Cold, Brood Power: Black, Blast Wave
  and Nefarius' Shadow Bolt Volley are not drawn in BWL.

## 2026-11-23

After the 22 Nov raids. Not tested in game.
- Onyxia, Deep Breath: the band is twice as wide (40 yd either side of the line;
  the logs show hits up to 35 yd from it, and players were hit outside the old
  20 yd band). It turns bright at her "takes in a deep breath" emote, when the
  cast starts, instead of when the fire comes ~5 s later. Once the breath comes,
  its band stays where it went until the fire on the ground is gone, instead of
  moving to her next spot after 4 s.
- Magmadar: Lava Bomb fire drawn on the ground, 5 yd where the bombed player (or
  totem) stood, for 15 s (the logs show burns caught up to ~15 s after a bomb).
- Ragnaros: the Wrath of Ragnaros knockback range is laid over the ground at his
  spot instead of a flat circle on him.
- Emerald Dragons (Emeriss, Lethon, Taerar, Ysondre): Noxious Breath, a faint
  45 yd 120° cone kept in front of the dragon (it is instant, every 9-11 s), and
  a 3 yd circle following each Dream Fog cloud (its sleep range). Spell data
  only, no log of these fights yet.
- Taerar: at each split the three Shades of Taerar get raid marks (Skull, Cross,
  Square), set by the raid leader or an assist. Option "Mark the Shades".
- Onyxia: the module failed to load since Tail Sweep was added (AceLocale error
  "drawareas_desc is likely misspelled for locale enUS"): its first locale, zhCN,
  lacked the new option's text, and AceLocale checks every locale against the
  first one. With the module half loaded, "Onyxia engaged" still showed but
  nothing of the fight ran: no Tail Sweep, no Deep Breath warning or bright band,
  no phases. The zhCN locale has those keys now.
- Onyxia: Tail Sweep, Flame Breath and Wing Buffet are laid over the ground under
  her instead of lying flat at her feet, where the lair's uneven floor hid most of
  them. A ground shape can't turn, so it is laid again when she has moved 2 yd or
  turned 8° (at most every 0.3 s, checked 4 times a second). Any area can ask
  for this with `ground = true` in its spec. Flat as before without the DLL's ground
  shapes. Fireball circles on players stay flat. Not tested in game.
- Areas (branch areas/ground-everywhere, being checked for frame cost over several
  raids): every area on a player or a mob is laid over the ground and refitted
  by the DLL as the unit moves (DP_AttachGroundShape, after 1 yd or 8°, every
  100 ms at most), not only Onyxia's cones. New option "Lay unit areas on the
  ground" (on) to go back to flat shapes; a spec can stay flat with
  `ground = false`. Without DP_AttachGroundShape, flat as before (the Lua re-lay
  stays for areas that set `ground = true` themselves).
- Areas, `ground = true` shapes (Onyxia's cones): with DucielPerf's new
  DP_AttachGroundShape the DLL keeps the shape on the unit and fits it to the
  ground again itself (after 1 yd or 8°, every 100 ms at most, from cached rays),
  so it follows her smoothly instead of catching up every 0.3-0.5 s. Older DLLs
  keep the re-lay from Lua. Not tested in game.
- Onyxia, Deep Breath: the band (and its prediction) goes 30 yd past both ends of
  the fire line, so ~130 yd long instead of ~75: in game the breath went much
  further than the band showed. Length not measured yet; 30 is a first guess.
- Areas: a shape drawn on a player or a mob (or laid on the ground under one,
  such as Ragnaros' knockback range or a Flamestrike/Bat Rider circle while it is
  cast) is removed as soon as that unit dies or despawns, within a quarter of a
  second, instead of staying up until its timer or the end of the fight. Nothing
  is drawn on a unit that is already dead. A hunter's Feign Death does not count
  as a death. Kept areas (Tail Sweep cones) come back if the unit is seen alive again.
- Cleave range: a circle (8 yd, 10 for Razorgore, Flamewaker Elites, Onyxia and
  Onyxian Flamespawn) around the current target of every mob that cleaves in MC,
  BWL and Onyxia's Lair, moved when the target changes. A cleave hits its target
  and the units nearest to it, not a cone in front of the mob (server source);
  sizes from where the cleaves hit in the logs. Option "Draw cleave range" in the
  Areas plugin. Needs DucielPerf 0.9.28+.
- Axelus: each Onyxian Warder that spawns gets a raid mark (Square, Moon,
  Triangle, Diamond, Circle, Star), set by the raid leader or an assist. Never
  Skull or Cross (the Searing Chains marks) and never a mark already on a player,
  another Warder or due back to a chained player. Option "Mark Onyxian Warders".

### Molten Core (from the 10 MC logs, Nov 1-22)
- Firelord: the Lava Spawns get raid marks as they appear (Skull first, then
  Cross, Square...): never a mark on a player or another Lava Spawn; a mark on
  another mob is taken, they are the kill priority. New Firelord module, option
  "Mark Lava Spawns". Raid leader or assist.
- Ancient Core Hound: each hound casts its random ability 12-15 s after it enters
  combat (logs: 38 of 54). With DucielPerf, each hound now gets its own 12 s bar
  from its own pull, named after its raid mark, instead of one bar for the pull.
- Lava Elemental, Pyroclast Barrage: every 12-15 s, a 20 yd 120° cone (hits
  within 60° of its facing). Drawn 11-15 s after each one, and the first one from
  6 s after that elemental's pull until it comes (at most 15 s).
- Baron Geddon: a faded Inferno range (20 yd) during "Inferno Soon", before the
  bright one when it starts.
- Sulfuron Harbinger: Hand of Ragnaros comes 2-6 s after the pull, then every
  12.3-15 s (mostly ~14), not 12: timer fixed. Its range (10 yd, hits stop at
  ~10) is drawn on him from 3 s before it is due until it lands.
- Golemagg: once the Core Ragers are unchained, each dog's mark (Square, Moon,
  Triangle or Diamond, whichever is free) follows the player it targets.
  Option "Mark the Core Ragers' targets". Raid leader or assist.
- Smoldaris: Gout of Flame, an 8 s channel of a 120° cone in front of him (hits
  within 60° of his facing, up to 36 yd; Spell.dbc 50 yd), first 11-13 s after
  the pull then every 11-15 s. Drawn while it lasts, 10-15 s after each, and the
  first one 9-14 s after his pull.
  Cover Fire hits the whole room (100 yd), so it is not drawn.
- Basalthar: Wide Backhand hits his target and the players behind him (within
  45° of straight behind, up to ~10 yd): a 90° cone behind him, kept for the whole
  fight (no one should stand there). Twin Golems option "Draw Danger Areas".
- Sorcerer-Thane Thaurissan: his Rune of Power is laid on the ground (8 yd).
- Magmadar: his fear (Panic) range, 45 yd (feared players up to 44-45 yd in the
  logs), kept on him for the fight, for ranged and healers only.
- Ragnaros: the knockback range is now drawn for melee and tanks only.
- Areas: big ranges can be limited to some roles. New setting "Your role" in the
  Areas plugin: auto (from your class and the talent tree with the most points; a
  Feral druid is a tank in Bear Form, else melee) or tank, melee, ranged, healer.

### Blackwing Lair (from the 10 BWL logs, Nov 1-22)
- Razorgore: Fireball Volley's range (45 yd) during its 2 s cast; Conflagration,
  a 30 yd 120° cone in front (hits within 60° of his facing), drawn 15-20 s after
  each (every 16-25 s); War Stomp (15 yd), which comes exactly 10 s after a
  Conflagration, drawn 7.5-10.5 s after each; and a 5 yd circle on every player
  hit by Conflagration (they burn those near them) while it lasts.
- Wyrmguards: the spinning tank's circle (Brood Power: Bronze) is now cyan, so it
  is not confused with the orange War Stomp range.
- Ebonroc: each Shadowflame Spark's mark (Square, Moon, Triangle, Diamond, Circle
  or Star) follows the player it targets. Option "Mark the Sparks' targets".
  Raid leader or assist.
- Firemaw: a World Marker on each Shadowflame Jet (floor zone) while it is up.
  Option "World markers on floor zones". Raid leader or assist. With DucielPerf
  0.9.59+ everyone sees the world markers through walls and the boss during the
  fight.
- Nefarian: his Bellowing Roar (fear) range, 35 yd (feared up to ~35 yd in the
  logs), kept on him from the landing, for ranged and healers only.
- Suppression Room: a light 15 yd circle on the ground under each armed
  Suppression Device (DucielPerf 0.9.59+ lists them). From the server script: an
  armed device slows everyone within 15 yd every 6 s; a disarmed one re-arms by
  chance (1 in 5 every 6 s); all are off once Broodlord is dead.

## 2026-11-22

### Danger areas for world bosses
From the client's spell data only (no combat log of these fights yet), so
sizes may need adjusting after a first kill. Not tested in game.

| Boss | Mechanic | Drawn |
|---|---|---|
| Emeriss, Lethon, Taerar, Ysondre | Tail Sweep | 30 yd 90° cone behind the dragon for the whole fight (same spell as Onyxia's) |
| Emeriss | Volatile Infection | 10 yd around each infected player while it lasts |
| Taerar | Poison Cloud | ground area (10 yd) |
| Azuregos | Frost Breath | 30 yd 120° cone during the cast |
| Azuregos | Manastorm | ground area (8 yd) |
| Lord Kazzak | Mark of Kazzak | 15 yd explosion range around the marked player while marked |
| Ostarius | Blizzard | ground area (10 yd) |

### Less garbage (shorter garbage-collection freezes)
A PerfLog trace of a 59-minute BWL raid showed BigWigs making 63 MB of garbage
(up to 65 KB/s on Ezzel Darkbrewer), which the game collects in 100-270 ms
freezes. Not tested in game yet.
- Threat plugin: TWThreat packets (several a second in a raid) are no longer
  split into tables and strings, and no debug text is built with debug off. The
  last packet is read in place, only for what a module asks for.
- Timer bars: the time text is only rebuilt when it changes (at most 10 times a
  second, instead of every frame for every bar).
- Danger areas: the 4-a-second scan reuses its tables; unit names are no
  longer rebuilt on every lookup; a boss nobody targets is searched for among
  nearby mobs once a second instead of 4 times. With DucielPerf 0.9.39 or newer
  (`DP_ScanAreaEffects`), the spell-area list is filled in place too, with only
  the spells BigWigs watches.
- Boss syncs: the text of a sync dropped by the throttle is no longer copied.

## 2026-11-21

### Danger areas (new, needs the DucielPerf DLL 0.9.27+)
A new **Areas** plugin draws danger zones in the world through the
[DucielPerf](https://git.duciel.dev/duciel/DucielPerf) DLL, replacing the
danger-zone decals of patch-O.mpq. Without the DLL nothing is drawn and nothing
errors. DucielPerf 0.9.31 or newer is recommended: cones turn with the boss
(0.9.29), areas sit exactly on the spell (0.9.30) and ground shapes are freed after use (0.9.31). Sizes come from the client's spell data, checked against player
positions in Chronicle combat logs.

Options: Areas plugin (draw areas, ground areas, cast areas, test) and a
"Draw Danger Areas" toggle in each boss module that draws.

| Where | Mechanic | Drawn |
|---|---|---|
| MC | Living Bomb (Baron Geddon) | 18 yd around the bomb until it goes off |
| MC | Molten Ground | ground area left by the bomb (5 yd) |
| MC | Inferno (Baron Geddon) | 20 yd around Geddon while it lasts |
| MC | Fire Nova (Incindis) | 15 yd around Incindis during the cast |
| MC | Arcane Explosion (Shazzrah) | 20 yd around Shazzrah for the whole fight |
| MC | Wrath of Ragnaros | 25 yd from "Melee Out" until "Melee In" |
| Onyxia's Lair | Rain of Fire (Onyxian Hatcher) | ground area (10 yd) |
| Onyxia's Lair | Fire Nova (Onyxian Warder) | 20 yd before each Warder's next nova (from its second one) |
| Onyxia's Lair | Flame Breath (Onyxia) | 45 yd 120° cone during the cast |
| Onyxia's Lair | Wing Buffet (Onyxia) | 20 yd 120° cone during the cast |
| Onyxia's Lair | Tail Sweep (Onyxia) | 30 yd 90° cone behind her in phases 1 and 3 (needs a DucielPerf build with shape `rotation`) |
| Onyxia's Lair | Fireball (Onyxia, phase 2) | 8 yd around her target during the cast |
| Onyxia's Lair | Deep Breath | while she hovers in phase 2, a faint band where a breath from her spot would go; red from her emote to the end of the fire, plus the Heated Ground it leaves |
| BWL | Bomb (Blackwing Technician) | 5 yd where the Technician's target stood when the throw started, until it lands |
| BWL | Rain of Fire (Blackwing Warlock) | ground area (10 yd) |
| BWL | Flamestrike (Death Talon Hatcher, Blackwing Spellbinder) | 5 yd at the spot it is cast on, for the cast; then the 8 s fire it leaves |
| BWL | Burning Adrenaline (Vaelastrasz) | 10 yd around the player |
| BWL | Flame Breath (Vaelastrasz) | 45 yd 120° cone during the cast |
| BWL | Tail Sweep (Vaelastrasz) | 30 yd 90° cone behind him (needs a DucielPerf build with shape `rotation`) |
| BWL | Blast Wave (Broodlord) | 20 yd while it can come |
| BWL | Alchemist's Fire (Blackwing Alchemist) | 6 yd around each afflicted player |
| BWL | Acid Bomb and Earthquake (Ezzel Darkbrewer) | ground areas (10 yd) |
| BWL | Shadow Flame (Ebonroc, Flamegor, Firemaw, Nefarian) | 45 yd 120° cone during the cast |
| BWL | Wing Buffet (Ebonroc, Flamegor, Firemaw) | 20 yd 120° cone during the cast |
| BWL | War Stomp (Death Talon Wyrmguard) | 15 yd before each Wyrmguard's next stomp (from its second one) |
| BWL | Brood Power: Bronze (Wyrmguard, on the tank) | 10 yd around the spinning tank while it spins |
| ZG | Venom Spit (Razzashi Adder) | 30 yd 120° cone during the cast |
| ZG | Frost Breath (Gahz'ranka) | 20 yd 120° cone during the cast |
| ZG | Unstable Concoction (Gurubashi Bat Rider) | 10 yd on the ground where the bat was when the cast started, for the cast |
| ZG | Flamestrike (Mad Servant) | 5 yd at the spot it is cast on, for the cast; then the fire it leaves |
| ZG | Poison Cloud (Venoxis), Poisonous Blood (Son of Hakkar), Volley (Hakkari Shadow Hunter), Rain of Fire (Voodoo Slave) | ground areas (8 yd) |
| Karazhan (10) | Terrifying Presence (Clawlord Howlfang) | 10 yd around him for the whole fight |
| Karazhan (10) | Reaver Storm (Lord Blackwald II, Dark Rider Champion) | 8 yd around the caster during the cast |
| Karazhan (10) | Grellkin Rain of Fire (Grizikil), Lightning Storm (Grellkin Primalist) | ground areas (20 yd, 8 yd) |
| Black Morass | Whirlwind (Temporal Dust, Infinite Rift-Lord) | 8 yd until the hit |
| Black Morass | Entangling Roots (Mossheart) | 25 yd shortly before it is due |
| Black Morass | Blinding Sand (Drifting Avatar of Sand) | 10 yd during the cast |
| Black Morass | Cowering Roar (Antnormi) | 10 yd from the emote until the fear |
| Black Morass | Sand Breath (Time-Lord Epochronos) | 20 yd 120° cone during the cast |
| Black Morass | Death & Decay (Echo of the Lich King, Epochronos fight) | ground area (8 yd) |

Nefarian: during the Shaman class call, the Corrupted Totems get raid marks
(Fire Nova Skull, Healing Stream Cross, Windfury Square, Stoneskin Moon), set by
the raid leader or an assist. Option "Mark Corrupted Totems".

With DucielPerf, bosses and totems are found among the mobs around you
(`DP_GetNearbyCreatures`), so boss circles and totem marks no longer need anyone
to target them; Technician bombs and Flamestrikes read the caster's target with
`DP_UnitTarget` (0.9.28). Without the DLL, targets and mouseover are used as before.

Cones, the Black Morass cast areas, Onyxia's Fireball and the Warders' Fire Nova need SuperWoW. Planned next:
`documentation/AREAS_TODO.md`.

Areas at a fixed spot (Flamestrike and bomb casts) are laid over the ground like
the server's ground areas, so they follow slopes and steps; areas on a player or
a mob stay flat so they can move with it. DucielPerf 0.9.31 or newer frees these
ground shapes once they are gone, so there is no limit over a raid; with an older
build, past 900 in a session they are drawn flat.

Fixes the same day, after a first test in Black Morass:
- The Whirlwinds were not drawn: they are channeled spells, which SuperWoW
  reports differently from instant casts.
- Boss circles were not drawn in a 5-player party: the boss is now also found
  through party members' targets, and the drawing waits until someone targets it.

### Install check
- At login, a popup (and a chat line) warns when raid module packs are missing
  (link script not run, or run before a pack was added) or disabled in the
  AddOns list, and says how to fix it.
- New `tools\link-lod-addons.bat`: double-click it to link the raid module
  packs. It replaces the PowerShell script in the instructions, which Windows
  often refuses to run ("scripts are disabled on this system").

## 2026-11-20
- Razorgore: Destroy Egg cooldown is 7 s, not 10 s (measured over 152 casts).

## 2026-11-18

### Raid modules load on demand
- Each raid folder is now a load-on-demand sub-addon (`BigWigs_MC`,
  `BigWigs_BWL`...) loaded when you enter its zone: Lua loaded at login goes
  from 3.8 MB to 2.2 MB. Outdoor bosses and battlegrounds still load with the core.
- **Run `tools\link-lod-addons.ps1` once** (right-click, Run with PowerShell)
  and restart the game, or the raid modules are not found.
- Each raid has a "Load modules" button under Boss options to configure it
  outside its zone.

## 2026-11-15: first OctoWoW release
Starting point: the prodigeomix fork plus OctoWoW patches.

- Timers retuned from server scripts and combat logs: Molten Core, Onyxia,
  Zul'Gurub, Karazhan; Golemagg's rager enrage; Thaurissan's Arcane Barrage.
- Faster aura scanning; World Markers plugin (needs a world markers DLL).
- Razorgore: exact egg count from SuperWoW cast events (interrupted casts no
  longer count), shared between raiders.
- Firemaw: Flame Buffet timer on by default, retimed from logs (1.7-3 s).
- Blackwing Alchemist: Alchemist's Fire marking by the raid leader or an
  assist; never uses Skull, Cross or a mark on a mob; the mark follows the fire
  when it jumps; two players afflicted at once are no longer missed.
- Death Talon Wyrmguard and Overseer: vulnerability read from the mob's buff
  (SuperWoW), one bar per mob showing its raid mark; click the bar to target it.
- Bars: modules can show a raid mark beside a bar.
