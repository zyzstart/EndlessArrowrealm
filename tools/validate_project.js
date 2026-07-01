const fs = require("fs");
const path = require("path");

const root = path.resolve(__dirname, "..");
const projectFile = path.join(root, "project.godot");
const projectExts = new Set([".gd", ".tscn", ".tres", ".godot"]);
const errors = [];
const warnings = [];

function walk(dir, files = []) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    if (entry.name === ".git") continue;
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      walk(full, files);
    } else if (projectExts.has(path.extname(entry.name))) {
      files.push(full);
    }
  }
  return files;
}

function rel(file) {
  return path.relative(root, file).replaceAll(path.sep, "/");
}

function existsRes(resPath) {
  const localPath = resPath.slice("res://".length).replaceAll("/", path.sep);
  return fs.existsSync(path.join(root, localPath));
}

function check(condition, message) {
  if (!condition) errors.push(message);
}

function warn(condition, message) {
  if (!condition) warnings.push(message);
}

function indentWidth(line) {
  const match = line.match(/^[\t ]*/);
  return match ? match[0].replaceAll("\t", "  ").length : 0;
}

function isIgnorableGdLine(line) {
  const trimmed = line.trim();
  return trimmed === "" || trimmed.startsWith("#");
}

function checkGdscriptBlockIndent(file, text) {
  const lines = text.split(/\r?\n/);
  for (let index = 0; index < lines.length; index += 1) {
    const line = lines[index];
    const trimmed = line.trim();
    if (isIgnorableGdLine(line) || !trimmed.endsWith(":")) continue;

    let nextIndex = index + 1;
    while (nextIndex < lines.length && isIgnorableGdLine(lines[nextIndex])) {
      nextIndex += 1;
    }
    if (nextIndex >= lines.length) continue;

    check(
      indentWidth(lines[nextIndex]) > indentWidth(line),
      `${rel(file)}:${index + 1} opens a GDScript block but line ${nextIndex + 1} is not indented`
    );
  }
}

function checkGodotLoadSteps(file, text) {
  if (![".tscn", ".tres"].includes(path.extname(file))) return;
  const headerMatch = text.match(/^\[(gd_scene|gd_resource)\s+[^\]]*load_steps=(\d+)/m);
  if (!headerMatch) return;

  const declared = Number(headerMatch[2]);
  const extCount = (text.match(/^\[ext_resource\s/gm) || []).length;
  const subCount = (text.match(/^\[sub_resource\s/gm) || []).length;
  const expected = extCount + subCount + 1;
  check(
    declared === expected,
    `${rel(file)} declares load_steps=${declared}, expected ${expected} from ${extCount} ext_resource and ${subCount} sub_resource entries`
  );
}

check(fs.existsSync(projectFile), "Missing project.godot");

const files = walk(root);
const textByFile = new Map(files.map((file) => [file, fs.readFileSync(file, "utf8")]));

for (const [file, text] of textByFile) {
  if (path.extname(file) === ".gd") {
    checkGdscriptBlockIndent(file, text);
  }
  checkGodotLoadSteps(file, text);
}

if (fs.existsSync(projectFile)) {
  const projectText = fs.readFileSync(projectFile, "utf8");
  const mainSceneMatch = projectText.match(/run\/main_scene="([^"]+)"/);
  check(Boolean(mainSceneMatch), "project.godot does not define run/main_scene");
  if (mainSceneMatch) check(existsRes(mainSceneMatch[1]), `Main scene does not exist: ${mainSceneMatch[1]}`);
  check(projectText.includes('3d_physics/layer_1="player"'), "Missing player 3D physics layer name");
  check(projectText.includes('3d_physics/layer_2="enemy"'), "Missing enemy 3D physics layer name");
}

for (const [file, text] of textByFile) {
  for (const forbidden of ["CharacterBody2D", "Area2D", "Node2D", "TileMap"]) {
    check(!text.includes(forbidden), `${rel(file)} references forbidden 2D Godot type ${forbidden}`);
  }
  check(!/\bmana\b/i.test(text), `${rel(file)} references mana despite the no-blue-bar design`);
  for (const match of text.matchAll(/res:\/\/[^"')\]\s]+/g)) {
    check(existsRes(match[0]), `${rel(file)} references missing ${match[0]}`);
  }
}

const classNames = new Map();
for (const [file, text] of textByFile) {
  const match = text.match(/^\s*class_name\s+([A-Za-z_][A-Za-z0-9_]*)/m);
  if (!match) continue;
  const name = match[1];
  if (!classNames.has(name)) {
    classNames.set(name, []);
  }
  classNames.get(name).push(rel(file));
}
for (const [name, owners] of classNames) {
  check(owners.length === 1, `Duplicate class_name ${name}: ${owners.join(", ")}`);
}

const mainScene = path.join(root, "scenes", "Main.tscn");
if (fs.existsSync(mainScene)) {
  const mainText = fs.readFileSync(mainScene, "utf8");
  check(mainText.includes('node name="SpawnLane"'), "Main scene missing SpawnLane");
  check(mainText.includes('node name="SpawnPoint"'), "Main scene missing single-lane SpawnPoint");
  check(mainText.includes('node name="Waypoints"'), "Main scene missing SpawnLane Waypoints");
  check(mainText.includes('node name="GateApproach"'), "Main scene missing GateApproach lane waypoint");
  check(mainText.includes('node name="OuterRoad"'), "Main scene missing OuterRoad lane waypoint");
  check(mainText.includes('node name="HomeGate"'), "Main scene missing HomeGate lane waypoint");
  check(mainText.includes('node name="ActiveAltar"'), "Main scene missing ActiveAltar");
  check(mainText.includes('node name="HomeCastle"'), "Main scene missing HomeCastle");
  check(mainText.includes("res://resources/home/base_home.tres"), "Main scene does not reference base home data");
  check(mainText.includes('node name="BuildingPanel"'), "Main scene missing BuildingPanel");
  for (const visualPath of [
    "res://scenes/visuals/home_castle.tscn",
    "res://scenes/visuals/lane_road.tscn",
    "res://scenes/visuals/altar_spawner.tscn",
    "res://scenes/visuals/wild_camp.tscn",
    "res://scenes/visuals/home_building_gold.tscn",
    "res://scenes/visuals/home_building_elite.tscn",
    "res://scenes/visuals/home_building_equipment.tscn",
    "res://scenes/visuals/home_building_repair.tscn",
    "res://scenes/visuals/home_building_home_upgrade.tscn",
    "res://scenes/visuals/home_building_talent.tscn",
    "res://scenes/visuals/home_building_pet.tscn",
  ]) {
    check(mainText.includes(visualPath), `Main scene does not instance ${visualPath}`);
  }
}

const gameScript = path.join(root, "scripts", "Game.gd");
if (fs.existsSync(gameScript)) {
  const gameText = fs.readFileSync(gameScript, "utf8");
  check(gameText.includes("stage_data: StageData"), "Game.gd stage data is not Resource typed");
  check(gameText.includes("single_lane_mvp.tres"), "Game.gd does not preload single-lane MVP stage");
  check(gameText.includes("_apply_stage_data"), "Game.gd does not apply StageData at run start");
  check(gameText.includes("economy_data: EconomyData"), "Game.gd economy data is not Resource typed");
  check(gameText.includes("mvp_economy.tres"), "Game.gd does not preload MVP economy data");
  check(gameText.includes("_apply_economy_data"), "Game.gd does not apply EconomyData at run start");
  for (const forbiddenStep of [
    "skill_roll_cost += 4",
    "stat_purchase_cost += 5",
    "repair_cost += 3",
    "home_upgrade_cost += 8",
    "equipment_upgrade_cost += 5",
    "pet_upgrade_cost += 5",
    "elite_summon_cost += 8",
  ]) {
    check(!gameText.includes(forbiddenStep), `Game.gd still hardcodes economy step: ${forbiddenStep}`);
  }
  check(gameText.includes("wave_03_boss.tres"), "Game.gd does not preload boss wave");
  check(gameText.includes("lane_waypoints"), "Game.gd missing lane waypoint node reference");
  check(gameText.includes("set_lane_path(_lane_path_points())"), "Game.gd does not pass lane waypoints to wave enemies");
  check(gameText.includes("_roll_upgrades"), "Game.gd missing upgrade roll function");
  check(gameText.includes("upgrade.min_level <= player.level"), "Upgrade rolls are not level-gated");
  check(gameText.includes("equipment_sequence: Array[EquipmentData]"), "Game.gd equipment sequence is not Resource typed");
  check(!gameText.includes("equipment_entry.is_empty()"), "Game.gd treats EquipmentData like a Dictionary");
  check(gameText.includes("talent_sequence: Array[TalentData]"), "Game.gd talent sequence is not Resource typed");
  check(!gameText.includes('talent["'), "Game.gd still treats TalentData like a Dictionary");
  check(!gameText.includes("talent.is_empty()"), "Game.gd treats TalentData like a Dictionary");
  check(gameText.includes("stat_purchase_sequence: Array[StatPurchaseData]"), "Game.gd stat purchase sequence is not Resource typed");
  check(!gameText.includes('entry["stat"]'), "Game.gd still treats StatPurchaseData like a Dictionary");
  check(!gameText.includes('entry["label"]'), "Game.gd still treats StatPurchaseData like a Dictionary");
  check(gameText.includes("home_ward_skill: HomeSkillData"), "Game.gd home ward skill is not Resource typed");
  check(gameText.includes("guardian_ward.tres"), "Game.gd does not preload Guardian Ward home skill");
  check(gameText.includes("_sync_building_start_costs"), "Game.gd does not sync building start costs from BuildingData");
  check(gameText.includes("_show_meta_status"), "Game.gd missing save/progression status interaction");
}

const playerScript = path.join(root, "scripts", "Player.gd");
if (fs.existsSync(playerScript)) {
  const playerText = fs.readFileSync(playerScript, "utf8");
  check(playerText.includes("player_data: PlayerData"), "Player.gd does not export PlayerData");
  check(playerText.includes("base_archer.tres"), "Player.gd does not preload base archer data");
  check(playerText.includes("_apply_player_data"), "Player.gd does not apply PlayerData at run start");
  check(playerText.includes("experience_growth_multiplier"), "Player.gd missing resource-driven experience growth multiplier");
  check(!playerText.includes("experience_needed * 1.35 + 5"), "Player.gd still hardcodes the experience curve");
  check(playerText.includes("spirit_sentinel_data: SummonData"), "Player.gd does not use SummonData for spirit summons");
  check(playerText.includes("_spirit_damage_multiplier"), "Player.gd does not read summon damage multiplier from data");
  check(playerText.includes("SpiritSentinel.tscn"), "Player.gd does not preload SpiritSentinel summon scene");
  check(playerText.includes("_summon_spirit"), "Player.gd missing summon-on-attack creature hook");
}

const spiritScript = path.join(root, "scripts", "SpiritSentinel.gd");
if (fs.existsSync(spiritScript)) {
  const spiritText = fs.readFileSync(spiritScript, "utf8");
  check(spiritText.includes("summon_data: SummonData"), "SpiritSentinel.gd does not export SummonData");
  check(spiritText.includes("_apply_summon_data"), "SpiritSentinel.gd does not apply SummonData values");
  check(spiritText.includes("projectile_lifetime"), "SpiritSentinel.gd missing resource-driven projectile lifetime");
  check(!spiritText.includes("arrow.lifetime = 1.0"), "SpiritSentinel.gd still hardcodes projectile lifetime");
}

const homeScript = path.join(root, "scripts", "Home.gd");
if (fs.existsSync(homeScript)) {
  const homeText = fs.readFileSync(homeScript, "utf8");
  check(homeText.includes("data: HomeData"), "Home.gd does not export HomeData");
  check(homeText.includes("_apply_data"), "Home.gd does not apply HomeData values");
  check(homeText.includes("base_home.tres"), "Home.gd does not preload base home data");
}

const repairWorkerScript = path.join(root, "scripts", "RepairWorker.gd");
if (fs.existsSync(repairWorkerScript)) {
  const repairWorkerText = fs.readFileSync(repairWorkerScript, "utf8");
  check(repairWorkerText.includes("data: RepairWorkerData"), "RepairWorker.gd does not export RepairWorkerData");
  check(repairWorkerText.includes("_apply_data"), "RepairWorker.gd does not apply RepairWorkerData values");
}

for (const sceneCheck of [
  ["scenes/player/Player.tscn", "res://scenes/visuals/player_archer.tscn"],
  ["scenes/player/Player.tscn", "res://resources/players/base_archer.tres"],
  ["scenes/enemies/Enemy.tscn", "res://scenes/visuals/enemy_skeleton_basic.tscn"],
  ["scenes/enemies/Enemy.tscn", "res://scenes/visuals/enemy_skeleton_boss.tscn"],
  ["scenes/projectiles/Arrow.tscn", "res://scenes/visuals/arrow_projectile.tscn"],
  ["scenes/pickups/ExperienceOrb.tscn", "res://scenes/visuals/xp_pickup.tscn"],
  ["scenes/summons/SpiritSentinel.tscn", "res://resources/summons/spirit_sentinel.tres"],
]) {
  const [scenePath, visualPath] = sceneCheck;
  const full = path.join(root, scenePath.replaceAll("/", path.sep));
  if (!fs.existsSync(full)) {
    errors.push(`Missing scene ${scenePath}`);
    continue;
  }
  const text = fs.readFileSync(full, "utf8");
  check(text.includes(visualPath), `${scenePath} does not instance ${visualPath}`);
}

const repairWorkerScene = path.join(root, "scenes", "repair", "RepairWorker.tscn");
if (fs.existsSync(repairWorkerScene)) {
  const text = fs.readFileSync(repairWorkerScene, "utf8");
  check(text.includes("res://resources/repair_workers/basic_repair_worker.tres"), "RepairWorker scene does not reference basic repair worker data");
}

const enemyData = path.join(root, "scripts", "data", "EnemyData.gd");
if (fs.existsSync(enemyData)) {
  const enemyDataText = fs.readFileSync(enemyData, "utf8");
  check(enemyDataText.includes("arcane_pulse"), "EnemyData missing arcane_pulse ability");
}

const enemyScript = path.join(root, "scripts", "Enemy.gd");
if (fs.existsSync(enemyScript)) {
  const enemyText = fs.readFileSync(enemyScript, "utf8");
  check(enemyText.includes("set_lane_path"), "Enemy.gd missing lane path setter");
  check(enemyText.includes("_next_move_target"), "Enemy.gd missing waypoint movement target logic");
  check(enemyText.includes("apply_poison"), "Enemy.gd missing poison DOT hook");
  check(enemyText.includes("_update_poison"), "Enemy.gd missing poison DOT ticking");
}

const arrowScript = path.join(root, "scripts", "Arrow.gd");
if (fs.existsSync(arrowScript)) {
  const arrowText = fs.readFileSync(arrowScript, "utf8");
  check(arrowText.includes("poison_damage_per_second"), "Arrow.gd missing poison damage payload");
  check(arrowText.includes("apply_poison"), "Arrow.gd does not apply poison on hit");
}

for (const enemyFile of ["lane_runner.tres", "lane_guard.tres"]) {
  check(fs.existsSync(path.join(root, "resources", "enemies", enemyFile)), `Missing enemy role resource ${enemyFile}`);
}

for (const waveFile of ["wave_01.tres", "wave_02.tres"]) {
  const full = path.join(root, "resources", "waves", waveFile);
  if (!fs.existsSync(full)) {
    errors.push(`Missing wave resource ${waveFile}`);
    continue;
  }
  const text = fs.readFileSync(full, "utf8");
  check(text.includes("enemy_pool"), `${waveFile} missing mixed enemy_pool`);
}

const upgradeData = path.join(root, "scripts", "data", "UpgradeData.gd");
if (fs.existsSync(upgradeData)) {
  const upgradeText = fs.readFileSync(upgradeData, "utf8");
  check(upgradeText.includes("school"), "UpgradeData missing skill school field");
  for (const stat of ["multishot", "crit_chance", "crit_damage", "on_hit_damage", "poison_damage", "summon_chance", "counter_damage"]) {
    check(upgradeText.includes(stat), `UpgradeData missing passive stat ${stat}`);
  }
}

const upgradeDir = path.join(root, "resources", "upgrades");
if (fs.existsSync(upgradeDir)) {
  const requiredSchools = new Set(["basic", "crit", "poison", "summon", "counter"]);
  const requiredUpgradeFiles = ["eagle_eye.tres", "hunter_focus.tres", "toxic_fletching.tres", "spirit_call.tres"];
  const seenSchools = new Set();
  for (const fileName of requiredUpgradeFiles) {
    check(fs.existsSync(path.join(upgradeDir, fileName)), `Missing upgrade resource ${fileName}`);
  }
  for (const entry of fs.readdirSync(upgradeDir, { withFileTypes: true })) {
    if (!entry.isFile() || !entry.name.endsWith(".tres")) continue;
    const file = path.join(upgradeDir, entry.name);
    const text = fs.readFileSync(file, "utf8");
    const schoolMatch = text.match(/school = "([^"]+)"/);
    check(Boolean(schoolMatch), `${rel(file)} missing school`);
    if (schoolMatch) seenSchools.add(schoolMatch[1]);
  }
  for (const school of requiredSchools) {
    check(seenSchools.has(school), `Upgrade resources missing ${school} school`);
  }
}

const equipmentData = path.join(root, "scripts", "data", "EquipmentData.gd");
check(fs.existsSync(equipmentData), "Missing EquipmentData resource script");
if (fs.existsSync(equipmentData)) {
  const equipmentText = fs.readFileSync(equipmentData, "utf8");
  for (const field of ["slot", "label", "stat", "value", "max_rank"]) {
    check(equipmentText.includes(field), `EquipmentData missing ${field} field`);
  }
}

const equipmentDir = path.join(root, "resources", "equipment");
check(fs.existsSync(equipmentDir), "Missing resources/equipment");
if (fs.existsSync(equipmentDir)) {
  for (const fileName of [
    "weapon_bowstring.tres",
    "armor_hide.tres",
    "helmet_scout.tres",
    "shoes_trail.tres",
    "accessory_hawk_eye.tres",
    "pet_bond_charm.tres",
  ]) {
    const full = path.join(equipmentDir, fileName);
    check(fs.existsSync(full), `Missing equipment resource ${fileName}`);
    if (fs.existsSync(full)) {
      const text = fs.readFileSync(full, "utf8");
      check(text.includes("EquipmentData.gd"), `${fileName} is not backed by EquipmentData`);
      check(text.includes("max_rank = 3"), `${fileName} does not define max_rank = 3`);
    }
  }
}

const talentData = path.join(root, "scripts", "data", "TalentData.gd");
check(fs.existsSync(talentData), "Missing TalentData resource script");
if (fs.existsSync(talentData)) {
  const talentText = fs.readFileSync(talentData, "utf8");
  for (const field of ["key", "label", "value", "max_rank", "base_cost", "cost_step"]) {
    check(talentText.includes(field), `TalentData missing ${field} field`);
  }
}

const talentDir = path.join(root, "resources", "talents");
check(fs.existsSync(talentDir), "Missing resources/talents");
if (fs.existsSync(talentDir)) {
  for (const fileName of [
    "attack.tres",
    "health.tres",
    "gold_income.tres",
    "armor.tres",
    "attack_speed.tres",
    "pet_damage.tres",
  ]) {
    const full = path.join(talentDir, fileName);
    check(fs.existsSync(full), `Missing talent resource ${fileName}`);
    if (fs.existsSync(full)) {
      const text = fs.readFileSync(full, "utf8");
      check(text.includes("TalentData.gd"), `${fileName} is not backed by TalentData`);
      check(text.includes("cost_step"), `${fileName} does not define cost_step`);
    }
  }
}

const statPurchaseData = path.join(root, "scripts", "data", "StatPurchaseData.gd");
check(fs.existsSync(statPurchaseData), "Missing StatPurchaseData resource script");
if (fs.existsSync(statPurchaseData)) {
  const statText = fs.readFileSync(statPurchaseData, "utf8");
  for (const field of ["stat", "label", "value"]) {
    check(statText.includes(field), `StatPurchaseData missing ${field} field`);
  }
  for (const stat of ["crit_chance", "crit_damage", "gold_income", "armor", "magic_resist", "fire_rate", "projectile_speed", "max_health", "health_regen"]) {
    check(statText.includes(stat), `StatPurchaseData missing stat option ${stat}`);
  }
}

const statPurchaseDir = path.join(root, "resources", "stat_purchases");
check(fs.existsSync(statPurchaseDir), "Missing resources/stat_purchases");
if (fs.existsSync(statPurchaseDir)) {
  for (const fileName of [
    "crit_chance.tres",
    "crit_damage.tres",
    "gold_income.tres",
    "armor.tres",
    "magic_resist.tres",
    "attack_speed.tres",
    "range.tres",
    "max_health.tres",
    "health_regen.tres",
  ]) {
    const full = path.join(statPurchaseDir, fileName);
    check(fs.existsSync(full), `Missing stat purchase resource ${fileName}`);
    if (fs.existsSync(full)) {
      const text = fs.readFileSync(full, "utf8");
      check(text.includes("StatPurchaseData.gd"), `${fileName} is not backed by StatPurchaseData`);
      check(text.includes("label = "), `${fileName} does not define a label`);
      check(text.includes("value = "), `${fileName} does not define a value`);
    }
  }
  const magicResistText = fs.readFileSync(path.join(statPurchaseDir, "magic_resist.tres"), "utf8");
  check(magicResistText.includes('stat = "magic_resist"'), "Gold stat purchase resources do not include magic_resist");
}

const buildingData = path.join(root, "scripts", "data", "BuildingData.gd");
check(fs.existsSync(buildingData), "Missing BuildingData resource script");
if (fs.existsSync(buildingData)) {
  const buildingText = fs.readFileSync(buildingData, "utf8");
  for (const field of ["building_type", "display_name", "gold_cost", "wood_cost"]) {
    check(buildingText.includes(field), `BuildingData missing ${field} field`);
  }
}

const buildingInteractable = path.join(root, "scripts", "BuildingInteractable.gd");
if (fs.existsSync(buildingInteractable)) {
  const buildingScriptText = fs.readFileSync(buildingInteractable, "utf8");
  check(buildingScriptText.includes("@export var data: BuildingData"), "BuildingInteractable does not export BuildingData");
  check(buildingScriptText.includes("data.building_type"), "BuildingInteractable does not apply BuildingData values");
}

const buildingDir = path.join(root, "resources", "buildings");
check(fs.existsSync(buildingDir), "Missing resources/buildings");
if (fs.existsSync(buildingDir)) {
  for (const fileName of [
    "skill_roll_building.tres",
    "elite_summon_building.tres",
    "equipment_building.tres",
    "repair_building.tres",
    "home_upgrade_building.tres",
    "talent_building.tres",
    "pet_building.tres",
  ]) {
    const full = path.join(buildingDir, fileName);
    check(fs.existsSync(full), `Missing building resource ${fileName}`);
    if (fs.existsSync(full)) {
      const text = fs.readFileSync(full, "utf8");
      check(text.includes("BuildingData.gd"), `${fileName} is not backed by BuildingData`);
      check(text.includes("display_name = "), `${fileName} does not define a display_name`);
      check(text.includes("building_type = "), `${fileName} does not define a building_type`);
    }
  }
  if (fs.existsSync(mainScene)) {
    const mainText = fs.readFileSync(mainScene, "utf8");
    for (const fileName of fs.readdirSync(buildingDir).filter((name) => name.endsWith(".tres"))) {
      check(mainText.includes(`res://resources/buildings/${fileName}`), `Main scene does not reference building resource ${fileName}`);
    }
  }
}

const homeSkillData = path.join(root, "scripts", "data", "HomeSkillData.gd");
check(fs.existsSync(homeSkillData), "Missing HomeSkillData resource script");
if (fs.existsSync(homeSkillData)) {
  const homeSkillText = fs.readFileSync(homeSkillData, "utf8");
  for (const field of ["id", "display_name", "gold_cost", "cost_step", "shield_amount", "shield_cap"]) {
    check(homeSkillText.includes(field), `HomeSkillData missing ${field} field`);
  }
}

const homeSkillDir = path.join(root, "resources", "home_skills");
check(fs.existsSync(homeSkillDir), "Missing resources/home_skills");
if (fs.existsSync(homeSkillDir)) {
  const guardianWard = path.join(homeSkillDir, "guardian_ward.tres");
  check(fs.existsSync(guardianWard), "Missing home skill resource guardian_ward.tres");
  if (fs.existsSync(guardianWard)) {
    const text = fs.readFileSync(guardianWard, "utf8");
    check(text.includes("HomeSkillData.gd"), "guardian_ward.tres is not backed by HomeSkillData");
    check(text.includes('id = "guardian_ward"'), "guardian_ward.tres has the wrong id");
    check(text.includes("shield_amount = "), "guardian_ward.tres does not define shield_amount");
  }
}

const stageData = path.join(root, "scripts", "data", "StageData.gd");
check(fs.existsSync(stageData), "Missing StageData resource script");
if (fs.existsSync(stageData)) {
  const stageText = fs.readFileSync(stageData, "utf8");
  for (const field of [
    "id",
    "display_name",
    "active_lane_count",
    "multiplayer_enabled",
    "max_enemies",
    "victory_talent_points",
    "base_respawn_seconds",
    "respawn_seconds_per_level",
    "max_respawn_seconds",
    "wild_min_player_level",
    "max_wild_enemies",
    "wild_spawn_interval",
  ]) {
    check(stageText.includes(field), `StageData missing ${field} field`);
  }
}

const stageDir = path.join(root, "resources", "stages");
check(fs.existsSync(stageDir), "Missing resources/stages");
if (fs.existsSync(stageDir)) {
  const singleLane = path.join(stageDir, "single_lane_mvp.tres");
  check(fs.existsSync(singleLane), "Missing stage resource single_lane_mvp.tres");
  if (fs.existsSync(singleLane)) {
    const text = fs.readFileSync(singleLane, "utf8");
    check(text.includes("StageData.gd"), "single_lane_mvp.tres is not backed by StageData");
    check(text.includes('id = "single_lane_mvp"'), "single_lane_mvp.tres has the wrong id");
    check(text.includes("active_lane_count = 1"), "single_lane_mvp.tres must keep one active lane");
    check(text.includes("multiplayer_enabled = false"), "single_lane_mvp.tres should keep multiplayer disabled for MVP");
  }
}

const economyData = path.join(root, "scripts", "data", "EconomyData.gd");
check(fs.existsSync(economyData), "Missing EconomyData resource script");
if (fs.existsSync(economyData)) {
  const economyText = fs.readFileSync(economyData, "utf8");
  for (const field of [
    "id",
    "display_name",
    "skill_roll_cost_step",
    "stat_purchase_start_cost",
    "stat_purchase_cost_step",
    "repair_cost_step",
    "home_upgrade_cost_step",
    "home_upgrade_health_bonus",
    "equipment_upgrade_cost_step",
    "pet_upgrade_cost_step",
    "elite_summon_cost_step",
  ]) {
    check(economyText.includes(field), `EconomyData missing ${field} field`);
  }
}

const economyDir = path.join(root, "resources", "economy");
check(fs.existsSync(economyDir), "Missing resources/economy");
if (fs.existsSync(economyDir)) {
  const mvpEconomy = path.join(economyDir, "mvp_economy.tres");
  check(fs.existsSync(mvpEconomy), "Missing economy resource mvp_economy.tres");
  if (fs.existsSync(mvpEconomy)) {
    const text = fs.readFileSync(mvpEconomy, "utf8");
    check(text.includes("EconomyData.gd"), "mvp_economy.tres is not backed by EconomyData");
    check(text.includes('id = "mvp_economy"'), "mvp_economy.tres has the wrong id");
    check(text.includes("stat_purchase_start_cost = 10"), "mvp_economy.tres should define stat purchase start cost");
    check(text.includes("home_upgrade_health_bonus = 35.0"), "mvp_economy.tres should define home upgrade health bonus");
  }
}

const playerData = path.join(root, "scripts", "data", "PlayerData.gd");
check(fs.existsSync(playerData), "Missing PlayerData resource script");
if (fs.existsSync(playerData)) {
  const playerDataText = fs.readFileSync(playerData, "utf8");
  for (const field of [
    "id",
    "display_name",
    "move_speed",
    "max_health",
    "starting_level",
    "starting_experience",
    "starting_experience_needed",
    "experience_growth_multiplier",
    "experience_growth_flat",
    "base_crit_multiplier",
  ]) {
    check(playerDataText.includes(field), `PlayerData missing ${field} field`);
  }
}

const playerDir = path.join(root, "resources", "players");
check(fs.existsSync(playerDir), "Missing resources/players");
if (fs.existsSync(playerDir)) {
  const baseArcher = path.join(playerDir, "base_archer.tres");
  check(fs.existsSync(baseArcher), "Missing player resource base_archer.tres");
  if (fs.existsSync(baseArcher)) {
    const text = fs.readFileSync(baseArcher, "utf8");
    check(text.includes("PlayerData.gd"), "base_archer.tres is not backed by PlayerData");
    check(text.includes('id = "base_archer"'), "base_archer.tres has the wrong id");
    check(text.includes("starting_experience_needed = 10"), "base_archer.tres should define starting XP requirement");
  }
}

const summonData = path.join(root, "scripts", "data", "SummonData.gd");
check(fs.existsSync(summonData), "Missing SummonData resource script");
if (fs.existsSync(summonData)) {
  const summonDataText = fs.readFileSync(summonData, "utf8");
  for (const field of [
    "id",
    "display_name",
    "attack_damage",
    "owner_damage_multiplier",
    "attack_range",
    "attack_cooldown",
    "projectile_speed",
    "projectile_lifetime",
    "lifetime",
  ]) {
    check(summonDataText.includes(field), `SummonData missing ${field} field`);
  }
}

const summonDir = path.join(root, "resources", "summons");
check(fs.existsSync(summonDir), "Missing resources/summons");
if (fs.existsSync(summonDir)) {
  const spiritData = path.join(summonDir, "spirit_sentinel.tres");
  check(fs.existsSync(spiritData), "Missing summon resource spirit_sentinel.tres");
  if (fs.existsSync(spiritData)) {
    const text = fs.readFileSync(spiritData, "utf8");
    check(text.includes("SummonData.gd"), "spirit_sentinel.tres is not backed by SummonData");
    check(text.includes('id = "spirit_sentinel"'), "spirit_sentinel.tres has the wrong id");
    check(text.includes("owner_damage_multiplier = 0.55"), "spirit_sentinel.tres should define owner damage multiplier");
  }
}

const homeData = path.join(root, "scripts", "data", "HomeData.gd");
check(fs.existsSync(homeData), "Missing HomeData resource script");
if (fs.existsSync(homeData)) {
  const homeDataText = fs.readFileSync(homeData, "utf8");
  for (const field of ["id", "display_name", "max_health"]) {
    check(homeDataText.includes(field), `HomeData missing ${field} field`);
  }
}

const homeDir = path.join(root, "resources", "home");
check(fs.existsSync(homeDir), "Missing resources/home");
if (fs.existsSync(homeDir)) {
  const baseHome = path.join(homeDir, "base_home.tres");
  check(fs.existsSync(baseHome), "Missing home resource base_home.tres");
  if (fs.existsSync(baseHome)) {
    const text = fs.readFileSync(baseHome, "utf8");
    check(text.includes("HomeData.gd"), "base_home.tres is not backed by HomeData");
    check(text.includes('id = "base_home"'), "base_home.tres has the wrong id");
    check(text.includes("max_health = 180.0"), "base_home.tres should define MVP home durability");
  }
}

const repairWorkerData = path.join(root, "scripts", "data", "RepairWorkerData.gd");
check(fs.existsSync(repairWorkerData), "Missing RepairWorkerData resource script");
if (fs.existsSync(repairWorkerData)) {
  const repairText = fs.readFileSync(repairWorkerData, "utf8");
  for (const field of ["id", "display_name", "repair_amount", "repair_interval", "lifetime", "max_health"]) {
    check(repairText.includes(field), `RepairWorkerData missing ${field} field`);
  }
}

const repairWorkerDir = path.join(root, "resources", "repair_workers");
check(fs.existsSync(repairWorkerDir), "Missing resources/repair_workers");
if (fs.existsSync(repairWorkerDir)) {
  const basicWorker = path.join(repairWorkerDir, "basic_repair_worker.tres");
  check(fs.existsSync(basicWorker), "Missing repair worker resource basic_repair_worker.tres");
  if (fs.existsSync(basicWorker)) {
    const text = fs.readFileSync(basicWorker, "utf8");
    check(text.includes("RepairWorkerData.gd"), "basic_repair_worker.tres is not backed by RepairWorkerData");
    check(text.includes('id = "basic_repair_worker"'), "basic_repair_worker.tres has the wrong id");
    check(text.includes("max_health = 1.0"), "basic_repair_worker.tres should remain easy to interrupt");
  }
}

const metaProgression = path.join(root, "scripts", "MetaProgression.gd");
if (fs.existsSync(metaProgression)) {
  const metaText = fs.readFileSync(metaProgression, "utf8");
  for (const key of ["attack", "health", "gold_income", "armor", "attack_speed", "pet_damage"]) {
    check(metaText.includes(`${key}_talent_rank`), `MetaProgression missing default save key ${key}_talent_rank`);
  }
}

const assetResearch = path.join(root, "docs", "ASSET_RESEARCH.md");
if (fs.existsSync(assetResearch)) {
  const assetText = fs.readFileSync(assetResearch, "utf8");
  for (const pack of ["KayKit Adventurers", "KayKit Skeletons", "KayKit Dungeon Remastered", "KayKit Medieval Hexagon"]) {
    warn(assetText.includes(pack), `Asset research does not mention ${pack}`);
  }
}

const assetImportPlan = path.join(root, "docs", "ASSET_IMPORT_PLAN.md");
check(fs.existsSync(assetImportPlan), "Missing docs/ASSET_IMPORT_PLAN.md");
if (fs.existsSync(assetImportPlan)) {
  const planText = fs.readFileSync(assetImportPlan, "utf8");
  const visualWrappers = [
    "scenes/visuals/player_archer.tscn",
    "scenes/visuals/enemy_skeleton_basic.tscn",
    "scenes/visuals/enemy_skeleton_boss.tscn",
    "scenes/visuals/home_castle.tscn",
    "scenes/visuals/altar_spawner.tscn",
    "scenes/visuals/lane_road.tscn",
    "scenes/visuals/arrow_projectile.tscn",
    "scenes/visuals/xp_pickup.tscn",
    "scenes/visuals/wild_camp.tscn",
    "scenes/visuals/home_building_gold.tscn",
    "scenes/visuals/home_building_elite.tscn",
    "scenes/visuals/home_building_equipment.tscn",
    "scenes/visuals/home_building_repair.tscn",
    "scenes/visuals/home_building_home_upgrade.tscn",
    "scenes/visuals/home_building_talent.tscn",
    "scenes/visuals/home_building_pet.tscn",
  ];
  for (const target of visualWrappers) {
    check(planText.includes(target), `Asset import plan missing ${target}`);
    check(fs.existsSync(path.join(root, target.replaceAll("/", path.sep))), `Missing visual wrapper ${target}`);
  }
}

if (warnings.length > 0) {
  console.log("Warnings:");
  for (const item of warnings) console.log(`- ${item}`);
}

if (errors.length > 0) {
  console.error("Validation failed:");
  for (const item of errors) console.error(`- ${item}`);
  process.exit(1);
}

console.log(`Validation passed: checked ${files.length} Godot project files.`);
