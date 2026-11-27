extends Node
## Local admin action gate for prototyping. NEVER use client-side checks as production security.
signal action_logged(entry: Dictionary)
const LEVELS := {"helper":1,"moderator":2,"administrator":3,"senior_admin":4,"owner":5}
var roles_by_account_id: Dictionary = {}
var audit: Array[Dictionary] = []
func configure_role(stable_account_id: String, role: String) -> bool:
    if stable_account_id.is_empty() or not LEVELS.has(role): return false
    roles_by_account_id[stable_account_id] = role
    return true
func has_level(stable_account_id: String, required_level: int) -> bool:
    var role := str(roles_by_account_id.get(stable_account_id, ""))
    return int(LEVELS.get(role, 0)) >= clampi(required_level, 1, 5)
func record_action(actor_id: String, target_id: String, action: String, reason: String, success: bool) -> void:
    var entry := {"time":Time.get_datetime_string_from_system(),"actor_id":actor_id,"target_id":target_id,"action":action,"reason":reason,"success":success}
    audit.push_front(entry)
    if audit.size() > 2000: audit.pop_back()
    action_logged.emit(entry)
