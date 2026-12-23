# Ashblade Duel (prototype)

![Yan Shuang facing Wei Shan in the moonlit arena](docs/duel.png)

![Character select with all six fighters](docs/select.png)

## Download and play

Windows only. Get `AshbladeDuel.zip` from the **Releases** section of this page, unzip it and run `AshbladeDuel.exe`. Nothing to install. Windows may warn about an unknown publisher, because the game is not signed: choose More info, then Run anyway.

To duel a friend online, see [Online duels over Hamachi](#online-duels-over-hamachi). Both players need the same version.

To open the project itself, use Godot 4.7.2.

Open `project.godot` in Godot 4.7 and press F5.

| Action | Keyboard / mouse | Gamepad |
|---|---|---|
| Move | WASD | Left stick |
| Light / heavy attack | LMB / F (or J / K) | X / Y |
| Guard, tap late = parry | RMB (or L) | LB |
| Dodge, hold = sprint | Shift | RB |
| Jump (light = aerial slash, heavy = plunge) | Space | A |
| Special skill 1 (blue) / 2 (red) | hold RMB + F / hold RMB + LMB | hold LB + Y / hold LB + X |
| Phantom Edge | Ctrl | RT |
| Power Surge (one of three gold charges) | Q | LT |
| Change weapon | Tab (or R) | D-pad left |
| Grab / execute a broken opponent | E | B |
| Lock on / unlock | Middle mouse (or T) | R3 (press the right stick) |
| Camera, while unlocked | Mouse | Right stick |
| Pause, attack timings, training dummy, fullscreen | Esc, F1, F2, F11 | Start |

The layout follows Phantom Blade Zero's PC and Xbox defaults. These are the defaults. **Controls**, in the main and pause menus, rebinds any of them. The gamepad column applies to every pad.

On the fighter select screen: left/right or the mouse to move, Enter, click or A to choose, Esc or B to go back. The last tile picks at random. In local versus both players choose at once, player 2 with the gamepad.
If an input is already used, the two actions swap. Esc always pauses. Choices are saved in `user://settings.cfg`.

**Rules.** Blocking and skills spend Qi (blue bar); at zero your guard breaks and a heavy attack executes you.
Blue glint: parry or dodge. Red glint: dodge only. Doing either perfectly is a Veilstep: you reappear behind the attacker.
Dodging or guarding interrupts your own attack at any point except the blow itself, and the combo carries on afterwards.
Attacking out of a sprint gives a dash attack, once per dash: attacks after it carry on the normal combo until you dash again.
**Lock on:** a match starts locked on, so camera and fighter follow the opponent. Unlocked, you steer the camera, and attacks, thrown blades, dodges and guard go where you face or point the movement keys. Guard does not cover your back. An arrow at the edge of the screen shows where an unseen opponent is. In local versus the shared camera stays as it is.
**Hit in a combo:** a new press of guard or dodge breaks out, so you can parry, block or dodge the next blow. It costs Qi (6 for guard, 14 for dodge) and half as much again each further time in the same combo; without the Qi the combo goes through. A parry straight out of a hit only saves you: no Qi back and no stagger. There is no way out of a launch, a knockdown, a broken guard or your own parried blow.
**Knocked down:** you are safe on the ground, but only until just after your feet land. From then on guard, dodge, attack or moving gets you up at once. Press dodge while lying down to roll left or right instead: safe at the start, open at the end.
Every parry needs its own press: hold guard after one and the next hit is only blocked. For 0.8 s after a parry the window for the next is a little wider.
A **grab** goes through guard and parry, and loses to a dodge, a jump or any attack. Two grabs push each other off.
**Hold heavy** to keep the blow back for up to about half a second and catch an early parry. Guard or dodge calls it off.
Two equal blows that meet clash. Hits, parries and Veilsteps fill the gold bar, which holds three charges.
**Power Surge** spends one charge on a burst around you. It goes through guard and through attacks, and can cut short your own attack unless the blow is landing. Dodge it: only a dodge, a red attack or another surge beats it.
**Two weapons:** changing weapon in a combo is an attack of its own and refills your Qi. Changing while standing still gives a third. Then wait 9 seconds. Skills, grabs, surges and backstabs always use the main weapon.
**Heavy strings:** keep pressing heavy for three or four blows in a row. Each costs more Qi than the last (6, 9, 12, 15), and without the Qi the string stops.
**Backstab:** press light or heavy right after a Veilstep. Each fighter has their own, and the victim cannot break out of it.

## Where to tune
- `scripts/moves.gd`: every attack's timing, damage, travel and key poses, plus each fighter's stats
- `scripts/arms.gd`: the second weapons and their moves, heavy strings, surges and backstabs
- `scripts/fighter.gd` (top): parry window, dodge length, input buffer, Qi regen, combo memory, and how loose or stiff the body moves (`BODY`, `FREE_ARM`, `SWORD`)
- `scripts/binds.gd`: default controls. `scripts/controls.gd`: the controls screen
- `scripts/brain.gd`: CPU behaviour. `scripts/materials.gd`: fighter colours and surfaces. `scripts/arena.gd`: light, fog, quality presets

## Stages
Chosen after the fighters. Online, the host chooses. All four have the same flat fighting circle, so they differ only in looks and sound.
- **Moonlit Temple**: the original court at night.
- **Whispering Bamboo**: a mossy clearing at first light.
- **Frozen Summit**: a snowed-in terrace with a giant's sword.
- **Ember Crucible**: an iron floor over a lake of molten metal.

To add one: a `tools/<id>.py` model script using `tools/scenery.py`, an entry in `MAPS` in `scripts/arena.gd`, then `tools/build.sh <id>` and `tools/maps.sh card <number>`.

## Checks (Git Bash, from this folder)
- `bash tools/maps.sh 1 2 3`: pictures of those stages.
- `bash tools/check.sh`: do all scripts compile?
- `-- --input only=depth`: grabs, held heavies and single-press parries. `-- --sim turtle=1 a=0 b=1 s2=.6 rounds=6`: a bot that only sits and parries against the CPU; it should lose nearly every round. `turtle=mash` taps guard without pause and should lose them all
- Run Godot with `-- --arms who=0`: changing weapon, heavy strings, Power Surge and backstabs
- `bash tools/table.sh 8 131 .6`: every fighter against every other (rounds, seed, CPU skill), with totals
- `bash tools/sim.sh "1 .5 .5 10" "2 .5 .5 10"`: CPU vs CPU balance (seed, skill 1, skill 2, rounds)
- `bash tools/sheet.sh crane:l1,l2,h1:out`: pose sheet of any moves, saved to `shots/out.png`
- `bash tools/reel.sh "who=crane seq=light,light,heavy out=name"`: filmstrip of real in-game motion
- Run Godot with `-- --contact`: when each blow really lands, compared with its window in `moves.gd`
- Run Godot with `-- --input` (controls test), `-- --dash` (one dash attack per dash), `-- --lock` (lock on and unlock), `-- --ground` (getting up and the side roll), `-- --answer who=0` (can every blow of a combo be answered?), `-- --answer rules=1` (the limits of that), `-- --rebind` (custom controls test), `-- --tour` (screenshots) or `-- --bench q=2` (performance)
- `bash tools/build.sh crane rakshasa arena`: rebuild models with Blender after editing `tools/*.py`

## Online duels over Hamachi

Both players need the same copy of the game, Hamachi running, and to be in the same Hamachi network. Two people is all it takes.

1. Host: Online duel (Hamachi) > Host a duel. Read out the address shown, or press Copy address.
2. Friend: Online duel (Hamachi) > type that address > Join.
3. Both land on the fighter select screen and see each other's cursor. The duel starts by itself once both have chosen (both may pick the same fighter; the second wears other colours). After a match both return to this screen. Both PCs need the same version of the game.

If Windows asks about the firewall, allow the game on both private and public networks, since Hamachi often counts as public. The game uses UDP port 27800. No router setup is needed.

Each PC runs its own fighter, and whoever is being attacked decides the outcome on their own screen, so parries and dodges are judged on what you see. The number at the top of the screen is the round trip in ms. Pausing opens the menu, but the duel goes on. `scripts/net.gd` holds all of it. `tools/nettest.sh` runs two copies against each other with fake lag.

## Fighters

- **Wei Shan, the Ash Crane** (`CRANE`): long sword, longest reach, kicks and thrusts.
- **Tie Luo, the Iron Rakshasa** (`RAKSHASA`): great blade, slow, most health, attacks that shrug off light blows.
- **Yan Shuang, the Frost Swallow** (`SWALLOW`): two short sabers. Shortest reach and least health, but the fastest hands: five-part light string, spins where left and right strike in turn, and a thrown pair of crossed cuts for Phantom Edge.
- **Hei Yan, the Ember Fist** (`EMBER`): bronze gauntlets, short reach, armoured heavies. Landing blows builds heat (orange bar), which cools when idle; at full heat the next heavy attack is one explosive palm. After a grab lands, press light for elbows or heavy for a slam.
- **Bai He, the Drunken Immortal** (`IMMORTAL`): spear and wine gourd. Several moves sway under high swings. Phantom Edge is a drink: it restores some Qi and strengthens the next four blows, but leaves Bai He open while drinking.
- **Mo Lian, the Hollow Puppeteer** (`PUPPETEER`): a sickle on a long chain. Longest reach, weaker up close. Phantom Edge is a hook that drags the opponent in; if it is parried, Mo Lian is dragged instead.

Second weapons: Wei Shan **Heron Spear** (long reach), Tie Luo **Tiger Axes** (quick, short), Yan Shuang **Frost Fang** (long blade), Hei Yan **Furnace Hammer** (slow, armoured), Bai He **Willow Sword** (close and quick), Mo Lian **Widow Crescents** (claws for close range). Their models are in `tools/weapons3.py`.

`Moves.ROSTER` lists them. In `moves.gd`, a hit's last value can be `"l"` (left blade) or `"b"` (either), and `both = 1` in a key mirrors the right arm onto the left. The last three fighters' moves are in `scripts/masters.gd`, their weapons in `tools/weapons2.py`, and the chain is `scripts/chain_links.gd`. Each model is `tools/fighter_<name>.py`. Balance runs: `tools/sim.sh "seed .6 .6 rounds a b"` with a and b as fighter numbers 0 to 5, or `tools/matrix.sh rounds seed skill "3 0" "3 1"` for several pairings at once.
