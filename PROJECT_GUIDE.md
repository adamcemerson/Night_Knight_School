# Night Knight School — Project Guide

This guide is the practical companion to [`README.md`](README.md). It is written for anyone cloning the repository to run, study, or extend Night Knight School. The two documents share one vision: a classic original *Legend of Zelda*-style **top-down 2D** action-adventure / RPG with a Day / Night **XP-cap** loop and a growing roster of adventurers.

Use this file for:

- **Current status** — the active folder, the playable courtyard, controls, roster, and known leftovers
- **Character pipeline** — how `CharacterData` resources add new playable heroes
- **Roadmap** — the Day / Night loop, remaining systems, and small milestones toward a first complete slice

## Shared vision (short form)

Night Knight School is a top-down 2D action-adventure / RPG. Students go to school by day to learn adventurer theory and practical skills such as potions. Learning raises the player's **maximum XP cap (potential)** in each area. At night, students venture into the real world, fight, and gain **real XP and actual strength** up to that cap.

- Skip school, and growth stops at the current cap.
- Skip night adventuring, and potential stays high while real strength stays low.

The full overview lives in [`README.md`](README.md). Keep both files in agreement whenever the vision or the playable prototype changes.

---

## Current status

### Active project folder

Open **`knight/project.godot`** and make changes in **`knight/`**.

`knight/project.godot` declares Godot feature compatibility `4.7` and renderer `Forward Plus`. The configured main scene is `res://scenes/top_down/courtyard.tscn`. The project window title is still `Knights`. The viewport is 320 × 192, stretched with integer scaling to a 1280 × 768 window. Texture filtering is nearest-neighbor, which keeps the pixel art crisp.

### Current prototype

`knight/` is a playable **top-down courtyard prototype**. The school courtyard is the default F5 scene. Side-scrolling tutorial scenes remain in the project as leftovers.

What the courtyard currently includes:

- A walled 16 × 16 tile yard built from `world_tileset.png`, with palm trees, pillars, benches, and crates
- One shared player body that can become Buddy or Baerus Maxus
- Four-direction walking, with diagonal input normalized so speed stays even
- Facing locked to up, down, left, and right for attacks
- Buddy's directional sword swing, with a short-lived hitbox and slash effect
- Baerus Maxus's firebolt, which travels in the facing direction and bursts on impact
- A training dummy that flashes, shakes, plays a hit sound, and keeps a running hit counter
- A Day / Night lighting tween on **T** or **N**, plus a HUD phase label
- Character swap on **C** or **Tab**
- Background music through the `Music` autoload

Still ahead:

- School lessons and daytime activities
- Potions
- XP awards and the XP cap
- Night-world enemies beyond the training dummy
- Additional maps, rooms, and conversations

Day / Night in the courtyard is a lighting and HUD change. The XP-cap loop described above is the design target for later work.

### Playable controls

| Action | Input map name | Keys |
| --- | --- | --- |
| Move up | `move_up` | **W**, **Up Arrow** |
| Move down | `move_down` | **S**, **Down Arrow** |
| Move left | `move_left` | **A**, **Left Arrow** |
| Move right | `move_right` | **D**, **Right Arrow** |
| Toggle Day / Night | `toggle_day_night` | **T**, **N** |
| Attack | `attack` | **Space**, **J** |
| Swap character | `swap_character` | **C**, **Tab** |

The HUD lists the same actions. It currently prints **T** for Day / Night and **C** for character swap; **N** and **Tab** also work.

Older `P1 ...` and `P2 ...` actions remain in `knight/project.godot` for the leftover side-scrolling scenes.

### Playable roster

| Character | Resource | Class | Attack | Speed | Notes |
| --- | --- | --- | --- | --- | --- |
| **Buddy** | `knight/resources/characters/buddy.tres` | Knight | `sword` | 6 | Default hero. Idle / Walk frames come from `knight/assets/sprites/knight.png`. The sheet is a side-view tutorial Knight; left and right facing use horizontal flip. |
| **Baerus Maxus** | `knight/resources/characters/baerus_maxus.tres` | Grizzly Bear Mage | `firebolt` | 3 | Custom 128 × 64 sheet at `knight/assets/sprites/baerus_maxus.png`, sliced as 32 × 32 frames: four Idle frames on the top row and four Walk frames on the bottom row. The sprite shows a green hood and a fallen oak-branch staff. |

Both characters share `knight/scenes/top_down/buddy.tscn` and `knight/scripts/top_down/buddy.gd`. Swapping applies the selected `CharacterData` in place: sprite frames, movement speed, and attack type.

Current stats use a 1–10 scale:

| Stat | Buddy | Baerus Maxus |
| --- | --- | --- |
| Strength | 6 | 8 |
| Toughness | 6 | 10 |
| Speed | 6 | 3 |
| Brains | 5 | 8 |
| Sneakiness | 4 | 1 |
| Charm | 6 | 7 |
| Night Vision | 5 | 5 |

Movement speed is `speed × 14`, so Buddy walks at 84 pixels per second and Baerus Maxus walks at 42. The other stats are stored on the resource for later systems. The HUD currently shows the hero name and class.

### CharacterData pipeline

New playable heroes are added as Godot resources:

1. Add a sprite sheet under `knight/assets/sprites/`.
2. Create a `CharacterData` resource in `knight/resources/characters/`, using `knight/scripts/top_down/character_data.gd`.
3. Fill in `character_name`, `character_class`, `attack_type` (`sword` or `firebolt`), the 1–10 stats, and `sprite_frames` with `Idle` and `Walk` animations.
4. Preload the new `.tres` file in `knight/scripts/top_down/courtyard.gd` and append it to the courtyard roster.

`CharacterData` lives at `res://scripts/top_down/character_data.gd`. The courtyard loads `buddy.tres` and `baerus_maxus.tres`, then cycles that roster when the player swaps characters.

### Art and audio currently in use

The courtyard mixes tutorial-pack art with project-specific prototype sprites. Tiles are 16 × 16. Character frames are 32 × 32.

| Asset | Path | Role in the courtyard |
| --- | --- | --- |
| World tileset | `knight/assets/sprites/world_tileset.png` | Ground, walls, path tiles, pillars, benches, and crates |
| Palm tree | `knight/assets/sprites/palm_tree.png` | Courtyard trees |
| Knight sheet | `knight/assets/sprites/knight.png` | Buddy Idle / Walk frames |
| Baerus Maxus sheet | `knight/assets/sprites/baerus_maxus.png` | Baerus Maxus Idle / Walk frames |
| Sword | `knight/assets/sprites/sword.png` | Buddy swing sprite |
| Sword slash | `knight/assets/sprites/sword_slash.png` | Three-frame slash effect |
| Training dummy | `knight/assets/sprites/training_dummy.png` | Practice target |
| Firebolt | `knight/assets/sprites/firebolt.png` | Baerus Maxus projectile |
| Firebolt puff | `knight/assets/sprites/firebolt_puff.png` | Three-frame impact burst |
| Pixel Operator fonts | `knight/assets/fonts/` | HUD and dummy labels |
| Music | `knight/assets/music/time_for_adventure.mp3` | Courtyard background music |
| Sound effects | `knight/assets/sounds/` | Swing, cast, hit, and firebolt impact |

Tutorial-pack credits live in [`knight/assets/LICENSE & CREDITS.txt`](knight/assets/LICENSE%20&%20CREDITS.txt). That pack is CC0 and includes sprites by analogStudios_ and RottingPixels, sounds and music from Brackeys, and Pixel Operator fonts by Jayvee Enaguas.

### Opening and running

1. Open Godot Project Manager.
2. Choose **Import** and select `knight/project.godot`, or open that file directly.
3. Press **F5 / Run Project** to run the courtyard. **F6 / Run Current Scene** runs the scene currently open in the editor.

### Current top-down scenes and scripts

| File | Responsibility in the current prototype |
| --- | --- |
| `knight/scenes/top_down/courtyard.tscn` | Main courtyard: tiles, props, dummy, player, camera, lighting, and HUD |
| `knight/scripts/top_down/courtyard.gd` | Day / Night toggle, roster swap, and HUD text |
| `knight/scenes/top_down/buddy.tscn` | Shared player body, collision, sword pivot, and attack audio |
| `knight/scripts/top_down/buddy.gd` | Top-down movement, facing, sword swing, and firebolt cast |
| `knight/scripts/top_down/character_data.gd` | Shared playable-character resource |
| `knight/resources/characters/buddy.tres` | Buddy the Knight definition |
| `knight/resources/characters/baerus_maxus.tres` | Baerus Maxus definition |
| `knight/scenes/top_down/training_dummy.tscn` | Dummy sprite, collision, hurtbox, hit label, and hit sound |
| `knight/scripts/top_down/training_dummy.gd` | Hit counter, flash / shake feedback, and every-fifth-hit burst |
| `knight/scenes/top_down/firebolt.tscn` | Firebolt projectile scene |
| `knight/scripts/top_down/firebolt.gd` | Straight-line travel, hit detection, and impact puff |
| `knight/scenes/music.tscn` | Background music player |

`knight/project.godot` registers `Music` as an autoload so music can continue across scene reloads. `default_bus_layout.tres` defines Music and SFX buses. Web and macOS export presets live in `knight/export_presets.cfg`.

### Current prototype loop

The playable loop today is: enter the courtyard, walk around the props, swap between Buddy and Baerus Maxus, attack the training dummy, and toggle Day / Night lighting. The dummy hit counter resets when the scene reloads. Save data, school lessons, potions, and XP-cap progression are still ahead.

### Folder structure

```
Night_Knight_School/
├── README.md
├── PROJECT_GUIDE.md
├── LICENSE
├── knight/                          # Active Godot 4.7 project
│   ├── project.godot
│   ├── export_presets.cfg
│   ├── default_bus_layout.tres
│   ├── scenes/
│   │   ├── top_down/                # Current courtyard prototype
│   │   │   ├── courtyard.tscn
│   │   │   ├── buddy.tscn
│   │   │   ├── training_dummy.tscn
│   │   │   └── firebolt.tscn
│   │   ├── game.tscn                # Leftover side-scrolling level
│   │   ├── player.tscn
│   │   ├── player2.tscn
│   │   ├── coin.tscn
│   │   ├── platform.tscn
│   │   ├── green_slime_idle.tscn
│   │   ├── killzone.tscn
│   │   └── music.tscn
│   ├── scripts/
│   │   ├── top_down/
│   │   │   ├── courtyard.gd
│   │   │   ├── buddy.gd
│   │   │   ├── character_data.gd
│   │   │   ├── training_dummy.gd
│   │   │   └── firebolt.gd
│   │   ├── player.gd                # Leftover side-scroller movement
│   │   ├── coin.gd
│   │   ├── game_manager.gd
│   │   └── killzone.gd
│   ├── resources/
│   │   └── characters/
│   │       ├── buddy.tres
│   │       └── baerus_maxus.tres
│   └── assets/
│       ├── sprites/
│       ├── sounds/
│       ├── music/
│       ├── fonts/
│       └── LICENSE & CREDITS.txt
└── knights/                         # Older leftover Godot project
```

### Known leftovers

These files remain in the repository and are separate from the courtyard prototype.

- **`knights/`:** an older leftover copy from the initial commit. It has a simpler player script, no Orc companion, and no score / slime / music setup from the later `knight/` work. Keep the folder in place for now. Open `knight/`.
- **Side-scrolling scenes in `knight/`:** `game.tscn`, `player.tscn`, `player2.tscn`, coins, platforms, the green slime, and the killzone still run if opened directly. They are tutorial scaffolding from the earlier platformer prototype.
- **`knight/scripts/1green_slime_idle.tscn`:** a stray scene file stored beside the leftover scripts.
- **`knight/scenes/green_slime_idle.gd`:** the slime script lives next to its scene, while the other leftover scripts live in `knight/scripts/`.

### Known prototype notes

Confirm these in the editor before larger changes.

- **Project naming:** `config/name` is `Knights`; the game is Night Knight School.
- **Buddy art:** the current Knight sheet is the side-view tutorial sprite. Facing still locks to four directions for the sword swing.
- **Shared player scene:** the courtyard player node is still named `Buddy` even after swapping to Baerus Maxus.
- **HUD key hints:** the on-screen help lists **T** and **C**. **N** and **Tab** are also bound.
- **Exports mixed with source:** web and macOS export files sit in `knight/` beside the source. Those builds predate the courtyard work and can lag behind the current main scene.
- **Unused tutorial assets:** extra Orc sheets, fruit, slimes, coins, platforms, and several sound effects remain in the asset folders from the earlier prototype.

### Exports and generated files

The Web and macOS presets target `./nighKnightSchool2.html` and `./nighKnightSchool2.dmg`. Multiple web-export artifacts are checked into `knight/`, including a second set named `nighKnightSchool`. Godot's `.godot/` folders are editor cache and are ignored by Git. `.import` sidecar files beside assets are tracked import metadata.

When cleanup is wanted later, keep exported builds out of the source folders or in a Git-ignored build-output directory. Leave the two-folder layout unchanged until there is an explicit decision to consolidate.

---

## Roadmap

### Top-down Zelda-style architecture

Night Knight School is viewed from above, like the original *Legend of Zelda*:

- Four-direction movement on an overhead map
- A camera that follows the player
- Rooms, paths, school spaces, and outdoor night areas
- Simple, readable combat and interaction
- Clear feedback for health, XP, XP cap, and items such as potions

The courtyard already covers the first playable overhead room: walking, collision, a following camera, two heroes, a practice target, and Day / Night lighting. Later work can add more rooms, a follow camera for larger maps, enemies, and the school / night flow.

| Piece | Status | Role |
| --- | --- | --- |
| Player scene | Implemented | Shared courtyard body with four-direction movement, facing, sword swing, and firebolt cast |
| Character roster | Implemented | Buddy and Baerus Maxus, swapped in place from `CharacterData` resources |
| Courtyard room | Implemented | Overhead starter yard with walls, props, and a training dummy |
| Camera | Implemented | Fixed courtyard camera that frames the 320 × 192 room |
| HUD | Partial | Phase, active hero, and controls. Health, XP, XP cap, and items are still ahead |
| Enemies | Planned | Simple night-world monsters that can be fought for XP |
| Day scene / flow | Planned | School lessons and potion practice that raise the XP cap |
| Night scene / flow | Planned | Real-world adventuring where combat grants XP up to the cap |
| Game state | Planned | Remembers XP, XP cap, learned skills, and potions across day and night |

### Day / Night XP-cap loop

Build the loop in the same terms as the README:

1. **Day (School):** lessons teach adventurer theory and practical skills, including potions. Example lessons: healing potions for after a fight, fire potions for during a fight. Completing learning **raises the XP cap** in the related area.
2. **Night (Real world):** the player explores, fights, and earns **real XP and strength**, never above the current cap.
3. **Synergy:** school without night practice leaves potential unused. Night practice without school hits the cap and stops growth.

The courtyard Day / Night toggle is the first visible piece of that cycle. Start the full loop with one school area and one night area so the cap is easy to see and test.

### Character roster plan

| Character | Status | Notes |
| --- | --- | --- |
| **Buddy** | Playable | Knight. Sword attack. Default courtyard hero. |
| **Baerus Maxus** | Playable | Grizzly Bear Mage. Firebolt attack. |
| Additional knights | Planned | More knight adventurers for the growing roster |
| Additional mages | Planned | More mage adventurers as art and design are ready |
| Other adventurers | Planned | Further playable characters added through `CharacterData` |

### Concrete milestones from the current courtyard

Work in small, playable steps. Each milestone should be easy to run with F5 and easy to explain.

1. **Courtyard starter room.** Done. The overhead yard, walking, collision, camera, HUD, Day / Night lighting, roster swap, attacks, and training dummy are playable.
2. **One night encounter.** Add one simple enemy that uses the same `receive_hit()` path as the training dummy, plus a clear win / retry after a fight.
3. **XP with a visible cap.** Award XP for the fight. Show current XP and the XP cap on the HUD. Stop XP gain when the cap is reached.
4. **One school lesson.** Add a short day activity that raises the XP cap in that area, then return to night adventuring so the new cap can be used.
5. **One potion.** Teach and use a single potion: a healing potion after a fight, or a fire potion during a fight.
6. **Day then night, then day again.** Connect one school visit and one night outing so the XP-cap synergy is playable from start to finish.
7. **Next hero or next room.** Add another `CharacterData` resource, or a second overhead map that the courtyard can lead into.

After that first slice, expand maps, add more lessons and potions, and bring in the next playable characters from the roster.

### Working agreements

- Change the active project in `knight/`.
- Keep [`README.md`](README.md) and this guide aligned on genre, characters, the Day / Night XP-cap loop, and current status.
- Prefer small scenes and readable scripts that a new Godot learner can follow.
- Add new playable heroes through `CharacterData` resources and the courtyard roster.
- Treat tutorial leftovers, including `knights/` and checked-in exports, as known clutter until a later cleanup.

## Credits

Tutorial-pack art, sound, music, and fonts come from the Brackeys pack. See [`knight/assets/LICENSE & CREDITS.txt`](knight/assets/LICENSE%20&%20CREDITS.txt). Baerus Maxus, the training dummy, sword, slash, and firebolt sprites are project prototype art. Repository source is under the MIT [`LICENSE`](LICENSE).
