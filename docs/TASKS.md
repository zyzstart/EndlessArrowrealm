# Tasks

## 3D Direction Realignment

| Status | Priority | Task | Acceptance |
| --- | --- | --- | --- |
| Done | P0 | Copy PRD into project | `docs/references/弓手大作战游戏内容PRD` exists and is treated as primary design input. |
| Done | P0 | Update project identity | README and GDD describe a Godot 3D home-defense roguelite. |
| Done | P0 | Convert project physics layers | `project.godot` uses `3d_physics` layer names. |
| Done | P0 | Convert player scene | Player uses `CharacterBody3D`, 3D collision, and ground-plane aiming. |
| Done | P2 | Move player start tuning to resources | Base archer movement, health, level, XP curve, and base crit multiplier are defined in `PlayerData`. |
| Done | P0 | Convert enemy scene | Enemy uses `CharacterBody3D` and `Area3D` contact damage. |
| Done | P0 | Convert projectile/pickup scenes | Arrow and experience orb use `Area3D`. |
| Done | P0 | Add 3D map placeholders | Main scene includes ground, central home/castle, one active altar, one lane, camera, and light. |
| Done | P1 | Add readable placeholder materials | Ground, lane, home, altar, buildings, camps, enemies, and pickups use distinct materials before final assets. |
| Done | P1 | Add asset import plan | `docs/ASSET_IMPORT_PLAN.md` maps current placeholders to KayKit packs, wrapper scenes, and import acceptance checks. |
| Done | P1 | Add visual wrapper scenes | `scenes/visuals/` contains stable Godot 3D wrapper paths for the first KayKit import batch. |
| Done | P1 | Hook visual wrappers into gameplay scenes | Player, enemy, projectile, pickup, home, lane, altar, buildings, and wild camps reference visual wrapper scenes while keeping gameplay collision/scripts intact. |
| Done | P1 | Update design Skill | Skill references 3D Godot, PRD pillars, altar/home economy, and resource schemas. |
| Done | P1 | Add static project validator | `node tools/validate_project.js` checks resource references, main scene, passive skill data, and key MVP constraints. |
| Todo | P0 | Run inside Godot editor | Confirm project imports and main scene runs on local Godot install. |

## Single-Lane Home-Defense MVP

| Status | Priority | Task | Acceptance |
| --- | --- | --- | --- |
| Done | P0 | Add home health system | Home has health, UI feedback, damage intake, and failure state. |
| Done | P2 | Move home durability to resources | Base home/castle max health is defined in `HomeData` and referenced by the main scene. |
| Done | P0 | Add single-lane spawn point | Enemies spawn from the active lane marker instead of radial placeholder spawning. |
| Done | P0 | Add altar-to-home movement | Enemies target the home by default, with player aggro as a later rule. |
| Done | P1 | Add lane waypoint routing | Main wave enemies follow `SpawnLane/Waypoints` before reaching the home gate. |
| Done | P2 | Move stage tuning to resources | Single-player one-lane run caps, revive timing, victory rewards, and wild-camp cadence are defined in `StageData`. |
| Done | P0 | Add wave timeline | Wave data controls spawn groups, timing, and final boss. |
| Done | P0 | Add boss win condition | Clearing the final boss wave pauses the run and shows a victory result. |
| Done | P1 | Add repair interaction | Player can spend escalating gold near the repair building to hire an interruptible repair worker. |
| Done | P1 | Add passive basic-attack upgrades | Upgrade pool includes multishot, crit chance, on-hit damage, and summon-on-attack chance. |
| Done | P2 | Add crit damage passive | Crit school includes both crit chance and crit damage upgrade resources. |
| Done | P2 | Add poison DOT passive | Poison school includes a basic-attack poison damage-over-time upgrade. |
| Done | P2 | Add summon-on-attack creature | Spirit Call now summons a temporary Spirit Sentinel ally instead of only firing an extra projectile. |
| Done | P2 | Move summon tuning to resources | Spirit Sentinel damage scaling, range, cadence, projectile timing, and duration are defined in `SummonData`. |
| Done | P2 | Add skill school labels | Upgrade resources carry `school` metadata and the upgrade panel displays each passive school. |
| Done | P1 | Add level-gated skill unlocks | Passive upgrade rolls filter by player level using `UpgradeData.min_level`. |
| Done | P2 | Add player revive timer | Solo player death starts a level-scaling revive timer while the home remains vulnerable. |

## Economy And Build Systems

| Status | Priority | Task | Acceptance |
| --- | --- | --- | --- |
| Done | P0 | Add gold and wood wallets | UI and run state track gold/wood separately from XP. |
| Done | P2 | Move economy escalation to resources | Cost steps for skill rolls, stat buys, repairs, home upgrades, equipment, pets, and elite summons are defined in `EconomyData`. |
| Done | P0 | Add gold building | Player can spend escalating gold to roll passive basic-attack skills. |
| Done | P1 | Add elite summon building | Player can spend escalating gold to summon an optional elite placeholder. |
| Done | P1 | Add equipment building | Player can spend escalating wood to forge weapon, armor, helmet, shoes, accessory, and pet bond slots up to rank 3. |
| Done | P2 | Move equipment to resources | Six equipment slots are defined as `EquipmentData` `.tres` resources instead of hardcoded dictionaries. |
| Done | P1 | Add pet hooks | Starter pet exists as a Godot scene/resource, follows the player, and fires support shots. |
| Done | P1 | Add pet progression | Starter pet can be upgraded with wood and evolves at level 3. |
| Done | P2 | Add pet roster | Pet building can switch between Sprout Wisp and Stone Cub, each with distinct growth values. |
| Done | P3 | Add more pet identities | Sprout Wisp fires split shots; Stone Cub fires slower heavy shots that apply slow. |
| Done | P1 | Add stat purchase branch | Gold building alternates between skill roll and escalating basic stat purchases from the PRD list. |
| Done | P2 | Move stat purchases to resources | Gold building stat purchases are defined as `StatPurchaseData` `.tres` resources instead of hardcoded dictionaries. |
| Done | P2 | Move building entry data to resources | Seven home-area building entries are defined as `BuildingData` `.tres` resources and referenced by `Area3D` interactable nodes. |
| Done | P2 | Add magic resist pressure | Magic resist can be bought from the gold stat sequence and reduces Rift Elite arcane pulse damage. |
| Done | P1 | Add interruptible repair worker | Repair building hires a worker after waves; the worker repairs over time and can be killed by monsters. |
| Done | P2 | Move repair worker tuning to resources | Repair amount, interval, lifetime, and fragile health are defined in `RepairWorkerData`. |
| Done | P2 | Add wild farming points | Side camp markers spawn optional Wild Foragers after player level 2; rewards are separate from main wave clear. |
| Done | P2 | Add home durability upgrade | Home upgrade building spends wood to raise castle max health and current health. |
| Done | P2 | Add home shield skill | Home upgrade building can spend gold on Guardian Ward shield, and UI shows active shield value. |
| Done | P2 | Move home skill data to resources | Guardian Ward is defined as a `HomeSkillData` `.tres` resource and applied by `Game.gd`. |
| Done | P2 | Add save/progression interaction | Home building can show saved wins, stored gold/wood, talent points, and trained talent ranks. |
| Done | P2 | Add counter-damage skill school | Thornmail Stance adds passive return damage when enemies hit the player. |
| Done | P2 | Add building interaction panel | Pressing interact opens a reusable Control panel with building-specific actions instead of immediately firing every action. |

## Wave Content

| Status | Priority | Task | Acceptance |
| --- | --- | --- | --- |
| Done | P0 | Add first wave resources | `resources/waves/` contains two normal waves and one boss wave. |
| Done | P2 | Add mixed enemy wave pools | Normal waves rotate Training Wisp, Lane Runner, and Lane Guard enemy roles. |
| Done | P0 | Add boss enemy data | `resources/enemies/lane_boss.tres` exists and has higher home pressure rewards. |
| Done | P1 | Add boss ability | Altar Brute periodically summons Training Wisp minions during the boss wave. |
| Done | P1 | Add elite summon waves | Elite summon building triggers early/mid/late elite tiers with escalating cost and rewards. |
| Done | P2 | Add elite abilities | Elite tiers gain rush, rally, and siege-aura mechanics beyond raw stats. |
| Done | P1 | Add final reward/save stub | Victory records gold, wood, win count, and talent points to `user://savegame.cfg`. |
| Done | P1 | Add talent spending | Talent points can be spent at a home building on attack rank, and the bonus applies at run start. |
| Done | P2 | Expand talent tree | Talent training now rotates through attack, health, gold income, armor, attack speed, and pet damage branches. |
| Done | P3 | Tune talent costs and caps | Talent branches now have caps, base costs, and per-rank cost growth. |
| Done | P2 | Move talents to resources | Six meta talent branches are defined as `TalentData` `.tres` resources while preserving save rank keys. |

## Working Rules

- Every gameplay object should be a reusable 3D scene.
- Prefer exported variables and `.tres` resources for tunable data.
- Prefer signals for game events.
- Keep main scene orchestration focused on run flow.
- Update this task list after each implementation pass.
