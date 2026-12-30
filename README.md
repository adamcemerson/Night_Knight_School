# Night Knight School

**Night Knight School** is a classic original *Legend of Zelda*-style **top-down 2D action-adventure / RPG**. Students learn at school by day, then venture out at night to put those lessons to work.

The tone is approachable, adventurous, and encouraging. Clone the repository, open the Godot project, and try the current Quad prototype.

## What the game is

- **Perspective and genre:** Top-down 2D action-adventure / RPG, in the spirit of the original *Legend of Zelda*. The player looks down on the world, walks in four directions, explores rooms and outdoor areas, talks to people, and fights monsters.
- **Playable characters:** The Quad roster currently includes **Buddy** the Knight, **Baerus Maxus** the Grizzly Bear Mage, and **Dracizard** the Dragon Ranger. More adventurers can join through the shared `CharacterData` pipeline.
- **Core loop:** A Day / Night cycle with an **XP cap**. School raises how far a student *can* grow. Night adventuring is where they earn real strength.

## The Day / Night XP-cap loop

The heart of Night Knight School is the pairing of classroom learning and real-world practice.

### Day — School

Students attend school to learn the theory of being an adventurer and practical skills such as potions:

- **Healing potions** for after a fight
- **Fire potions** for during a fight

Learning in school **raises the player's maximum XP cap (potential)** in each area.

### Night — The real world

Students venture out into the real world to fight and gain **real XP and actual strength** from combat experience, up to their current XP cap.

### Why both halves matter

- Skipping school means the student hits the XP cap and cannot grow stronger in that area.
- Skipping night adventuring means the student has huge XP potential and little real strength, because they have not built real experience.

School and night practice work together. One opens the door; the other walks through it.

The Quad already toggles Day and Night. Daytime school lessons that raise the XP cap, potions, and hearts are still ahead. Nighttime slime fights award Combat XP up to the current cap.

## Current status

The active Godot 4.7 project lives in [`knight/`](knight/). Open `knight/project.godot`. The main scene is Hemington's Hero Academy Quad at `res://scenes/top_down/courtyard.tscn`.

The playable Quad currently includes:

- A scrollable Canal District corner with the Supply Inlet Canal, South Bridge, terracotta-roofed Dormitory and Kitchens, castle-style L-shaped Main Hall, stone-paved courtyard square, outdoor training yard, and ruined Administrative Hall
- Four-direction walking with **WASD** or the **Arrow keys**, plus a following camera clamped to the map
- A Day / Night lighting toggle on **T** or **N**, with warm lanterns that glow after dusk
- Attacks on **Space** or **J**: Buddy swings a sword; Baerus Maxus casts a firebolt; Dracizard slashes with a fiery claw
- Character swap on **C** or **Tab**
- A training dummy in the outdoor practice yard, with a visible hit counter
- Nighttime slimes that hop around the Quad, chase nearby heroes, and can be defeated for Combat XP
- A HUD that stays pinned in screen space and shows the current phase, the active hero, Combat XP versus the XP cap, and the controls
- Background music through the `Music` autoload

Daytime keeps the Quad peaceful. Switching to Night spawns slimes at clear spots away from the player and building doorways. Defeated slimes return after a short delay while Night continues. Switching back to Day removes them.

The repository still contains leftover side-scrolling tutorial scenes in `knight/`, plus [`knights/`](knights/), an older leftover copy from the initial commit. Treat `knight/` as the project to open and change, and use Hemington's Quad as the current playable prototype.

For folder notes, the character pipeline, art credits, and next milestones, see [`PROJECT_GUIDE.md`](PROJECT_GUIDE.md).

## How to run the current prototype

1. Open Godot 4.7 (the project declares feature compatibility `4.7`).
2. Import or open `knight/project.godot`.
3. Press **F5** to run the main scene, Hemington's Hero Academy Quad at `res://scenes/top_down/courtyard.tscn`.

| Action | Keys |
| --- | --- |
| Move | **WASD** or **Arrow keys** |
| Toggle Day / Night | **T** or **N** |
| Attack | **Space** or **J** |
| Swap character | **C** or **Tab** |

Walk the Quad paths to the South Bridge, the three academy buildings, and the fenced training yard. Press **T** or **N** to enter Night, then fight the slimes with sword slashes, firebolts, or claw strikes. Each slime takes three hits. A slime bump knocks the hero back and grants a short invulnerability blink.

## Playable roster

| Character | Class | Attack | Notes |
| --- | --- | --- | --- |
| **Buddy** | Knight | Sword slash | Starts as the active hero. Uses the Ninja Adventure Knight sheet with four-direction Idle / Walk frames and a directional sword swing. |
| **Baerus Maxus** | Grizzly Bear Mage | Firebolt | Custom pixel-art sheet with a green hood and oak-branch staff. Walks more slowly and casts a firebolt in the facing direction. |
| **Dracizard** ("Drac") | Dragon Ranger | Claw slash | Front-line fighter. Custom 128 × 128 sheet with four-direction Idle / Walk frames. Speed 6 matches Buddy and is brisker than Baerus Maxus. |

New heroes are added as `CharacterData` resources under `knight/resources/characters/`. Each resource stores the display name, class, attack type, 1–10 stats, and sprite frames.

## Repository map

| Path | Role |
| --- | --- |
| [`README.md`](README.md) | Overview of the Night Knight School vision and current status |
| [`PROJECT_GUIDE.md`](PROJECT_GUIDE.md) | Developer guide: Quad prototype, character pipeline, leftovers, and next milestones |
| [`knight/`](knight/) | Active Godot project |
| [`tools/`](tools/) | Python script that draws the Quad building sprites |
| [`knights/`](knights/) | Older leftover Godot project from the initial commit |
| [`LICENSE`](LICENSE) | MIT license for this repository |

Quad tiles, Buddy, slime, sword, slash, flame, and firebolt art come from the CC0 Ninja Adventure pack by Pixel-boy and AAA. Credits live in [`knight/assets/ninja_adventure/ATTRIBUTION.txt`](knight/assets/ninja_adventure/ATTRIBUTION.txt). Music, sound effects, and fonts come from the Brackeys tutorial pack; see [`knight/assets/LICENSE & CREDITS.txt`](knight/assets/LICENSE%20&%20CREDITS.txt). Baerus Maxus, Dracizard, the training dummy, and the Quad buildings are project-specific prototype art.
