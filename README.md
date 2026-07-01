# Endless Arrowrealm

Endless Arrowrealm is a Godot 3D single-player-first home-defense roguelite prototype. The current design reference is `docs/references/弓手大作战游戏内容PRD`.

## Current Direction

- Engine: Godot 4.x
- Format: 3D single-player-first home-defense roguelite
- Core map: square arena with the player home/castle in the center
- Current enemy source: one active altar and one lane into the home
- Later scale target: four corner altars for multiplayer/four-player expansion
- Lose condition: the home/castle is destroyed
- Win condition: defeat the final boss wave and save rewards

## Current Phase

Phase: single-player one-lane MVP implementation.

Primary goal: validate the 3D one-lane run loop with passive basic-attack builds, home buildings, gold/wood economy, equipment, pets, talents, and boss victory before expanding multiplayer.

## How To Run

1. Open this folder in Godot.
2. Run the project with F5.
3. Move with WASD or arrow keys.
4. Aim with the mouse. The bow fires automatically.

## Validation

Run the static project validator before opening in Godot:

```powershell
node tools\validate_project.js
```

This checks the main scene, `res://` references, duplicate `class_name` declarations, key single-lane MVP nodes, passive skill data, and asset-research notes. It does not replace a Godot editor playtest.

## Project Management

- Game design: `docs/GDD.md`
- Roadmap: `docs/ROADMAP.md`
- Task board: `docs/TASKS.md`
- Decisions: `docs/DECISIONS.md`
- Risks: `docs/RISKS.md`
- PRD reference: `docs/references/弓手大作战游戏内容PRD`

## Engine-First Rule

Prefer Godot scenes, 3D nodes, signals, resources, collision layers, timers, UI controls, animation tools, navigation tools, and exported variables before writing custom framework code.
