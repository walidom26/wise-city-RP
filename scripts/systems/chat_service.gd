extends Node
## Local chat formatting/rate guard. A production server must enforce proximity and permissions.
signal message_created(message: Dictionary)
var history: Array[Dictionary] = []
var last_sent_at: Dictionary = {}
const MAX_LENGTH := 350
const MIN_INTERVAL := 0.7
func send_message(account_id: String, display_name: String, channel: String, body: String, position: Vector3 = Vector3.ZERO) -> bool:
    var clean := body.strip_edges()
    var now := Time.get_ticks_msec() / 1000.0
    if account_id.is_empty() or clean.is_empty() or clean.length() > MAX_LENGTH: return false
    if now - float(last_sent_at.get(account_id, -100.0)) < MIN_INTERVAL: return false
    if channel not in ["local","public","police","swat","army","guard","ems","gang","trade","friends"]: return false
    var item := {"account_id":account_id,"name":display_name,"channel":channel,"body":clean,"position":[position.x,position.y,position.z],"time":Time.get_datetime_string_from_system()}
    history.push_back(item)
    if history.size() > 500: history.pop_front()
    last_sent_at[account_id] = now
    message_created.emit(item)
    return true
