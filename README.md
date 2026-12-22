# Night Knight School

**Night Knight School** is a fun, creative father-and-son 2D game project. Adam and his son are building a classic original *Legend of Zelda*-style **top-down action-adventure / RPG**: students learn at school by day, then venture out at night to put those lessons to work.

The tone is approachable, adventurous, and encouraging. This is a family game they are designing and making together.

## What we are building

- **Perspective and genre:** Top-down 2D action-adventure / RPG, in the spirit of the original *Legend of Zelda*. The player looks down on the world, walks in four directions, explores rooms and outdoor areas, talks to people, and fights monsters.
- **Playable characters:** **Buddy the Knight** is the initial placeholder playable character. Adam and his son are designing and building additional playable characters across adventurer archetypes, including knights, mages, and other adventurers.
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

## Current status

The active Godot 4.7 project lives in [`knight/`](knight/). Open `knight/project.godot`.

Right now, `knight/` is still an early **side-scrolling platformer prototype** started from the Brackeys Godot tutorial. It includes a Knight, Buddy the Orc, coins, a slime, a killzone, a score label, and music. The top-down overhead gameplay, school / daytime system, potions, and XP-cap progression are still ahead.

The repository also contains [`knights/`](knights/), an older leftover copy from the initial commit. Treat `knight/` as the project to open and change.

We are transitioning this starter prototype toward the top-down Night Knight School described above. For the practical roadmap, folder notes, and next milestones, see [`PROJECT_GUIDE.md`](PROJECT_GUIDE.md).

## How to run the current prototype

1. Open Godot 4.7 (the project declares feature compatibility `4.7`).
2. Import or open `knight/project.godot`.
3. Press **F5** to run the main scene, `res://scenes/game.tscn`.

The current prototype is a side-scrolling starter: move with the arrow keys and jump with Space. That movement is temporary scaffolding from the tutorial. The long-term game uses top-down controls.

## Repository map

| Path | Role |
| --- | --- |
| [`README.md`](README.md) | Overview of the Night Knight School vision and current status |
| [`PROJECT_GUIDE.md`](PROJECT_GUIDE.md) | Creator / developer guide: where we are today, where we are going, and small next milestones |
| [`knight/`](knight/) | Active Godot project |
| [`knights/`](knights/) | Older leftover Godot project from the initial commit |
| [`LICENSE`](LICENSE) | MIT license for this repository |

Asset credits for the current tutorial pack live in [`knight/assets/LICENSE & CREDITS.txt`](knight/assets/LICENSE%20&%20CREDITS.txt).
