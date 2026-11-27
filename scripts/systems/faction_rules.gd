extends RefCounted
class_name WiseFactionRules

const FACTIONS := ["civilian", "police", "army", "republican_guard", "ems", "mechanic", "taxi", "media", "government", "gang"]
const RANKS := {
    "police": ["recruit", "officer", "senior_officer", "sergeant", "lieutenant", "captain", "chief"],
    "army": ["recruit", "soldier", "corporal", "sergeant", "lieutenant", "commander"],
    "republican_guard": ["recruit", "guard", "senior_guard", "team_leader", "commander"],
    "ems": ["intern", "paramedic", "senior_paramedic", "doctor", "chief"]
}

static func is_valid_faction(faction_id: String) -> bool:
    return faction_id in FACTIONS

static func is_joinable_faction(faction_id: String) -> bool:
    # SWAT is a police unit; Civil Protection intentionally does not exist.
    return is_valid_faction(faction_id) and faction_id != "swat" and faction_id != "civil_protection"

static func rank_index(faction_id: String, rank_id: String) -> int:
    var ranks: Array = RANKS.get(faction_id, [])
    return ranks.find(rank_id)

static func can_use_swat(player_faction: String, police_rank: String) -> bool:
    return player_faction == "police" and rank_index("police", police_rank) >= 1

static func can_enter_guard_floor(faction_id: String, floor_number: int, rank_id: String) -> bool:
    if faction_id != "republican_guard" or floor_number < 0 or floor_number > 2:
        return false
    if floor_number == 0:
        return true
    var rank := rank_index("republican_guard", rank_id)
    if floor_number == 1:
        return rank >= 1
    return rank >= 3
