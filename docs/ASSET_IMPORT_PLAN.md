# Asset Import Plan

This plan maps the current Godot placeholder scenes to the itch asset packs selected in `docs/ASSET_RESEARCH.md`.

## Import Rules

- Import a small sample first: one character, one enemy, one home prop, one altar, one lane/ground tile, and one projectile.
- Prefer `.glb` or `.gltf` when available, then `.fbx`.
- Keep downloaded packs under `assets/source/` and imported/curated Godot-ready files under `assets/3d/`.
- Keep gameplay scripts on the existing scenes. Replace or add child visual nodes instead of rewriting gameplay logic.
- Preserve collision nodes already in the scenes until imported mesh scale is verified.
- Every imported visual scene should have a stable wrapper scene in `scenes/visuals/`.

## Current Wrapper Status

The first wrapper scene layer now exists under `scenes/visuals/` and is referenced by the current gameplay scenes. These scenes intentionally use placeholder meshes until the KayKit source packs are imported. When real assets arrive, replace the mesh/model children inside the wrapper scene and keep the wrapper path stable so gameplay scenes and validators do not churn.

## First Import Batch

| Current placeholder | Target scene/path | Recommended pack | Candidate asset role | Notes |
| --- | --- | --- | --- | --- |
| Player capsule and bow | `scenes/visuals/player_archer.tscn` | KayKit Adventurers | Archer/adventurer with bow | Add as child visual under `scenes/player/Player.tscn`; keep `WeaponPivot`. |
| Training Wisp / Lane Runner / Lane Guard | `scenes/visuals/enemy_skeleton_basic.tscn` | KayKit Skeletons | Small melee skeletons | Use material tint or mesh variants per role. |
| Altar Brute boss | `scenes/visuals/enemy_skeleton_boss.tscn` | KayKit Skeletons | Large skeleton/golem/boss-like variant | Scale visually only; keep `EnemyData` stats in `.tres`. |
| HomeCastle box | `scenes/visuals/home_castle.tscn` | KayKit Medieval Hexagon | Castle/tower/keep prop | Replace `Body` mesh under `World/HomeCastle`. |
| ActiveAltar cylinder | `scenes/visuals/altar_spawner.tscn` | KayKit Dungeon Remastered | Altar/rune/chest/dungeon prop | Keep `SpawnPoint` separate for lane logic. |
| LaneGuide box | `scenes/visuals/lane_road.tscn` | KayKit Medieval Hexagon | Road/ground tiles | Maintain single-lane readability from camera view. |
| Gold building box | `scenes/visuals/home_building_gold.tscn` | KayKit Medieval Hexagon + Dungeon Remastered | Market/shop prop | Use a readable economy silhouette. |
| Elite building box | `scenes/visuals/home_building_elite.tscn` | KayKit Dungeon Remastered | Shrine/altar prop | Should read as dangerous optional challenge. |
| Equipment building box | `scenes/visuals/home_building_equipment.tscn` | KayKit Medieval Hexagon + Dungeon Remastered | Blacksmith/workshop prop | Wood upgrade sink. |
| Repair building box | `scenes/visuals/home_building_repair.tscn` | KayKit Medieval Hexagon | Workshop/worker hut prop | Supports repair worker hiring. |
| Home upgrade building box | `scenes/visuals/home_building_home_upgrade.tscn` | KayKit Medieval Hexagon | Castle/workbench prop | Home durability and ward interaction. |
| Talent building box | `scenes/visuals/home_building_talent.tscn` | KayKit Dungeon Remastered | Shrine/training prop | Meta talent interaction. |
| Pet building box | `scenes/visuals/home_building_pet.tscn` | KayKit Medieval Hexagon | Kennel/stable prop | Pet upgrade and switching. |
| Wild camp cylinders | `scenes/visuals/wild_camp.tscn` | KayKit Dungeon Remastered | Camp/rocks/chest/bones | Place under `World/WildCamps/*Camp`. |
| Arrow box | `scenes/visuals/arrow_projectile.tscn` | KayKit Adventurers or Dungeon Remastered | Arrow/bolt prop | Keep `Area3D` collision in `scenes/projectiles/Arrow.tscn`. |
| Experience orb sphere | `scenes/visuals/xp_pickup.tscn` | Dungeon Remastered or custom material | Gem/orb pickup | Must remain readable against grass and lane. |

## Scene Replacement Checklist

1. Import the pack into `assets/source/<pack-name>/`.
2. Create or copy a curated mesh scene under `assets/3d/<pack-name>/`.
3. Create a wrapper under `scenes/visuals/`.
4. Add the wrapper as a child of the current gameplay scene or placeholder node.
5. Verify scale: player height near 1.6 Godot units; enemies roughly 0.9-1.4; boss visibly larger.
6. Verify orientation: visual forward should match gameplay forward where attacks use `-basis.z`.
7. Verify materials render in the main scene camera.
8. Keep existing collision shapes unless and until imported scale is playtested.

## Acceptance Criteria

- The project still passes `node tools/validate_project.js`.
- The main scene remains single-lane with one active altar.
- Gameplay scripts remain attached to existing gameplay wrapper scenes.
- Visual wrapper scenes exist for player, basic enemy, boss enemy, home/castle, altar, lane road, home buildings, wild camps, projectiles, and pickups before real KayKit meshes are imported.
- The player, enemy, home, altar, lane, buildings, projectile, and pickup are visually distinguishable without relying only on UI labels.
- Licenses for imported packs are recorded in this file or a future `docs/ASSET_LICENSES.md`.
