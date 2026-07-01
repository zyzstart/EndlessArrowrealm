# Risks

| Risk | Impact | Mitigation |
| --- | --- | --- |
| 2D assumptions leak into future code | High | Review new code for `*2D` nodes and reject them unless UI-only. |
| Home-defense scope grows too early | High | Finish one-lane home health, lane waves, and final boss before adding many buildings. |
| Co-op complexity arrives before single-player loop works | High | Prototype single-player first, then add player slots and altar scaling. |
| Skill design drifts into active mana spells | Medium | Keep MVP upgrades passive and basic-attack focused. |
| Economy inflation from gold/wood/meta rewards | Medium | Use source/sink tables and track earn/spend rates per minute. |
| Building interactions remain too placeholder-like | Medium | Replace box placeholders with selected asset packs and add clearer feedback after the loop is stable. |
| Combat feels flat in 3D | Medium | Schedule a feel pass for camera, aiming, hit feedback, enemy readability, and movement. |
| Too much logic bypasses Godot systems | Medium | Review each feature against the engine-first rule before implementation. |
| No local Godot CLI in PATH | Low | Verify by opening the project in the Godot editor; add CLI validation later if desired. |
