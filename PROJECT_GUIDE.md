# Night Knight School — Project Guide

This guide is the practical companion to [`README.md`](README.md). It is written for Adam, his son, and anyone helping them build Night Knight School. The two documents share one vision: a classic original *Legend of Zelda*-style **top-down 2D** action-adventure / RPG with a Day / Night **XP-cap** loop, **Buddy the Knight** as the starter placeholder, and a growing roster of adventurers.

Use this file for:

- **Where we are today** — the active folder, the current prototype, and known leftovers
- **Where we are going** — top-down architecture, the Day / Night loop, the character roster, and small milestones toward a first playable top-down slice

## Shared vision (short form)

Night Knight School is a fun, creative father-and-son 2D game. Students go to school by day to learn adventurer theory and practical skills such as potions. Learning raises the player's **maximum XP cap (potential)** in each area. At night, students venture into the real world, fight, and gain **real XP and actual strength** up to that cap.

- Skip school, and growth stops at the current cap.
- Skip night adventuring, and potential stays high while real strength stays low.

The full overview lives in [`README.md`](README.md). Keep both files in agreement whenever the vision changes.

---

## Where we are today

### Active project folder

Open **`knight/project.godot`** and make changes in **`knight/`**.

`knight/project.godot` declares Godot feature compatibility `4.7` and renderer `Forward Plus`. The configured main scene is `res://scenes/game.tscn`. The project window title is still `Knights`.

### Current prototype

`knight/` is an early **side-scrolling platformer prototype** started from the Brackeys Godot tutorial. It is useful scaffolding while the project transitions to top-down play. The finished Night Knight School game is still ahead.

What the current prototype includes:

- A Knight character that moves left and right, jumps, and plays Idle / Run / Jump animations
- **Buddy the Orc**, a second character scene added as a travel companion; two-player controls are incomplete
- Coins that raise a session score
- A green slime that patrols and is dangerous on contact
- A fall killzone, plus a short slow-motion restart after a hit
- Background music through a `Music` autoload

Still ahead:

- Top-down overhead movement, camera, maps, and combat
- The school / daytime system
- Potions
- XP-cap progression
- The expanding playable-character roster

The current Knight sprite and Buddy the Orc belong to this tutorial prototype. In the game we are building, **Buddy the Knight** is the initial placeholder playable character.

### Known leftover: `knights/`

The repository also contains `knights/`, an older leftover copy from the initial commit. Both folders began as similar tutorial projects. Later work landed in `knight/`. `knights/` is a smaller snapshot: it has a simpler player script, no Orc companion, and no score / slime / music setup from the later `knight/` work.

Keep both directories in place for now. Open `knight/`. Treat `knight/` as the active source.

### Opening and running

1. Open Godot Project Manager.
2. Choose **Import** and select `knight/project.godot`, or open that file directly.
3. Press **F5 / Run Project** to run the main scene. **F6 / Run Current Scene** runs the scene currently open in the editor.

Current prototype controls use the arrow keys to move and Space to jump. Input actions named `P1 ...` and `P2 ...` exist in `knight/project.godot`; both sets currently map to those same keys. `knight/scripts/player.gd` reads the `P2` actions.

### Current scenes and scripts

`knight/scenes/game.tscn` is the current level. It composes tile-map layers, the Knight, Buddy the Orc, a camera, coins, platforms, a slime, a score label, and a fall boundary. Reusable objects live under `knight/scenes/`. Scripts stay close to the objects they control. Art, audio, and fonts live under `knight/assets/`.

| File | Responsibility in the current prototype |
| --- | --- |
| `knight/scenes/game.tscn` | Main side-scrolling level |
| `knight/scenes/player.tscn` | Knight body, collision, sprite frames, and player script |
| `knight/scenes/player2.tscn` | Buddy the Orc companion scene; uses the same player movement script |
| `knight/scripts/player.gd` | Gravity, jump, horizontal movement, sprite flip, Idle / Run / Jump |
| `knight/scenes/coin.tscn`, `knight/scripts/coin.gd` | Coin pickup, sound, and score award |
| `knight/scripts/game_manager.gd` | Session score and score label |
| `knight/scenes/green_slime_idle.tscn`, `knight/scenes/green_slime_idle.gd` | Slime patrol; contact is hazardous |
| `knight/scenes/killzone.tscn`, `knight/scripts/killzone.gd` | Slow-motion death, then reload the current scene |
| `knight/scenes/platform.tscn` | Reusable one-way platform |
| `knight/scenes/music.tscn` | Background music player |

`knight/project.godot` registers `Music` as an autoload so music can continue across scene reloads. `default_bus_layout.tres` defines Music and SFX buses. Web and macOS export presets live in `knight/export_presets.cfg`.

### Current prototype loop

The playable loop today is: traverse the side-scrolling level, jump between surfaces, collect coins, avoid the slime and falling, and restart after a hit. Score resets when the scene reloads. Save data and Day / Night progression are still ahead.

### Known prototype issues

These notes describe the current starter project. Confirm them in the editor before larger changes.

- **Two project directories:** `knight/` is active; `knights/` can be opened by accident.
- **Two character instances:** `game.tscn` places both the Knight and Buddy the Orc. Both currently share `player.gd` and the same keys, so companion / two-player behavior is unfinished.
- **Collision layers:** the Knight instance in `game.tscn` uses collision layer 2. Coin and killzone areas use collision mask 2. Check Buddy the Orc's collision and input in Godot before relying on that scene.
- **Stopping feel:** with no input, `player.gd` uses `move_toward(velocity.x, 0, SPEED)` without scaling by `delta`, so deceleration can depend on the physics tick rate.
- **Death handling:** `killzone.gd` looks for a child named `CollisionShape2D` on the body that entered. That assumes a specific node layout.
- **Project naming:** `config/name` is `Knights`; the game is Night Knight School.
- **Large viewport:** the configured viewport is 2700 × 1000. Revisit window and camera size when the top-down slice starts.
- **Exports mixed with source:** web and macOS export files sit in `knight/` beside the source. Git history shows some exports were added before later gameplay edits, so they may not match the current scenes.
- **Unused tutorial assets:** extra Orc sheets, fruit, purple slime, and several sound effects are in the asset folders and are not all used by the current scenes.

### Exports and generated files

The Web and macOS presets target `./nighKnightSchool2.html` and `./nighKnightSchool2.dmg`. Multiple web-export artifacts are checked into `knight/`, including a second set named `nighKnightSchool`. Godot's `.godot/` folders are editor cache and are ignored by Git. `.import` sidecar files beside assets are tracked import metadata.

When cleanup is wanted later, keep exported builds out of the source folders or in a Git-ignored build-output directory. Leave the two-folder layout unchanged until there is an explicit decision to consolidate.

---

## Where we are going

### Top-down Zelda-style architecture

The game we are building is viewed from above, like the original *Legend of Zelda*:

- Four-direction movement on an overhead map
- A camera that follows the player
- Rooms, paths, school spaces, and outdoor night areas
- Simple, readable combat and interaction
- Clear feedback for health, XP, XP cap, and items such as potions

A practical Godot shape for that slice:

| Piece | Role |
| --- | --- |
| Player scene | Buddy the Knight (placeholder), four-direction movement, facing, and a basic attack |
| World / room scenes | Overhead maps with walls, doors, and spawn points |
| Camera | Follows the player; stays readable on a modest pixel-art viewport |
| Enemies | Simple night-world monsters that can be fought for XP |
| HUD | Health, current XP, XP cap, and equipped potion or item |
| Day scene / flow | School lessons and potion practice that raise the XP cap |
| Night scene / flow | Real-world adventuring where combat grants XP up to the cap |
| Game state | Remembers XP, XP cap, learned skills, and potions across day and night |

Keep the current side-scrolling `game.tscn` available as a reference while the first top-down scene is built. New top-down work can live in new scenes so the starter prototype stays runnable until the overhead slice replaces it.

### Day / Night XP-cap loop

Build the loop in the same terms as the README:

1. **Day (School):** lessons teach adventurer theory and practical skills, including potions. Example lessons: healing potions for after a fight, fire potions for during a fight. Completing learning **raises the XP cap** in the related area.
2. **Night (Real world):** the player explores, fights, and earns **real XP and strength**, never above the current cap.
3. **Synergy:** school without night practice leaves potential unused. Night practice without school hits the cap and stops growth.

Start with one school area and one night area so the cap is easy to see and test.

### Character roster plan

| Character | Status | Notes |
| --- | --- | --- |
| **Buddy the Knight** | Starter placeholder | First playable character for the top-down slice |
| Additional knights | Planned | Adam and his son are designing more knight adventurers |
| Mages | Planned | Another adventurer archetype for the growing roster |
| Other adventurers | Planned | Further playable characters as the family designs them |

The current prototype Knight and Buddy the Orc are tutorial stand-ins. The top-down slice should introduce **Buddy the Knight** as the playable placeholder, then add roster characters as art and design are ready.

### Concrete milestones to a first playable top-down slice

Work in small, playable steps. Each milestone should be easy to run with F5 and easy to explain.

1. **Top-down test room.** Add a new overhead scene with a floor, walls, and a spawn point. Leave the current side-scrolling main scene in the project until the new scene is ready to become the default.
2. **Buddy the Knight moves in four directions.** Create a placeholder player that walks up, down, left, and right, faces the move direction, and stops cleanly. Top-down movement uses walking on the map plane.
3. **Camera and collision.** Follow Buddy with a top-down camera. Walk into walls and stop. Keep the viewport modest and readable.
4. **One night encounter.** Add one simple enemy, a basic attack, and a clear win / retry after a fight.
5. **XP with a visible cap.** Award XP for the fight. Show current XP and the XP cap on the HUD. Stop XP gain when the cap is reached.
6. **One school lesson.** Add a short day activity that raises the XP cap in that area, then return to night adventuring so the new cap can be used.
7. **One potion.** Teach and use a single potion: a healing potion after a fight, or a fire potion during a fight.
8. **Day then night, then day again.** Connect one school visit and one night outing so the XP-cap synergy is playable from start to finish.

After that first slice, expand maps, add more lessons and potions, and bring in the next playable characters from the roster.

### Working agreements

- Change the active project in `knight/`.
- Keep [`README.md`](README.md) and this guide aligned on genre, characters, the Day / Night XP-cap loop, and current status.
- Prefer small scenes and readable scripts that a new Godot learner can follow.
- Treat tutorial leftovers, including `knights/` and checked-in exports, as known clutter until a later cleanup.

## Credits

Current prototype art, sound, music, and fonts come from the Brackeys tutorial pack. See [`knight/assets/LICENSE & CREDITS.txt`](knight/assets/LICENSE%20&%20CREDITS.txt). Repository source is under the MIT [`LICENSE`](LICENSE).
