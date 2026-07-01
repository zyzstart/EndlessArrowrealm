# Roadmap

## Milestone 0: Project Setup

Status: Complete.

- Godot project initialized.
- Engine-first architecture documented.
- Project management docs added.
- PRD copied into `docs/references/`.

## Milestone 1: 3D Direction Realignment

Status: In progress.

Acceptance criteria:

- Project docs define the game as a Godot 3D home-defense roguelite.
- Main scene uses 3D nodes.
- Player, enemy, projectile, and pickup MVP scenes use Godot 3D physics nodes.
- Center home/castle, one active altar, and one lane placeholder exist in the main scene.
- Placeholder materials make the lane, home, altar, buildings, camps, enemies, and pickups readable before KayKit asset import.
- `docs/ASSET_IMPORT_PLAN.md` maps the selected itch packs to concrete Godot wrapper scenes.
- `scenes/visuals/` contains stable placeholder wrapper scenes for the first KayKit import batch.
- Gameplay scenes now reference those wrappers, so importing KayKit meshes can happen inside wrapper scenes without rewriting combat, collisions, UI, or wave logic.
- The design Skill references the PRD and Godot 3D implementation patterns.
- `tools/validate_project.js` provides repeatable static checks until editor/playtest validation can run.

## Milestone 2: Single-Lane Home-Defense MVP

Status: In progress.

- Add home/castle health and lose condition.
- Replace radial enemy spawning with one lane spawn point.
- Add enemies that march from the active altar toward the home through lane waypoints.
- Add data-driven waves, final boss wave, and win condition.
- Add interruptible repair workers after waves.
- Add player revive timing that scales with level.

## Milestone 3: Economy MVP

Status: Planned.

- Add gold, wood, and XP as separate resources.
- Add gold building for skill roll and escalating attribute upgrades.
- Add elite summon building with staged elite rewards.
- Add equipment building with wood-based equipment upgrade slots.
- Add home building for save/meta/talent/pet interactions.

Current prototype status: gold skill roll with level-gated passive unlocks, visible passive skill school labels, mixed wave enemy pools, building interaction panel, alternating `StatPurchaseData` gold stat purchases including magic resist, staged elite summons with rush/magic/siege abilities, six-slot wood equipment forging, home durability upgrades, Guardian Ward home shield skill, save/progression status interaction, interruptible repair workers, side-lane wild farming camps, level-scaling player revive, pet roster switching, pet upgrade/evolution, victory reward save stub, boss minion summoning, temporary Spirit Sentinel summon-on-attack, crit chance plus crit damage passives, poison direct-hit plus damage-over-time passives, passive basic-attack/crit/on-hit/summon/counter skill schools, and capped/costed `TalentData` attack/health/gold/armor/attack-speed/pet-damage spending exist; shop UI art polish and richer information hierarchy are still planned.

## Milestone 4: Build And Content Slice

Status: Planned.

- Add passive basic-attack skill schools: multishot, crit, poison/on-hit damage, summon-on-attack, and counter-damage.
- Add early/mid/late elite monster tiers.
- Add equipment slots: weapon, armor, helmet, shoes, accessory, pet bond item.
- Add pet prototype with follow behavior and upgrade/evolution hooks.

Current equipment status: six slots exist as `EquipmentData` resources in a wood-forging sequence, each with three ranks and a different stat hook.

Current pet status: Sprout Wisp fires split support shots, Stone Cub fires slower heavy shots that apply slow, pets upgrade with wood, switch at the pet building, and evolve at level 3.
Current wild camp status: two fixed side camps periodically spawn optional Wild Foragers after player level 2; they reward wood/XP and do not affect main wave clear state.

## Milestone 5: Co-op Foundation

Status: Planned.

- Define authority model and network scope.
- Add player spawn slots for up to four players.
- Activate one altar per active player.
- Sync home health, wave state, rewards, and key interactions.

## Milestone 6: Alpha / Release Prep

Status: Planned.

- Balance pass.
- Performance pass.
- Accessibility pass.
- Export settings.
- Demo packaging checklist.
