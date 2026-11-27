extends Node

# Local prototype state only. This is NOT a secure multiplayer/server economy.
const SAVE_PATH := "user://wise_city_save.json"
var profile := {"name":"Citizen", "cash":2500, "bank":10000, "job":"Unemployed", "faction":"Civilian", "rank":0, "police_rank":0, "police_unit":"", "police_on_duty":false, "leadership_role":"", "irc_badge":"", "police_on_leave":false, "leave_ends_at":0, "level":1, "xp":0, "last_spawn":[0.0,0.15,8.0], "owned_vehicles":[], "properties":[], "inventory":[], "wanted":0, "jail_seconds":0, "first_deposit_done":false}
var audit_log: Array[Dictionary] = []
var settings := {"look_sensitivity":1.0,"weapon_sensitivity":1.0,"taser_sensitivity":1.0,"graphics":"Balanced","language":"ar"}
var auction := {"active":false,"vehicle_id":"","seller":"","current_bid":0,"highest_bidder":"","ends_at":0,"bids":[]}
var dispatch_calls: Array[Dictionary] = []
var chat_history: Array[Dictionary] = []

func _ready() -> void:
    load_local()

func load_local() -> void:
    if not FileAccess.file_exists(SAVE_PATH):
        return
    var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if file == null:
        return
    var parsed: Variant = JSON.parse_string(file.get_as_text())
    if parsed is Dictionary:
        if parsed.has("profile") and parsed.profile is Dictionary:
            for key in parsed.profile:
                profile[key] = parsed.profile[key]
        if parsed.has("settings") and parsed.settings is Dictionary:
            for key in parsed.settings:
                settings[key] = parsed.settings[key]

func save_local() -> bool:
    var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file == null:
        return false
    file.store_string(JSON.stringify({"profile":profile,"settings":settings}, "\t"))
    return true

func add_audit(action: String, target: String = "local_player", reason: String = "") -> void:
    audit_log.append({"time":Time.get_datetime_string_from_system(),"actor":str(profile.get("name","Citizen")),"target":target,"action":action,"reason":reason})
    if audit_log.size() > 500:
        audit_log.pop_front()

func earn_cash(amount: int, reason: String) -> bool:
    if amount <= 0 or amount > 1000000:
        return false
    profile.cash = int(profile.get("cash",0)) + amount
    add_audit("cash +" + str(amount), str(profile.name), reason)
    save_local()
    return true

func spend_cash(amount: int, reason: String) -> bool:
    if amount <= 0 or int(profile.get("cash",0)) < amount:
        return false
    profile.cash = int(profile.cash) - amount
    add_audit("cash -" + str(amount), str(profile.name), reason)
    save_local()
    return true

func deposit(amount: int) -> bool:
    if amount <= 0 or int(profile.cash) < amount:
        return false
    profile.cash = int(profile.cash) - amount
    profile.bank = int(profile.bank) + amount
    add_audit("deposit " + str(amount))
    save_local()
    return true

func withdraw(amount: int) -> bool:
    if amount <= 0 or int(profile.bank) < amount:
        return false
    profile.bank = int(profile.bank) - amount
    profile.cash = int(profile.cash) + amount
    add_audit("withdraw " + str(amount))
    save_local()
    return true

func set_job(job_name: String) -> void:
    profile.job = job_name
    add_audit("job changed", str(profile.name), job_name)
    save_local()

func apply_faction(faction_name: String) -> void:
    # SWAT is a Police unit, not an independent faction. Civil Protection is intentionally omitted.
    var allowed := ["Civilian", "Police", "Army", "Republican Guard", "EMS", "Mechanic", "Taxi", "Media", "Government", "Gang"]
    if faction_name not in allowed:
        return
    profile.faction = faction_name
    add_audit("faction selected", str(profile.name), faction_name)
    save_local()

func create_dispatch(kind: String, location: Vector3, details: String) -> int:
    var call_id := dispatch_calls.size() + 1
    dispatch_calls.append({"id":call_id,"type":kind,"location":[location.x,location.y,location.z],"details":details,"status":"open","created":Time.get_datetime_string_from_system(),"accepted_by":""})
    add_audit("dispatch created", str(call_id), kind)
    return call_id

func accept_dispatch(call_id: int, unit_name: String) -> bool:
    for call in dispatch_calls:
        if int(call.id) == call_id and call.status == "open":
            call.status = "accepted"
            call.accepted_by = unit_name
            add_audit("dispatch accepted", str(call_id), unit_name)
            return true
    return false

func close_dispatch(call_id: int, unit_name: String) -> bool:
    for call in dispatch_calls:
        if int(call.id) == call_id and call.status == "accepted" and call.accepted_by == unit_name:
            call.status = "closed"
            add_audit("dispatch closed", str(call_id), unit_name)
            return true
    return false

func add_chat(channel: String, sender: String, message: String) -> void:
    if message.strip_edges().is_empty() or message.length() > 350:
        return
    chat_history.append({"channel":channel,"sender":sender,"message":message,"time":Time.get_datetime_string_from_system()})
    if chat_history.size() > 300:
        chat_history.pop_front()

func start_auction(vehicle_id: String, seller: String, starting_bid: int, duration_seconds: int) -> bool:
    if bool(auction.active) or vehicle_id.is_empty() or starting_bid < 1 or duration_seconds < 60:
        return false
    auction = {"active":true,"vehicle_id":vehicle_id,"seller":seller,"current_bid":starting_bid,"highest_bidder":"","ends_at":Time.get_unix_time_from_system()+duration_seconds,"bids":[]}
    add_audit("auction started", vehicle_id, seller)
    return true

func place_auction_bid(bidder: String, amount: int, minimum_increment: int = 100) -> bool:
    if not bool(auction.active) or bidder == str(auction.seller) or Time.get_unix_time_from_system() >= int(auction.ends_at):
        return false
    var minimum := int(auction.current_bid) if str(auction.highest_bidder).is_empty() else int(auction.current_bid) + minimum_increment
    if amount < minimum:
        return false
    auction.current_bid = amount
    auction.highest_bidder = bidder
    auction.bids.append({"bidder":bidder,"amount":amount,"time":Time.get_datetime_string_from_system()})
    add_audit("auction bid", str(auction.vehicle_id), bidder + ":" + str(amount))
    return true

func finish_auction() -> Dictionary:
    if not bool(auction.active) or Time.get_unix_time_from_system() < int(auction.ends_at):
        return {}
    auction.active = false
    var result := {"vehicle_id":auction.vehicle_id,"seller":auction.seller,"winner":auction.highest_bidder,"price":auction.current_bid}
    add_audit("auction finished", str(auction.vehicle_id), JSON.stringify(result))
    return result

func admin_action(actor: String, target: String, action: String, reason: String) -> bool:
    # Local demo permission only. Production admin authority MUST be verified by a trusted server.
    if actor != "walid om" or reason.strip_edges().is_empty():
        return false
    add_audit("ADMIN " + action, target, reason)
    return true
