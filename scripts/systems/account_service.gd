extends Node
## Local prototype account/profile service. Production authentication must run on a trusted server.
signal profile_changed(profile: Dictionary)
const SAVE_PATH := "user://wise_city_account.json"
var profile: Dictionary = {
    "character_id": "", "display_name": "Citizen", "created_at": "",
    "level": 1, "xp": 0, "cash": 2500, "bank": 10000,
    "job": "Unemployed", "faction": "Civilian", "rank": 0,
    "wanted_level": 0, "jail_until": 0, "last_position": [0.0, 0.15, 8.0]
}
func _ready() -> void:
    load_profile()
func create_character(display_name: String) -> bool:
    var clean := display_name.strip_edges()
    if clean.length() < 3 or clean.length() > 24:
        return false
    profile.display_name = clean
    profile.character_id = str(Time.get_unix_time_from_system()) + "-" + str(randi())
    profile.created_at = Time.get_datetime_string_from_system()
    profile.level = 1
    profile.xp = 0
    profile.cash = 2500
    profile.bank = 10000
    profile_changed.emit(profile.duplicate(true))
    return save_profile()
func set_last_position(position: Vector3) -> void:
    profile.last_position = [position.x, position.y, position.z]
func save_profile() -> bool:
    var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if f == null: return false
    f.store_string(JSON.stringify(profile, "\t"))
    return true
func load_profile() -> bool:
    if not FileAccess.file_exists(SAVE_PATH): return false
    var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if f == null: return false
    var parsed: Variant = JSON.parse_string(f.get_as_text())
    if not parsed is Dictionary: return false
    for key in profile:
        if parsed.has(key): profile[key] = parsed[key]
    profile_changed.emit(profile.duplicate(true))
    return true
