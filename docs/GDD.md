# Endless Arrowrealm GDD

## Vision

Endless Arrowrealm is a Godot 3D home-defense roguelite inspired by the project PRD. The long-term idea supports up to four players, but the current production target is single-player first: one monster lane, one active altar, one central home/castle, and passive basic-attack builds.

Primary reference: `docs/references/弓手大作战游戏内容PRD`.

## Core Loop

1. Start a run in a square 3D arena.
2. Players spawn near the central home/castle.
3. The active altar at the end of the lane generates enemy waves that march toward the home.
4. Players fight, kite, collect XP/gold/wood, and defend the home.
5. Home buildings provide interactions: skill roll, elite summon, equipment upgrade/shop, repair, pet switching, and save/meta progression.
6. Players level up and choose passive basic-attack upgrades.
7. Final boss wave attacks; defeating it ends the run and saves rewards.
8. If the home/castle is destroyed, the run fails.

## PRD Pillars

- 3D home-defense roguelite, not a flat 2D arena game.
- Up to four-player online co-op is a future target, not the current milestone.
- The current map uses one active altar and one road into the home.
- Four-corner altar scaling is postponed until the single-player loop works.
- The central home/castle has health and must be protected.
- Economy includes gold, wood, XP, equipment, home upgrades, repair workers, pets, and talent/save progression.
- Skill design should support passive basic-attack build schools such as multishot, crit, on-hit poison/bonus damage, summon-on-attack, and counter-damage.
- There is no mana/blue-bar skill model in the current design.

## MVP Player

- Moves with `CharacterBody3D` on the XZ ground plane.
- Initial player tuning lives in `resources/players/base_archer.tres`, keeping base character stats consistent while future character models can vary visually.
- Aims using a `Marker3D` weapon pivot and camera raycast-to-ground aiming.
- Fires an arrow `PackedScene` from a `Timer`.
- Tracks health, level, experience, and upgrades.
- Emits signals for UI and run-state changes.

## MVP Enemies

- Basic Training Wisp placeholder.
- Lane Runner: low-health fast pressure that punishes slow target switching.
- Lane Guard: slower high-health pressure that rewards sustained DPS and on-hit scaling.
- Uses `CharacterBody3D`.
- Tracks the player in 3D and deals contact damage through an `Area3D`.
- Drops an experience orb on death.

## MVP Map

- Square 3D arena.
- Center home/castle placeholder mesh with initial durability from `resources/home/base_home.tres`.
- One active altar and one lane into the home for the first playable version.
- The current stage definition lives in `resources/stages/single_lane_mvp.tres` and explicitly keeps one active lane with multiplayer disabled for MVP.
- Placeholder materials distinguish the home, lane, altar, buildings, camps, enemies, and pickups until selected KayKit assets are imported.
- Current enemy spawning uses `WaveData` resources and the single lane spawn point.
- Main wave enemies follow `Marker3D` waypoints under `World/SpawnLane/Waypoints` before reaching the home gate, while wild camp enemies still target the player directly.
- The current run has two mixed normal waves and one boss wave; clearing the boss wave wins the run.

## MVP Weapons And Upgrades

- Base archer data defines initial move speed, max health, starting level, XP curve, and base crit multiplier.
- Wayfarer's Bow is the first weapon.
- Data lives in `resources/weapons/basic_bow.tres`.
- Upgrade hooks support damage, fire rate, movement speed, max health, projectile speed, multishot, crit chance, crit damage, on-hit damage, poison damage over time, summon-on-attack chance, and counter damage.
- Skill rolls filter upgrades by `UpgradeData.min_level`, so advanced passive schools unlock as the player levels.
- Skills are passive upgrades that enhance basic attacks. No mana cost, cast bar, or blue resource is planned for MVP.

## Planned Economy And Buildings

- Gold building: roll three learnable skills and buy escalating attribute upgrades.
- Elite building: actively summon staged elite monsters for wood, XP, and gold rewards.
- Equipment building: spend wood to upgrade equipment slots; equipment is not bought directly with gold.
- Home building: save interaction, home durability upgrades, home skills, repair workers, pet switching, and meta/talent points.
- Wild monster paths: non-home/non-altar zones provide timed optional farming points for wood and XP.

Current implementation:

- Home/castle starting durability lives in `resources/home/base_home.tres`.
- Building entry definitions live in `resources/buildings/*.tres` and are applied by reusable `Area3D` `BuildingInteractable` nodes in the main scene.
- Economy escalation rules live in `resources/economy/mvp_economy.tres`, while building resources keep each building's starting cost.
- Gold building: spends escalating gold to roll three passive basic-attack upgrades, then alternates into escalating `StatPurchaseData` basic stat purchases.
- Elite building: spends escalating gold to summon early/mid/late elite tiers with higher risk and rewards.
- Equipment building: spends escalating wood to forge six `EquipmentData` resource slots in order: weapon, armor, helmet, shoes, accessory, and pet bond. Each slot currently has three ranks.
- Repair building: spends escalating gold to hire a repair worker after a wave is clear. The worker repairs home health over time and can be killed by monsters.
- Home upgrade building: spends escalating wood to increase home/castle max durability.
- Home skill: Guardian Ward is configured in `resources/home_skills/guardian_ward.tres` and spends escalating gold to add temporary home shield before pressure spikes.
- Save interaction: the home building can show saved wins, stored gold/wood, talent points, and trained talent ranks.
- Wild camps: after the player reaches level 2, fixed camps beside the lane periodically spawn optional wild monsters that chase the player and reward extra wood/XP.
- Starter pet: follows the player and fires support shots at nearby enemies.
- Pet building: spends escalating wood to upgrade the starter pet; the pet evolves at level 3 with better range and projectile speed.
- Victory save: defeating the boss stores run gold, wood, win count, and talent points in `user://savegame.cfg`.
- Talent training: the home area has a training building that spends talent points on a rotating set of `TalentData` meta talent resources. Current branches are attack, health, gold income, armor, attack speed, and pet damage.
- Player revive: in single-player, player death starts a revive timer instead of ending the run. The timer grows with player level, while the home can still be attacked.

Home skill prototype:

- Guardian Ward adds shield to the home before health takes damage.
- Shield stacks up to a cap and is shown in the run UI while active.
- Current cost starts at 10 gold and rises by 5 after each use.

Skill unlock prototype:

- Level 1: core damage, fire rate, movement, and health choices.
- Level 2: projectile speed, poison/on-hit damage, poison damage over time, and counter damage.
- Level 3: multishot, crit chance, and crit damage.
- Level 4: summon-on-attack.

Talent branch prototype:

- Talent definitions live in `resources/talents/*.tres` and preserve the existing save keys such as `attack_talent_rank`.
- Attack: adds starting bow damage.
- Health: adds starting max health.
- Gold income: adds passive gold per second.
- Armor: reduces incoming hit damage.
- Attack speed: shortens bow cooldown.
- Pet damage: adds support pet projectile damage and persists after pet switching.

Talent cost and cap prototype:

- Attack, health, and pet damage cap at rank 5.
- Gold income, armor, and attack speed cap at rank 4.
- Attack, health, and pet damage start at 1 talent point; economy/defense/cadence branches start at 2.
- Every rank increases the next cost by 1 talent point.

Passive skill school prototype:

- Basic attack: damage, attack speed, projectile speed, and multishot.
- Crit: crit chance and crit damage.
- Poison/on-hit: direct bonus damage on projectile hit and poison damage over time from basic attacks.
- Summon: chance for basic attacks to create a temporary Spirit Sentinel that attacks nearby enemies. Spirit Sentinel tuning lives in `resources/summons/spirit_sentinel.tres`.
- Counter: enemies that hit the player take return damage.
- Upgrade resources use `UpgradeData.school`, and the upgrade panel shows each option's school label.

Summon prototype:

- Spirit Sentinel is configured as `SummonData`.
- It inherits a damage multiplier from the owner's bow damage, then uses its own range, cooldown, projectile speed, projectile lifetime, and duration.
- The summon remains a `Node3D` scene with `Timer` nodes for attack cadence and lifetime.

Gold building stat purchase prototype:

- Stat purchase definitions live in `resources/stat_purchases/*.tres`.
- Crit chance.
- Crit damage.
- Gold per second.
- Armor.
- Magic resist.
- Attack speed.
- Projectile speed/range.
- Max health.
- Health regeneration.

Elite summon prototype:

- Hungry Elite: early optional reward check with low-health rush speed.
- Rift Elite: mid-run pressure spike that emits periodic magic pulses resisted by magic resist.
- Oathbreaker Elite: late high-risk reward check with a home-damaging siege aura.

Boss prototype:

- Altar Brute is the current final boss wave.
- It periodically summons Training Wisp minions to add lane pressure while the boss advances.
- The run is won when the boss wave is cleared.

Pet prototype:

- Sprout Wisp follows the player and fires split support shots.
- Stone Cub is available as a slower, heavier support pet that applies a short slow on hit.
- It attacks nearby enemies with support shots.
- Wood upgrades increase damage and attack cadence.
- Level 3 evolves the pet, increasing range and projectile speed.
- Pet building alternates between upgrading the current pet and switching to the next pet.

Equipment prototype:

- Equipment definitions live in `resources/equipment/*.tres`.
- Weapon: adds bow damage.
- Armor: adds armor.
- Helmet: adds max health.
- Shoes: adds move speed.
- Accessory: adds crit chance.
- Pet bond: adds pet projectile damage.

Wild farming prototype:

- West and east camp markers sit away from the main lane.
- Wild Foragers spawn over time once the player has enough level pressure relief.
- Wild enemies target the player and do not count toward main wave clear state.

Stage data prototype:

- Single Lane MVP: one active lane, single-player only, 60 enemy cap, 1 victory talent point.
- Player revive starts at 4 seconds, gains 1.5 seconds per level, and caps at 18 seconds.
- Wild camps unlock at player level 2, cap at 4 wild enemies, and try to spawn every 9 seconds.

Home data prototype:

- Base Home: `resources/home/base_home.tres`, starts at 180 max health.
- Home remains a `StaticBody3D` with collision and health/shield signals; only tuning lives in data.

Economy data prototype:

- MVP Economy: `resources/economy/mvp_economy.tres`.
- Skill roll cost rises by 4 gold per roll.
- Stat purchase starts at 10 gold and rises by 5 per purchase.
- Repair worker hire cost rises by 3 gold per hire.
- Home durability upgrade cost rises by 8 wood and adds 35 max health.
- Equipment, pet, and elite summon costs rise by 5, 5, and 8 respectively.

Building data prototype:

- Skill roll building: `skill_roll_building.tres`, starts at 8 gold.
- Elite summon building: `elite_summon_building.tres`, starts at 12 gold.
- Equipment building: `equipment_building.tres`, starts at 8 wood.
- Repair building: `repair_building.tres`, starts at 6 gold.
- Home upgrade building: `home_upgrade_building.tres`, starts at 10 wood.
- Talent building: `talent_building.tres`, uses saved talent points instead of run gold/wood.
- Pet building: `pet_building.tres`, starts at 6 wood.

Home skill data prototype:

- Guardian Ward: starts at 10 gold, rises by 5 gold per use, adds 45 temporary shield, and caps stacked shield at 120.

Repair worker data prototype:

- Basic Repair Worker: configured in `resources/repair_workers/basic_repair_worker.tres`.
- Repairs 8 home health every 1 second for 10 seconds.
- Has 1 health, preserving the PRD rule that repairs are valuable but easy to interrupt if the next wave is mishandled.

## MVP UI

- Health bar.
- Home health and temporary shield display.
- Experience bar.
- Level label.
- Run timer.
- Upgrade selection panel.
- Building interaction panel for gold skill roll/stat buys, elite summons, equipment forging, repairs, home upgrades, talent training, and pet actions.
- Death panel with restart.
- Victory panel shows saved rewards and accumulated meta totals.

## Content Direction

Keep early content small. First make the single-player one-lane home-defense loop fun, then add wave data, buildings, elite summons, equipment, pets, and only later multiplayer/four-altar scaling.
