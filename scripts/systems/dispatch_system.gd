extends RefCounted
class_name WiseDispatchSystem

static func create_call(calls: Array, call_type: String, coords: Vector3, caller_id: String, details: String) -> int:
    if call_type.is_empty() or caller_id.is_empty() or details.length() > 300: return -1
    var id := int(Time.get_unix_time_from_system() * 1000) + calls.size()
    calls.append({"id":id,"type":call_type,"position":[coords.x,coords.y,coords.z],"caller":caller_id,"details":details,"status":"open","unit":"","created":Time.get_datetime_string_from_system()})
    return id

static func accept_call(calls: Array, call_id: int, unit_id: String, allowed_types: Array) -> bool:
    if unit_id.is_empty(): return false
    for call in calls:
        if int(call.get("id", -1)) == call_id and call.get("status") == "open" and str(call.get("type")) in allowed_types:
            call["status"] = "accepted"; call["unit"] = unit_id; return true
    return false

static func close_call(calls: Array, call_id: int, unit_id: String) -> bool:
    for call in calls:
        if int(call.get("id", -1)) == call_id and call.get("status") == "accepted" and call.get("unit") == unit_id:
            call["status"] = "closed"; call["closed"] = Time.get_datetime_string_from_system(); return true
    return false


## V46: service routing policy. Police sub-units remain police, not separate factions.
const FACTION_CALL_TYPES := {
    "police": ["police", "crime", "traffic", "security", "missing_person"],
    "army": ["military", "base_security", "convoy", "training"],
    "republican_guard": ["vip_protection", "government_security", "convoy"],
    "ems": ["medical", "injury", "fire", "rescue"],
    "mechanic": ["repair", "tow", "breakdown"],
    "taxi": ["transport", "taxi_pickup"],
}

static func allowed_call_types_for_faction(faction_id: String) -> Array:
    return FACTION_CALL_TYPES.get(faction_id, []).duplicate()

static func accept_faction_call(calls: Array, call_id: int, faction_id: String, unit_id: String) -> bool:
    var allowed := allowed_call_types_for_faction(faction_id)
    if allowed.is_empty():
        return false
    return accept_call(calls, call_id, unit_id, allowed)
