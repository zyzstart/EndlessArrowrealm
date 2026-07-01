# Decisions

## 2026-06-29: Use Godot

Decision: Build Endless Arrowrealm in Godot.

Reason: Godot's scene system, resources, signals, physics areas, UI nodes, and 3D workflow fit a small single-player-first roguelite prototype.

## 2026-06-29: Engine-First Development

Decision: Prioritize Godot-native features over custom framework code.

Rules:

- Use scenes for reusable gameplay objects.
- Use `CharacterBody3D` for moving players and monsters.
- Use `Area3D` for arrows, pickups, damage zones, triggers, and interactables.
- Use `Timer` nodes for repeated gameplay timing.
- Use `Resource` files for weapons, enemies, upgrades, waves, buildings, equipment, pets, and skills.
- Use `Control` nodes for UI.
- Use signals for communication between gameplay and UI.
- Use Godot navigation/paths for altar-to-home movement once wave routing replaces the current placeholder spawn logic.

## 2026-06-30: Align Project With PRD As 3D Home-Defense Roguelite

Decision: Treat `docs/references/弓手大作战游戏内容PRD` as the primary product reference.

Implications:

- The game is 3D, not 2D.
- The main objective is defending the central home/castle.
- Four corner altars are the intended monster spawn camps.
- Player count should affect altar activation.
- Economy must eventually include gold, wood, XP, buildings, equipment upgrades, pets, repair workers, and talent/save progression.

## 2026-07-01: Player Start Tuning Uses Resources

Decision: Initial player movement, health, level, XP curve, and base crit multiplier live in `PlayerData`.

Implications:

- Future character model swaps should not imply different starting stats unless a new `PlayerData` resource is explicitly selected.
- Level progression tuning can be changed in data without editing the player upgrade logic.
- The player scene remains responsible for `CharacterBody3D` movement, aiming, timers, and signals.

## 2026-06-30: Single-Player One-Lane First

Decision: Build the first playable version as single-player with one active monster lane.

Implications:

- Ignore multiplayer implementation until the single-player loop works.
- Use one active altar/spawn point and one road into the home.
- Route main wave monsters through `Marker3D` waypoints on the lane before they attack the home.
- Treat four-player/four-altar scaling as a later milestone.
- Enemies target the home/castle by default.

## 2026-07-01: Home Durability Uses Resources

Decision: Home/castle starting durability lives in `HomeData`.

Implications:

- The home scene keeps `StaticBody3D` collision, damage intake, shield, repair, upgrade, and destroyed signals.
- Base durability tuning can change without editing `Home.gd`.
- Home upgrade values remain in economy data because they are an in-run wood sink.

## 2026-07-01: Stage Tuning Uses Resources

Decision: MVP run-level tuning lives in `StageData`.

Implications:

- `single_lane_mvp.tres` records one active lane and disabled multiplayer for the current milestone.
- Enemy cap, revive timing, victory talent rewards, and wild-camp cadence are editable without changing `Game.gd`.
- Future multi-altar stages should be added as separate stage resources rather than mutating the MVP baseline.

## 2026-07-01: Economy Escalation Uses Resources

Decision: Run economy escalation values live in `EconomyData`.

Implications:

- Building resources define starting costs; economy resources define how costs rise during a run.
- Gold and wood sinks can be tuned as a curve without editing action logic.
- Home durability gain per upgrade is part of economy tuning because it directly trades wood for survival.

## 2026-06-30: Skills Are Passive Basic-Attack Enhancements

Decision: The current skill model has no mana/blue bar and no active cast economy.

Implications:

- Skills should enhance basic attacks or passive stats.
- First build schools are multishot, crit, on-hit damage/poison, summon-on-attack, and counter-damage.
- UI should present upgrades as passive choices, not spells.

## 2026-07-01: Summon Skill Tuning Uses Resources

Decision: Summoned ally tuning lives in `SummonData`.

Implications:

- Summon-on-attack remains a passive basic-attack enhancement, not an active spell.
- The Spirit Sentinel scene keeps Godot timers and projectile instancing, while range, cadence, lifetime, projectile speed, and owner damage scaling live in data.
- Future summon variants should be added as new resources/scenes rather than branching many constants in `Player.gd`.

## 2026-07-01: Building Entries Use Resources

Decision: Home-area building entry types, labels, and starting costs live in `BuildingData` `.tres` resources.

Implications:

- `Area3D` building nodes keep collision, position, and visual wrappers.
- `Game.gd` owns run-time action rules and escalating costs.
- Initial building tuning can be changed through resource files instead of scene/script literals.

## 2026-07-01: Home Skills Use Resources

Decision: Home skill tuning starts in `HomeSkillData` resources.

Implications:

- Guardian Ward's starting cost, cost step, shield amount, and shield cap are editable data.
- Future home skills should add resources first, then minimal behavior hooks in `Game.gd` or a dedicated home-skill handler.

## 2026-07-01: Repair Worker Tuning Uses Resources

Decision: Repair worker timing, repair amount, and fragile health are configured through `RepairWorkerData`.

Implications:

- The repair worker scene keeps its `StaticBody3D`, timers, and interruption behavior.
- Tuning the repair window no longer requires script changes.
- MVP repair workers should remain easy to kill until playtests prove the lane pressure is too harsh.

## 2026-06-29: MVP Before Content Expansion

Decision: Prove the run loop before expanding content.

Reason: Home-defense roguelites can grow in every direction. The first milestone should validate 3D movement, aiming, combat feedback, home-defense pressure, progression rhythm, and restart flow.
