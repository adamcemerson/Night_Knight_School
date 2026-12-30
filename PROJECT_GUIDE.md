# Night Knight School — Project Guide

This guide is the practical companion to [`README.md`](README.md). It is written for anyone cloning the repository to run, study, or extend Night Knight School. The two documents share one vision: a classic original *Legend of Zelda*-style **top-down 2D** action-adventure / RPG with a Day / Night **XP-cap** loop and a growing roster of adventurers.

Use this file for:

- **Current status** — the active folder, the playable Quad, controls, roster, and known leftovers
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

`knight/` is a playable **top-down Quad prototype**. Hemington's Hero Academy Quad is the default F5 scene. Side-scrolling tutorial scenes remain in the project as leftovers.

The Quad is the southeast corner of the Canal District. A stone-walled Supply Inlet Canal runs down the west edge, and the South Bridge crosses it toward King's Park and the Weaponsmith. The far side of the bridge is blocked for now. East of the canal stands the Dormitory and Kitchens, a long stone lodge with a terracotta roof, chimneys, and an east wing. The L-shaped Main Hall occupies the east side: a slate-roofed great hall behind a twin-towered gatehouse, with a porch facing the Quad and an east wing ending in a round tower. It has a fenced outdoor training yard attached to its south-east corner and a large flagstone square in front of its main entrance. The smaller Administrative Hall, a roofless ruin with a broken turret, sits at the south of the Quad; its front doorway is open, with barrels nearby. Dirt paths, trees, flowers, and lanterns connect the buildings. The map is 48 × 30 tiles, and the camera follows the active hero while staying inside those bounds.

What the Quad currently includes:

- 16 × 16 Ninja Adventure tiles for grass, paths, flagstone paving, canal water, stone banks, the wooden bridge, trees, fences, and yard props
- Building sprites that sort by depth with the heroes, so a hero walks in front of doors and partly behind roofs
- One shared player body that can become Buddy, Baerus Maxus, or Dracizard
- Four-direction walking, with diagonal input normalized so speed stays even
- Facing locked to up, down, left, and right for attacks
- Buddy's directional sword swing, with a short-lived hitbox and slash effect
- Baerus Maxus's firebolt, which travels in the facing direction and bursts on impact
- Dracizard's fiery claw slash, which uses the same short-lived melee hitbox with slash and flame effects
- A training dummy in the outdoor practice yard that flashes, shakes, plays a hit sound, and keeps a running hit counter
- A Day / Night lighting tween on **T** or **N**, plus lantern lights that turn on at Night
- A HUD pinned to a `CanvasLayer` so Combat XP and controls stay crisp while the camera scrolls
- Nighttime slimes that wander, chase, take sword, firebolt, or claw hits, and award Combat XP
- Character swap on **C** or **Tab**
- Background music through the `Music` autoload

Day keeps the Quad free of slimes. Night spawns four slimes at clear spots away from the player and building doorways. Defeated slimes respawn after a short delay while Night continues. Each slime defeat grants 5 Combat XP until the current cap of 15. When the cap is reached, the HUD and floating text tell the player to study by day.

Still ahead:

- School lessons and daytime activities that raise the XP cap
- Hearts, potions, and a fuller health loop
- Additional maps, rooms, and conversations

The XP-cap loop is playable in a first form: night combat fills Combat XP up to the starting cap. Daytime lessons that raise that cap are still ahead.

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
| **Buddy** | `knight/resources/characters/buddy.tres` | Knight | `sword` | 6 | Default hero. Idle / Walk / Attack frames come from the Ninja Adventure Knight sheet at `knight/assets/ninja_adventure/Actor/Character/Knight/SpriteSheet.png`. |
| **Baerus Maxus** | `knight/resources/characters/baerus_maxus.tres` | Grizzly Bear Mage | `firebolt` | 3 | Custom 128 × 64 sheet at `knight/assets/sprites/baerus_maxus.png`, sliced as 32 × 32 frames: four Idle frames on the top row and four Walk frames on the bottom row. The sprite shows a green hood and a fallen oak-branch staff. |
| **Dracizard** ("Drac") | `knight/resources/characters/dracizard.tres` | Dragon Ranger | `claw` | 6 | Front-line fighter. Custom 128 × 128 sheet at `knight/assets/sprites/dracizard.png`, sliced as 32 × 32 frames. Columns are Down, Up, Left, and Right. Rows are Idle 1, Walk step A, Idle 2, and Walk step B. Feet sit at `y=30`, matching Baerus Maxus. |

All three characters share `knight/scenes/top_down/buddy.tscn` and `knight/scripts/top_down/buddy.gd`. Swapping applies the selected `CharacterData` in place: sprite frames, movement speed, and attack type.

Current stats use a 1–10 scale:

| Stat | Buddy | Baerus Maxus | Dracizard |
| --- | --- | --- | --- |
| Strength | 6 | 8 | 8 |
| Toughness | 6 | 10 | 7 |
| Speed | 6 | 3 | 6 |
| Brains | 5 | 8 | 4 |
| Sneakiness | 4 | 1 | 2 |
| Charm | 6 | 7 | 5 |
| Night Vision | 5 | 5 | 6 |

Movement speed is `speed × 14`, so Buddy and Dracizard walk at 84 pixels per second and Baerus Maxus walks at 42. The other stats are stored on the resource for later systems. The HUD currently shows the hero name and class.

### CharacterData pipeline

New playable heroes are added as Godot resources:

1. Add a sprite sheet under `knight/assets/sprites/`.
2. Create a `CharacterData` resource in `knight/resources/characters/`, using `knight/scripts/top_down/character_data.gd`.
3. Fill in `character_name`, optional `nickname`, `character_class`, `attack_type` (`sword`, `firebolt`, or `claw`), the 1–10 stats, and `sprite_frames`. Directional heroes use `IdleDown` / `WalkDown` and the matching Up, Left, and Right clips. Non-directional heroes use `Idle` and `Walk`.
4. Preload the new `.tres` file in `knight/scripts/top_down/courtyard.gd` and append it to the Quad roster.

`CharacterData` lives at `res://scripts/top_down/character_data.gd`. The Quad loads `buddy.tres`, `baerus_maxus.tres`, and `dracizard.tres`, then cycles that roster when the player swaps characters.

### Art and audio currently in use

The Quad uses the CC0 Ninja Adventure pack for tiles, Buddy, slimes, and combat effects, plus project-specific prototype sprites. Tiles and slime frames are 16 × 16.

| Asset | Path | Role in the Quad |
| --- | --- | --- |
| Ninja Adventure tilesets | `knight/assets/ninja_adventure/Backgrounds/Tilesets/` | Grass, paths, flagstones, canal water, stone banks, trees, weeds, fences, and yard props |
| Quad buildings | `knight/assets/sprites/quad_buildings/` | Original Dormitory, Main Hall, and Administrative Hall sprites. Edit and rerun `tools/generate_quad_buildings.py` (Python 3 with Pillow) to change them; placement and collision live in `BUILDINGS` in `quad_map.gd` |
| Knight sheet | `knight/assets/ninja_adventure/Actor/Character/Knight/SpriteSheet.png` | Buddy four-direction Idle / Walk / Attack frames |
| Slime sheet | `knight/assets/ninja_adventure/Actor/Monster/Slime/Slime.png` | Nighttime slime bounce frames: Down, Up, Left, Right |
| Baerus Maxus sheet | `knight/assets/sprites/baerus_maxus.png` | Baerus Maxus Idle / Walk frames |
| Dracizard sheet | `knight/assets/sprites/dracizard.png` | Dracizard four-direction Idle / Walk frames |
| Sword | `knight/assets/ninja_adventure/Items/Equipment/Weapon/Sword.png` | Buddy swing sprite |
| Sword slash | `knight/assets/ninja_adventure/FX/Attack/Cut/SpriteSheet.png` | Slash effect for sword and claw attacks |
| Flame puff | `knight/assets/ninja_adventure/FX/Elemental/Flam/puff_sheet.png` | Firebolt impact burst and Dracizard claw flame |
| Training dummy | `knight/assets/sprites/training_dummy.png` | Practice target |
| Firebolt | `knight/assets/ninja_adventure/FX/Projectile/Fireball.png` | Baerus Maxus projectile |
| Firebolt puff | `knight/assets/ninja_adventure/FX/Elemental/Flam/puff_sheet.png` | Impact burst |
| Pixel Operator fonts | `knight/assets/fonts/` | HUD and dummy labels |
| Music | `knight/assets/music/time_for_adventure.mp3` | Courtyard background music |
| Sound effects | `knight/assets/sounds/` | Swing, cast, hit, bump, and firebolt impact |

Ninja Adventure credits live in [`knight/assets/ninja_adventure/ATTRIBUTION.txt`](knight/assets/ninja_adventure/ATTRIBUTION.txt). Tutorial-pack music, sounds, and fonts remain credited in [`knight/assets/LICENSE & CREDITS.txt`](knight/assets/LICENSE%20&%20CREDITS.txt).

### Opening and running

1. Open Godot Project Manager.
2. Choose **Import** and select `knight/project.godot`, or open that file directly.
3. Press **F5 / Run Project** to run Hemington's Quad. **F6 / Run Current Scene** runs the scene currently open in the editor.

### Current top-down scenes and scripts

| File | Responsibility in the current prototype |
| --- | --- |
| `knight/scenes/top_down/courtyard.tscn` | Hemington's Quad: tile layers, dummy, player, camera, lighting, and HUD |
| `knight/scripts/top_down/courtyard.gd` | Day / Night toggle, slime spawn and despawn, Combat XP, roster swap, camera follow, and HUD text |
| `knight/scripts/top_down/quad_map.gd` | Paints the scrollable Quad, canal, bridge, buildings, training yard, lanterns, and map labels |
| `knight/scenes/top_down/buddy.tscn` | Shared player body, collision, sword pivot, and attack audio |
| `knight/scripts/top_down/buddy.gd` | Top-down movement, facing, sword swing, claw slash, firebolt cast, bump knockback, and invulnerability blink |
| `knight/scenes/top_down/slime.tscn` | Reusable slime body, bounce frames, hurtbox, and hit sound |
| `knight/scripts/top_down/slime.gd` | Four-direction bounce animation, wander / chase hops, hit flash, knockback, and defeat pop |
| `knight/scripts/top_down/character_data.gd` | Shared playable-character resource |
| `knight/resources/characters/buddy.tres` | Buddy the Knight definition |
| `knight/resources/characters/baerus_maxus.tres` | Baerus Maxus definition |
| `knight/resources/characters/dracizard.tres` | Dracizard definition |
| `knight/scenes/top_down/training_dummy.tscn` | Dummy sprite, collision, hurtbox, hit label, and hit sound |
| `knight/scripts/top_down/training_dummy.gd` | Hit counter, flash / shake feedback, and every-fifth-hit burst |
| `knight/scenes/top_down/firebolt.tscn` | Firebolt projectile scene |
| `knight/scripts/top_down/firebolt.gd` | Straight-line travel, hit detection, and impact puff |
| `knight/scenes/music.tscn` | Background music player |

`knight/project.godot` registers `Music` as an autoload so music can continue across scene reloads. `default_bus_layout.tres` defines Music and SFX buses. Web and macOS export presets live in `knight/export_presets.cfg`.

### Current prototype loop

The playable loop today is: enter Hemington's Quad, walk the paths and South Bridge, swap among Buddy, Baerus Maxus, and Dracizard, practice on the training dummy in the outdoor yard, toggle Night to fight slimes for Combat XP, and return to Day to clear the grounds. The dummy hit counter and Combat XP reset when the scene reloads. Save data, school lessons that raise the cap, potions, and hearts are still ahead.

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
│   │   ├── top_down/                # Current Quad prototype
│   │   │   ├── courtyard.tscn
│   │   │   ├── buddy.tscn
│   │   │   ├── training_dummy.tscn
│   │   │   ├── firebolt.tscn
│   │   │   └── slime.tscn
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
│   │   │   ├── quad_map.gd
│   │   │   ├── buddy.gd
│   │   │   ├── character_data.gd
│   │   │   ├── training_dummy.gd
│   │   │   ├── firebolt.gd
│   │   │   └── slime.gd
│   │   ├── player.gd                # Leftover side-scroller movement
│   │   ├── coin.gd
│   │   ├── game_manager.gd
│   │   └── killzone.gd
│   ├── resources/
│   │   └── characters/
│   │       ├── buddy.tres
│   │       ├── baerus_maxus.tres
│   │       └── dracizard.tres
│   └── assets/
│       ├── ninja_adventure/
│       ├── sprites/
│       ├── sounds/
│       ├── music/
│       ├── fonts/
│       └── LICENSE & CREDITS.txt
├── tools/                           # Quad building sprite generator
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
- **Buddy art:** Buddy uses the 16 × 16 Ninja Adventure Knight sheet with four-direction animations.
- **Shared player scene:** the courtyard player node is still named `Buddy` even after swapping to Baerus Maxus or Dracizard.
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

The Quad already covers the first playable overhead map: walking, collision, a following camera clamped to the grounds, three heroes, a practice target, Day / Night lighting, and nighttime slimes. Later work can add more rooms, hearts, and school lessons that raise the XP cap.

| Piece | Status | Role |
| --- | --- | --- |
| Player scene | Implemented | Shared courtyard body with four-direction movement, facing, sword swing, claw slash, and firebolt cast |
| Character roster | Implemented | Buddy, Baerus Maxus, and Dracizard, swapped in place from `CharacterData` resources |
| Quad map | Implemented | Scrollable Hemington's Quad with canal, bridge, three halls, and a training yard |
| Camera | Implemented | Follow camera clamped to the 768 × 480 Quad bounds |
| HUD | Partial | Phase, active hero, Combat XP, XP cap, and controls. Hearts and items are still ahead |
| Enemies | Partial | Nighttime slimes wander, chase, and grant Combat XP when defeated |
| Day scene / flow | Planned | School lessons and potion practice that raise the XP cap |
| Night scene / flow | Partial | Night courtyard combat grants XP up to the current cap |
| Game state | Planned | Remembers XP, XP cap, learned skills, and potions across day and night |

### Day / Night XP-cap loop

Build the loop in the same terms as the README:

1. **Day (School):** lessons teach adventurer theory and practical skills, including potions. Example lessons: healing potions for after a fight, fire potions for during a fight. Completing learning **raises the XP cap** in the related area.
2. **Night (Real world):** the player explores, fights, and earns **real XP and strength**, never above the current cap.
3. **Synergy:** school without night practice leaves potential unused. Night practice without school hits the cap and stops growth.

The Quad Day / Night toggle is the first visible piece of that cycle. Start the full loop with one school area and one night area so the cap is easy to see and test.

### Character roster plan

| Character | Status | Notes |
| --- | --- | --- |
| **Buddy** | Playable | Knight. Sword attack. Default courtyard hero. |
| **Baerus Maxus** | Playable | Grizzly Bear Mage. Firebolt attack. |
| **Dracizard** | Playable | Dragon Ranger. Front-line claw attack. |
| Additional knights | Planned | More knight adventurers for the growing roster |
| Additional mages | Planned | More mage adventurers as art and design are ready |
| Other adventurers | Planned | Further playable characters added through `CharacterData` |

### Concrete milestones from the current courtyard

Work in small, playable steps. Each milestone should be easy to run with F5 and easy to explain.

1. **Courtyard starter room.** Done. The overhead yard, walking, collision, camera, HUD, Day / Night lighting, roster swap, attacks, and training dummy are playable. The starter yard has since expanded into the scrollable Hemington's Hero Academy Quad.
2. **One night encounter.** Done. Nighttime slimes use the same `receive_hit()` path as the training dummy. Day clears the yard, and defeated slimes respawn while Night continues.
3. **XP with a visible cap.** Done in a first form. Slime defeats award Combat XP, the HUD shows current XP and the cap, and XP stops at the cap until a daytime lesson raises it.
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

Quad tiles, Buddy, slime, sword, slash, flame, and firebolt art come from the CC0 Ninja Adventure pack by Pixel-boy and AAA. See [`knight/assets/ninja_adventure/ATTRIBUTION.txt`](knight/assets/ninja_adventure/ATTRIBUTION.txt). Music, sound effects, and fonts come from the Brackeys pack; see [`knight/assets/LICENSE & CREDITS.txt`](knight/assets/LICENSE%20&%20CREDITS.txt). Baerus Maxus, Dracizard, and the training dummy are project prototype art. Repository source is under the MIT [`LICENSE`](LICENSE).
