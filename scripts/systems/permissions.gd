extends RefCounted
class_name WisePermissions

const FACTION_PARENT := {"swat":"police"}
const ADMIN_LEVELS := {"owner":5,"head_admin":4,"senior_admin":3,"admin":2,"moderator":1}

static func faction_can_access(player_faction: String, required_faction: String) -> bool:
    if required_faction.is_empty() or required_faction == "public": return true
    if player_faction == required_faction: return true
    return FACTION_PARENT.get(required_faction, "") == player_faction

static func has_admin_level(level: int, required: int) -> bool:
    return level >= required and level <= 5

static func validate_reason(reason: String) -> bool:
    return reason.strip_edges().length() >= 4 and reason.length() <= 240
