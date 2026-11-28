extends Node
class_name CombatSystem

signal hit_registered(victim_id: int, attacker_id: int, weapon_id: String, damage: float, hit_position: Vector3, hit_normal: Vector3, body_part: String)
signal player_downed(victim_id: int, attacker_id: int)
signal player_revived(target_id: int, reviver_id: int)
signal weapon_fired(shooter_id: int, weapon_id: String, position: Vector3, direction: Vector3)
signal ammo_changed(player_id: int, weapon_id: String, current_ammo: int, reserve_ammo: int)

## Weapon database - all stats server-authoritative
const WEAPONS: Dictionary = {
	"pistol_standard": {
		"display_name": "مسدس قياسي",
		"type": "sidearm",
		"damage": 28.0,
		"headshot_multiplier": 2.5,
		"limb_multiplier": 0.8,
		"fire_rate": 450, # RPM
		"max_ammo": 15,
		"reserve_ammo": 45,
		"reload_time": 2.2,
		"range": 50.0,
		"spread": 0.02,
		"recoil_vertical": 0.8,
		"recoil_horizontal": 0.3,
		"bullet_speed": 400.0,
		"penetration": 1,
		"ammo_type": "9mm",
		"price": 1200,
		"faction_restriction": [],
		"model_path": "res://assets/models/weapons/pistol_standard.glb",
		"muzzle_flash": "res://assets/vfx/muzzle_flash_pistol.tscn",
		"sound_fire": "res://assets/audio/weapons/pistol_fire.ogg",
		"sound_reload": "res://assets/audio/weapons/pistol_reload.ogg",
	},
	"pistol_tactical": {
		"display_name": "مسدس تكتيكي",
		"type": "sidearm",
		"damage": 32.0,
		"headshot_multiplier": 2.8,
		"limb_multiplier": 0.85,
		"fire_rate": 400,
		"max_ammo": 17,
		"reserve_ammo": 51,
		"reload_time": 2.0,
		"range": 55.0,
		"spread": 0.015,
		"recoil_vertical": 0.7,
		"recoil_horizontal": 0.25,
		"bullet_speed": 420.0,
		"penetration": 1,
		"ammo_type": "9mm",
		"price": 2500,
		"faction_restriction": ["police", "republican_guard"],
		"model_path": "res://assets/models/weapons/pistol_tactical.glb",
		"muzzle_flash": "res://assets/vfx/muzzle_flash_pistol.tscn",
		"sound_fire": "res://assets/audio/weapons/pistol_tactical_fire.ogg",
		"sound_reload": "res://assets/audio/weapons/pistol_reload.ogg",
	},
	"rifle_assault": {
		"display_name": "بندقية اقتحام",
		"type": "primary",
		"damage": 35.0,
		"headshot_multiplier": 2.2,
		"limb_multiplier": 0.9,
		"fire_rate": 650,
		"max_ammo": 30,
		"reserve_ammo": 120,
		"reload_time": 2.8,
		"range": 200.0,
		"spread": 0.03,
		"recoil_vertical": 1.2,
		"recoil_horizontal": 0.5,
		"bullet_speed": 750.0,
		"penetration": 2,
		"ammo_type": "5.56mm",
		"price": 8000,
		"faction_restriction": ["police", "army", "republican_guard"],
		"model_path": "res://assets/models/weapons/rifle_assault.glb",
		"muzzle_flash": "res://assets/vfx/muzzle_flash_rifle.tscn",
		"sound_fire": "res://assets/audio/weapons/rifle_fire.ogg",
		"sound_reload": "res://assets/audio/weapons/rifle_reload.ogg",
	},
	"rifle_tactical": {
		"display_name": "بندقية تكتيكية",
		"type": "primary",
		"damage": 38.0,
		"headshot_multiplier": 2.5,
		"limb_multiplier": 0.9,
		"fire_rate": 600,
		"max_ammo": 30,
		"reserve_ammo": 120,
		"reload_time": 2.5,
		"range": 220.0,
		"spread": 0.02,
		"recoil_vertical": 1.0,
		"recoil_horizontal": 0.4,
		"bullet_speed": 780.0,
		"penetration": 2,
		"ammo_type": "5.56mm",
		"price": 12000,
		"faction_restriction": ["police", "republican_guard"],
		"model_path": "res://assets/models/weapons/rifle_tactical.glb",
		"muzzle_flash": "res://assets/vfx/muzzle_flash_rifle.tscn",
		"sound_fire": "res://assets/audio/weapons/rifle_tactical_fire.ogg",
		"sound_reload": "res://assets/audio/weapons/rifle_reload.ogg",
	},
	"smg_compact": {
		"display_name": "رشاش خفيف",
		"type": "primary",
		"damage": 22.0,
		"headshot_multiplier": 2.0,
		"limb_multiplier": 0.85,
		"fire_rate": 850,
		"max_ammo": 25,
		"reserve_ammo": 100,
		"reload_time": 2.4,
		"range": 80.0,
		"spread": 0.04,
		"recoil_vertical": 0.6,
		"recoil_horizontal": 0.6,
		"bullet_speed": 380.0,
		"penetration": 1,
		"ammo_type": "9mm",
		"price": 5000,
		"faction_restriction": ["police", "army"],
		"model_path": "res://assets/models/weapons/smg_compact.glb",
		"muzzle_flash": "res://assets/vfx/muzzle_flash_smg.tscn",
		"sound_fire": "res://assets/audio/weapons/smg_fire.ogg",
		"sound_reload": "res://assets/audio/weapons/smg_reload.ogg",
	},
	"shotgun_pump": {
		"display_name": "بندقية خرطوش",
		"type": "primary",
		"damage": 18.0, # per pellet
		"pellets": 8,
		"headshot_multiplier": 1.8,
		"limb_multiplier": 0.9,
		"fire_rate": 80,
		"max_ammo": 7,
		"reserve_ammo": 28,
		"reload_time": 3.5,
		"range": 25.0,
		"spread": 0.12,
		"recoil_vertical": 2.5,
		"recoil_horizontal": 0.8,
		"bullet_speed": 350.0,
		"penetration": 0,
		"ammo_type": "12ga",
		"price": 4500,
		"faction_restriction": ["police"],
		"model_path": "res://assets/models/weapons/shotgun_pump.glb",
		"muzzle_flash": "res://assets/vfx/muzzle_flash_shotgun.tscn",
		"sound_fire": "res://assets/audio/weapons/shotgun_fire.ogg",
		"sound_reload": "res://assets/audio/weapons/shotgun_reload.ogg",
	},
	"sniper_bolt": {
		"display_name": "بندقية قنص",
		"type": "sniper",
		"damage": 120.0,
		"headshot_multiplier": 3.0,
		"limb_multiplier": 1.0,
		"fire_rate": 40,
		"max_ammo": 5,
		"reserve_ammo": 20,
		"reload_time": 4.0,
		"range": 500.0,
		"spread": 0.001,
		"recoil_vertical": 3.0,
		"recoil_horizontal": 0.5,
		"bullet_speed": 900.0,
		"penetration": 3,
		"ammo_type": "7.62mm",
		"price": 25000,
		"faction_restriction": ["police", "army", "republican_guard"],
		"model_path": "res://assets/models/weapons/sniper_bolt.glb",
		"muzzle_flash": "res://assets/vfx/muzzle_flash_sniper.tscn",
		"sound_fire": "res://assets/audio/weapons/sniper_fire.ogg",
		"sound_reload": "res://assets/audio/weapons/sniper_reload.ogg",
	},
	"taser_x26": {
		"display_name": "تيزر X26",
		"type": "less_lethal",
		"damage": 0.0,
		"stun_duration": 6.0,
		"fire_rate": 30,
		"max_ammo": 2,
		"reserve_ammo": 4,
		"reload_time": 3.0,
		"range": 10.0,
		"spread": 0.01,
		"recoil_vertical": 0.1,
		"recoil_horizontal": 0.05,
		"bullet_speed": 50.0,
		"penetration": 0,
		"ammo_type": "taser_cartridge",
		"price": 800,
		"faction_restriction": ["police", "ems"],
		"model_path": "res://assets/models/weapons/taser_x26.glb",
		"muzzle_flash": "",
		"sound_fire": "res://assets/audio/weapons/taser_fire.ogg",
		"sound_reload": "res://assets/audio/weapons/taser_reload.ogg",
	},
	"baton": {
		"display_name": "عصا شرطة",
		"type": "melee",
		"damage": 35.0,
		"headshot_multiplier": 1.5,
		"limb_multiplier": 1.0,
		"fire_rate": 120,
		"max_ammo": 1,
		"reserve_ammo": 0,
		"reload_time": 0.0,
		"range": 2.0,
		"spread": 0.0,
		"recoil_vertical": 0.0,
		"recoil_horizontal": 0.0,
		"bullet_speed": 0.0,
		"penetration": 0,
		"ammo_type": "none",
		"price": 300,
		"faction_restriction": ["police", "republican_guard"],
		"model_path": "res://assets/models/weapons/baton.glb",
		"muzzle_flash": "",
		"sound_fire": "res://assets/audio/weapons/baton_hit.ogg",
		"sound_reload": "",
	},
	"knife_tactical": {
		"display_name": "سكين تكتيكي",
		"type": "melee",
		"damage": 50.0,
		"headshot_multiplier": 2.0,
		"limb_multiplier": 1.0,
		"fire_rate": 180,
		"max_ammo": 1,
		"reserve_ammo": 0,
		"reload_time": 0.0,
		"range": 1.8,
		"spread": 0.0,
		"recoil_vertical": 0.0,
		"recoil_horizontal": 0.0,
		"bullet_speed": 0.0,
		"penetration": 0,
		"ammo_type": "none",
		"price": 500,
		"faction_restriction": ["army", "republican_guard", "police"],
		"model_path": "res://assets/models/weapons/knife_tactical.glb",
		"muzzle_flash": "",
		"sound_fire": "res://assets/audio/weapons/knife_hit.ogg",
		"sound_reload": "",
	},
}

## Hitbox multipliers
const HITBOX_MULTIPLIERS: Dictionary = {
	"head": 1.0, # base, weapon multiplier applied on top
	"neck": 1.2,
	"chest": 1.0,
	"stomach": 1.1,
	"left_arm": 0.8,
	"right_arm": 0.8,
	"left_leg": 0.75,
	"right_leg": 0.75,
	"left_hand": 0.7,
	"right_hand": 0.7,
	"left_foot": 0.7,
	"right_foot": 0.7,
}

## Armor protection values
const ARMOR_PROTECTION: Dictionary = {
	"none": {"damage_reduction": 0.0, "penetration_resistance": 0},
	"light_vest": {"damage_reduction": 0.15, "penetration_resistance": 1},
	"heavy_vest": {"damage_reduction": 0.35, "penetration_resistance": 2},
	"tactical_vest": {"damage_reduction": 0.25, "penetration_resistance": 2},
	"riot_gear": {"damage_reduction": 0.45, "penetration_resistance": 3},
	"guard_armor": {"damage_reduction": 0.40, "penetration_resistance": 3},
}

var _player_loadouts: Dictionary = {} # player_id -> {weapon_id -> {current_ammo, reserve_ammo, last_fire_time, is_reloading}}
var _player_armor: Dictionary = {} # player_id -> armor_type
var _downed_players: Dictionary = {} # player_id -> {downed_at, reviver_id, bleed_out_time}
var _pending_hits: Array = [] # for server reconciliation

func _ready() -> void:
	pass

## Public API

func can_player_use_weapon(player_faction: String, player_rank: int, weapon_id: String) -> bool:
	var weapon := WEAPONS.get(weapon_id)
	if not weapon:
		return false
	var restrictions := weapon.faction_restriction
	if restrictions.is_empty():
		return true
	return player_faction in restrictions

func get_weapon_data(weapon_id: String) -> Dictionary:
	return WEAPONS.get(weapon_id, {}).duplicate(true)

func initialize_player_loadout(player_id: int, weapons: Array[String], armor_type: String = "none") -> void:
	var loadout: Dictionary = {}
	for weapon_id in weapons:
		var wdata := WEAPONS.get(weapon_id)
		if wdata:
			loadout[weapon_id] = {
				"current_ammo": wdata.max_ammo,
				"reserve_ammo": wdata.reserve_ammo,
				"last_fire_time": 0.0,
				"is_reloading": false,
				"reload_start_time": 0.0,
			}
	_player_loadouts[player_id] = loadout
	_player_armor[player_id] = armor_type

func player_switch_weapon(player_id: int, weapon_id: String) -> bool:
	var loadout := _player_loadouts.get(player_id)
	if not loadout or not loadout.has(weapon_id):
		return false
	return true

func try_fire_weapon(player_id: int, weapon_id: String, position: Vector3, direction: Vector3, server_time: float) -> Dictionary:
	var loadout := _player_loadouts.get(player_id)
	if not loadout or not loadout.has(weapon_id):
		return {"success": false, "reason": "weapon_not_equipped"}
	
	var weapon := WEAPONS.get(weapon_id)
	if not weapon:
		return {"success": false, "reason": "invalid_weapon"}
	
	var state := loadout[weapon_id]
	if state.is_reloading:
		return {"success": false, "reason": "reloading"}
	
	if state.current_ammo <= 0:
		return {"success": false, "reason": "out_of_ammo"}
	
	var fire_interval := 60.0 / weapon.fire_rate
	if server_time - state.last_fire_time < fire_interval:
		return {"success": false, "reason": "fire_rate_limit"}
	
	# Apply spread
	var spread := weapon.spread
	var final_direction := direction.rotated(Vector3(0, 1, 0), randf_range(-spread, spread)).rotated(Vector3(1, 0, 0), randf_range(-spread, spread))
	
	# Update state
	state.current_ammo -= 1
	state.last_fire_time = server_time
	
	# Calculate recoil (client applies visually, server tracks for anti-cheat)
	var recoil := Vector2(randf_range(-weapon.recoil_horizontal, weapon.recoil_horizontal), weapon.recoil_vertical)
	
	weapon_fired.emit(player_id, weapon_id, position, final_direction)
	ammo_changed.emit(player_id, weapon_id, state.current_ammo, state.reserve_ammo)
	
	return {
		"success": true,
		"position": position,
		"direction": final_direction,
		"recoil": recoil,
		"weapon_data": weapon,
		"current_ammo": state.current_ammo,
		"reserve_ammo": state.reserve_ammo,
	}

func try_reload(player_id: int, weapon_id: String, server_time: float) -> Dictionary:
	var loadout := _player_loadouts.get(player_id)
	if not loadout or not loadout.has(weapon_id):
		return {"success": false, "reason": "weapon_not_equipped"}
	
	var weapon := WEAPONS.get(weapon_id)
	if not weapon:
		return {"success": false, "reason": "invalid_weapon"}
	
	var state := loadout[weapon_id]
	if state.is_reloading:
		return {"success": false, "reason": "already_reloading"}
	
	if state.current_ammo >= weapon.max_ammo:
		return {"success": false, "reason": "already_full"}
	
	if state.reserve_ammo <= 0:
		return {"success": false, "reason": "no_reserve_ammo"}
	
	state.is_reloading = true
	state.reload_start_time = server_time
	
	return {"success": true, "reload_time": weapon.reload_time}

func process_reload(player_id: int, weapon_id: String, server_time: float) -> bool:
	var loadout := _player_loadouts.get(player_id)
	if not loadout or not loadout.has(weapon_id):
		return false
	
	var weapon := WEAPONS.get(weapon_id)
	if not weapon:
		return false
	
	var state := loadout[weapon_id]
	if not state.is_reloading:
		return true
	
	if server_time - state.reload_start_time >= weapon.reload_time:
		var needed := weapon.max_ammo - state.current_ammo
		var taken := min(needed, state.reserve_ammo)
		state.current_ammo += taken
		state.reserve_ammo -= taken
		state.is_reloading = false
		ammo_changed.emit(player_id, weapon_id, state.current_ammo, state.reserve_ammo)
		return true
	
	return false

func register_hit(victim_id: int, attacker_id: int, weapon_id: String, hit_position: Vector3, hit_normal: Vector3, hit_body_part: String, distance: float, server_time: float) -> Dictionary:
	var weapon := WEAPONS.get(weapon_id)
	if not weapon:
		return {"success": false, "reason": "invalid_weapon"}
	
	# Range check
	if distance > weapon.range + 2.0: # 2m tolerance for latency
		return {"success": false, "reason": "out_of_range"}
	
	# Calculate damage
	var base_damage := weapon.damage
	var hitbox_mult := HITBOX_MULTIPLIERS.get(hit_body_part, 1.0)
	var headshot_mult := 1.0
	
	if hit_body_part == "head":
		headshot_mult := weapon.headshot_multiplier
	elif hit_body_part in ["left_arm", "right_arm", "left_leg", "right_leg", "left_hand", "right_hand", "left_foot", "right_foot"]:
		headshot_mult := weapon.limb_multiplier
	
	# Armor calculation
	var armor_type := _player_armor.get(victim_id, "none")
	var armor := ARMOR_PROTECTION.get(armor_type, ARMOR_PROTECTION["none"])
	var penetration := weapon.penetration
	var armor_pen_resist := armor.penetration_resistance
	
	var damage_reduction := 0.0
	if penetration <= armor_pen_resist:
		damage_reduction = armor.damage_reduction
	else:
		# Partial penetration
		damage_reduction = armor.damage_reduction * 0.4
	
	var final_damage := base_damage * hitbox_mult * headshot_mult * (1.0 - damage_reduction)
	final_damage = max(1.0, final_damage) # minimum 1 damage
	
	# Distance falloff for non-sniper/shotgun
	if weapon.type != "sniper" and weapon.type != "shotgun" and distance > weapon.range * 0.5:
		var falloff := 1.0 - ((distance - weapon.range * 0.5) / (weapon.range * 0.5)) * 0.3
		final_damage *= max(0.5, falloff)
	
	# Shotgun pellet calculation
	if weapon.type == "primary" and weapon.has("pellets"):
		final_damage = (final_damage / weapon.pellets) * weapon.pellets # already per pellet
	
	hit_registered.emit(victim_id, attacker_id, weapon_id, final_damage, hit_position, hit_normal, hit_body_part)
	
	# Check for downed state
	var victim_health := 100.0 # This should come from GameCore/Profile
	# In real implementation: victim_health = GameCore.get_player_health(victim_id)
	# For now, we return the damage and let the caller handle health
	
	return {
		"success": true,
		"damage": final_damage,
		"hit_body_part": hit_body_part,
		"is_headshot": hit_body_part == "head",
		"armor_damage_blocked": base_damage * hitbox_mult * headshot_mult * damage_reduction,
	}

func apply_damage_to_player(victim_id: int, damage: float, attacker_id: int, weapon_id: String) -> Dictionary:
	# This integrates with GameCore profile system
	# Returns new health state and whether player is downed/dead
	var current_health := 100.0 # Placeholder - should read from GameCore
	var new_health := current_health - damage
	
	if new_health <= 0.0:
		# Player downed (not dead instantly - can be revived)
		_downed_players[victim_id] = {
			"downed_at": Time.get_unix_time_from_system(),
			"attacker_id": attacker_id,
			"weapon_id": weapon_id,
			"bleed_out_time": Time.get_unix_time_from_system() + 120, # 2 minutes bleed out
		}
		player_downed.emit(victim_id, attacker_id)
		return {"health": 0.0, "downed": true, "dead": false, "bleed_out_ends": _downed_players[victim_id].bleed_out_time}
	
	return {"health": new_health, "downed": false, "dead": false}

func revive_player(target_id: int, reviver_id: int) -> bool:
	if not _downed_players.has(target_id):
		return false
	
	var downed_data := _downed_players[target_id]
	if Time.get_unix_time_from_system() > downed_data.bleed_out_time:
		# Bleed out - permanent death
		_downed_players.erase(target_id)
		return false
	
	_downed_players.erase(target_id)
	player_revived.emit(target_id, reviver_id)
	return true

func force_kill(player_id: int) -> void:
	if _downed_players.has(player_id):
		_downed_players.erase(player_id)
	# Trigger respawn logic via GameCore

func get_player_loadout(player_id: int) -> Dictionary:
	return _player_loadouts.get(player_id, {}).duplicate(true)

func give_ammo(player_id: int, weapon_id: String, amount: int) -> bool:
	var loadout := _player_loadouts.get(player_id)
	if not loadout or not loadout.has(weapon_id):
		return false
	var weapon := WEAPONS.get(weapon_id)
	if not weapon:
		return false
	loadout[weapon_id].reserve_ammo = min(loadout[weapon_id].reserve_ammo + amount, weapon.reserve_ammo)
	ammo_changed.emit(player_id, weapon_id, loadout[weapon_id].current_ammo, loadout[weapon_id].reserve_ammo)
	return true

func set_player_armor(player_id: int, armor_type: String) -> bool:
	if ARMOR_PROTECTION.has(armor_type):
		_player_armor[player_id] = armor_type
		return true
	return false

func get_ammo_types() -> Array[String]:
	var types: Array = []
	for weapon in WEAPONS.values():
		var at := weapon.ammo_type
		if at != "none" and at not in types:
			types.append(at)
	return types

func is_player_downed(player_id: int) -> bool:
	return _downed_players.has(player_id)

func get_downed_time_remaining(player_id: int) -> int:
	if not _downed_players.has(player_id):
		return 0
	return max(0, _downed_players[player_id].bleed_out_time - Time.get_unix_time_from_system())

func process_pending_hits(delta: float) -> void:
	# For server-side hit reconciliation
	# Process any delayed hits
	pass

func cleanup_player(player_id: int) -> void:
	_player_loadouts.erase(player_id)
	_player_armor.erase(player_id)
	_downed_players.erase(player_id)
