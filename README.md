# Ashblade Duel (prototype)

![Yan Shuang facing Wei Shan in the moonlit arena](docs/duel.png)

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
| Power Surge (needs the full gold bar) | Q | LT |
| Grab / execute a broken opponent | E | B |
| Pause, attack timings, training dummy, fullscreen | Esc, F1, F2, F11 | Start |

The layout follows Phantom Blade Zero's PC and Xbox defaults. These are the defaults. **Controls**, in the main and pause menus, rebinds any of them. The gamepad column applies to every pad.
If an input is already used, the two actions swap. Esc always pauses. Choices are saved in `user://settings.cfg`.

**Rules.** Blocking and skills spend Qi (blue bar); at zero your guard breaks and a heavy attack executes you.
Blue glint: parry or dodge. Red glint: dodge only. Doing either perfectly is a Veilstep: you reappear behind the attacker.
Dodging or guarding interrupts your own attack at any point except the blow itself, and the combo carries on afterwards.
Every parry needs its own press: hold guard after one and the next hit is only blocked. For 0.8 s after a parry the window for the next is a little wider.
A **grab** goes through guard and parry, and loses to a dodge, a jump or any attack. Two grabs push each other off.
**Hold heavy** to keep the blow back for up to about half a second and catch an early parry. Guard or dodge calls it off.
Two equal blows that meet clash. Hits, parries and Veilsteps fill the gold bar; a Power Surge makes you faster and cuts through guards for 7 seconds.

## Where to tune
- `scripts/moves.gd`: every attack's timing, damage, travel and key poses, plus each fighter's stats
- `scripts/fighter.gd` (top): parry window, dodge length, input buffer, Qi regen, combo memory, and how loose or stiff the body moves (`BODY`, `FREE_ARM`, `SWORD`)
- `scripts/binds.gd`: default controls. `scripts/controls.gd`: the controls screen
- `scripts/brain.gd`: CPU behaviour. `scripts/materials.gd`: fighter colours and surfaces. `scripts/arena.gd`: light, fog, quality presets

## Checks (Git Bash, from this folder)
- `-- --input only=depth`: grabs, held heavies and single-press parries. `-- --sim turtle=1 a=0 b=1 s2=.6 rounds=6`: a bot that only sits and parries against the CPU; it should lose
- `bash tools/sim.sh "1 .5 .5 10" "2 .5 .5 10"`: CPU vs CPU balance (seed, skill 1, skill 2, rounds)
- `bash tools/sheet.sh crane:l1,l2,h1:out`: pose sheet of any moves, saved to `shots/out.png`
- `bash tools/reel.sh "who=crane seq=light,light,heavy out=name"`: filmstrip of real in-game motion
- Run Godot with `-- --contact`: when each blow really lands, compared with its window in `moves.gd`
- Run Godot with `-- --input` (controls test), `-- --rebind` (custom controls test), `-- --tour` (screenshots) or `-- --bench q=2` (performance)
- `bash tools/build.sh crane rakshasa arena`: rebuild models with Blender after editing `tools/*.py`

## Online duels over Hamachi

Both players need the same copy of the game, Hamachi running, and to be in the same Hamachi network. Two people is all it takes.

1. Host: Online duel (Hamachi) > Host a duel. Read out the address shown, or press Copy address.
2. Friend: Online duel (Hamachi) > type that address > Join.
3. Each player picks their own fighter (both may pick the same one; the second wears other colours). The host presses Start the duel. After a match both return to this screen.

If Windows asks about the firewall, allow the game on both private and public networks, since Hamachi often counts as public. The game uses UDP port 27800. No router setup is needed.

Each PC runs its own fighter, and whoever is being attacked decides the outcome on their own screen, so parries and dodges are judged on what you see. The number at the top of the screen is the round trip in ms. Pausing opens the menu, but the duel goes on. `scripts/net.gd` holds all of it. `tools/nettest.sh` runs two copies against each other with fake lag.

## Fighters

- **Wei Shan, the Ash Crane** (`CRANE`): long sword, longest reach, kicks and thrusts.
- **Tie Luo, the Iron Rakshasa** (`RAKSHASA`): great blade, slow, most health, attacks that shrug off light blows.
- **Yan Shuang, the Frost Swallow** (`SWALLOW`): two short sabers. Shortest reach and least health, but the fastest hands: five-part light string, spins where left and right strike in turn, and a thrown pair of crossed cuts for Phantom Edge.

`Moves.ROSTER` lists them. In `moves.gd`, a hit's last value can be `"l"` (left blade) or `"b"` (either), and `both = 1` in a key mirrors the right arm onto the left. The model is `tools/fighter_swallow.py`, the sabers are in `tools/weapons.py`. Balance runs: `tools/sim.sh "seed .6 .6 rounds a b"` with a and b as fighter numbers 0 to 2.
