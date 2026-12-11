# DARKHIDE

A turn-based, story-driven dark fantasy RPG built in Godot 4. Inspired by
**Grim Quest**.

A hidden city in the mountains near ancient Athens, cut off from the world by
a curse. Caves beneath the mountains hide gates torn open by godly conflict —
and the power of **Vessel Swap**, which lets you take on the bodies and
abilities of fallen gods. Every chapter boss you defeat grants a new vessel:
a full physical transformation with its own stats and combat style, while the
same consciousness — the same you — persists underneath.

## Status

Early prototype. Chapters 1 and 2 are playable: main menu, prologue,
character creation (Warrior / Archer / Sorcerer), the town (Guild + Store),
and chapter progression. Chapter 1 has six regular 10-wave dungeons followed
by a boss-only seventh dungeon. Chapter 2 has seven regular 10-wave dungeons
centered on Organic Mass enemies, followed by a boss-only eighth dungeon.
Chapter 1's boss lore is in `docs/Chapter one boss lore.txt`; Chapter 2's
boss is Pantina, the all-seeing god, whose lore is in `docs/Chapter 2.txt`.
Both scrolls display the supplied lore after their bosses are defeated.

Combat includes misses and enemy-specific damage ranges and accuracy. Weapons
have fixed damage and are bought with gold in town; they do not level up.
The Status menu shows the character's stats and lets players switch owned
weapons and armor. Armor can be bought in town and reduces incoming damage;
its equipment model can be extended with cosmetic customization later.
Press **F5** in the town hub to open an admin console with help, healing,
gold, level, and dungeon-unlock commands. **Save & Exit** stores progress and
returns to the title screen.

Chapters 3–10, the RPi5/ESP32-S3 sync system, and mobile (Android/iOS)
polish are still in progress.

A separate, text-only browser edition for e-ink screens is in `kindle/`.
It is a self-contained HTML file intended to run offline on the 2024 6-inch
Kindle where its browser supports opening local files; it is not a native
Kindle app.

The Godot edition uses a minimal dark interface with a scalable illustrated
night backdrop.

## Repo structure

```
darkhide-rpg/
├── README.md
├── project.godot
├── export_presets.cfg
├── logoapp.png
├── darkhide_background.svg          # Scalable night sky and Darkhide skyline
├── scenes/
│   └── Main.tscn
├── scripts/
│   ├── GameState.gd
│   ├── Main.gd
│   ├── Weapons.gd
│   ├── Armors.gd
│   ├── Monsters.gd
│   └── SaveManager.gd
├── docs/
│   ├── Chapters.txt                 # Original prologue and Chapter 1 story
│   └── Game Info.txt                # Original gameplay notes and stats
├── kindle/
│   ├── index.html                   # Minimal e-ink browser edition
│   └── README.md                    # Kindle browser setup and limitations
```

(iOS build coming later — Godot can export to iOS, but it requires building
on macOS with Xcode, so that build will be added once that's set up.)

## Running the builds

- **Windows**: download `builds/windows/DARKHIDE.exe`, run it directly. No
  installer, no extra files needed.
- **Linux**: download `builds/linux/DARKHIDE.x86_64`, mark it executable
  (`chmod +x DARKHIDE.x86_64`), then run it.
- **Android**: download `builds/android/DARKHIDE.apk` to your phone, allow
  installs from that source when prompted, and open it.

## Save data

The game autosaves progress during gameplay and when paused or closed. The
manual **Save** button remains available. Saves use Godot's private `user://`
storage, with a temporary file and backup for recovery. Windows and Android
store saves separately; they are not automatically shared between devices.

## Building it yourself from source

1. Open [Godot 4.x](https://godotengine.org/download) and import the
   `project.godot` file at the repository root.
3. Press **F5** to run it in the editor. Once the game has focus, press
   **F5** while in the town hub to open the admin console. Use
   **Project → Export** to build your own binary for Windows, Linux, or
   Android (export presets are already configured in the project).

## Tech stack

- **Game**: Godot 4 (GDScript), exported to Windows, Linux, and Android from
  a single project
- **Sync server** (planned): a small Python server, run locally on a
  Raspberry Pi 5 acting as its own offline WiFi access point — no internet
  exposure
- **Portable client** (planned): custom C++/Arduino firmware for an
  ESP32-S3 with a TFT screen, running a lightweight offline version of the
  game that syncs with the Pi when back in range

## Design philosophy

- Tight, minimal loops — no feature bloat. Town focuses on the Guild
  (bounties, skills), Store (consumables, weapons, armor), and Status menu.
- Linear, one-way structure — no backtracking.
- Weapons persist across vessels and have fixed damage; purchase stronger
  weapons rather than leveling them. Other stats reset with each new vessel,
  and each vessel is a strict upgrade over the last.

See `docs/Chapters.txt` and `docs/Chapter 2.txt` for the story, and
`docs/Game Info.txt` for the original mechanics notes. The boss-specific lore
source files are in `docs/`.
