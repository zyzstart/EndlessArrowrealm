# Itch 3D Asset Research

## Search Status

Direct itch pages for the primary KayKit candidates were rechecked on 2026-07-01. Itch search/tag pages can still be unreliable from this environment, so use direct pack pages for final import checks.

## Recommended Direction

Use a consistent low-poly fantasy style for the first slice:

- readable top-down/isometric 3D silhouettes
- simple humanoid archer player
- small melee monsters
- modular castle/home pieces
- altar/spawner props
- forest/grass/road ground props
- simple weapon/projectile VFX that can be replaced later

## Candidate Itch Packs To Inspect

| Candidate | Fit | Notes | Link |
| --- | --- | --- |
| KayKit Adventurers | Player archer/adventurer candidates, accessories, bow/arrow gear. | Rechecked 2026-07-01: rigged/animated low-poly characters, `.FBX`/`.GLTF`, Godot listed, CC0. | https://kaylousberg.itch.io/kaykit-adventurers |
| KayKit Skeletons | First lane enemy family and possible early boss/golem. | Rechecked 2026-07-01: rigged/animated low-poly skeletons, `.FBX`/`.GLTF`, Godot listed, CC0. | https://kaylousberg.itch.io/kaykit-skeletons |
| KayKit Dungeon Remastered | Altar props, chests, resource props, dungeon-style decorations. | Rechecked 2026-07-01: 200+ modular low-poly props, `.FBX`/`.GLTF`/`.OBJ`, Godot listed, CC0. | https://kaylousberg.itch.io/kaykit-dungeon-remastered |
| KayKit Medieval Hexagon | Home/castle/village/building direction, roads, nature props. | Rechecked 2026-07-01: low-poly medieval tiles/buildings/props, `.FBX`/`.GLTF`/`.OBJ`, Godot listed, style-compatible with the other KayKit packs. | https://kaylousberg.itch.io/kaykit-medieval-hexagon |
| Quaternius Ultimate Modular Characters | Backup modular character source. | Direct page failed in this environment; inspect manually before use. | https://quaternius.itch.io/ultimate-modular-characters |
| Quaternius Animated Monster Pack | Backup monster source. | Not verified here; inspect manually before use. | https://quaternius.itch.io/animated-monsters |

## Selection Criteria

- Prefer packs with `.glb`, `.gltf`, or `.fbx` files.
- Prefer packs with animations for idle, run, attack, hit, and death.
- Use one creator/style family for the first slice to avoid visual noise.
- Avoid buying VFX-heavy packs before combat feel is stable.
- Import a small sample first and verify scale, orientation, materials, and animation playback in Godot.

## Suggested First Import Batch

1. One archer/adventurer character.
2. One skeleton melee monster.
3. One castle/home prop from Medieval Hexagon.
4. One altar/spawner prop from Dungeon Remastered.
5. One road/ground kit from Medieval Hexagon.
6. One arrow projectile mesh or simple placeholder.

## Current Recommendation

Use the KayKit family first. Adventurers + Skeletons + Dungeon Remastered + Medieval Hexagon share a compatible low-poly style, list Godot-compatible formats, and advertise CC0 licensing on their itch pages.

Implementation mapping lives in `docs/ASSET_IMPORT_PLAN.md`.
