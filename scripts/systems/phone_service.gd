extends Node
## Offline phone prototype; real calls/push messages require backend services.
signal notification_added(item: Dictionary)
var contacts: Array[Dictionary] = []
var messages: Array[Dictionary] = []
var blocked_ids: Array[String] = []
var notifications: Array[Dictionary] = []
var next_message_id := 1
func add_contact(contact_id: String, display_name: String, number: String) -> bool:
    if contact_id.is_empty() or display_name.strip_edges().is_empty(): return false
    for c in contacts:
        if str(c.id) == contact_id: return false
    contacts.append({"id":contact_id, "name":display_name.strip_edges(), "number":number})
    return true
func block_contact(contact_id: String) -> void:
    if not blocked_ids.has(contact_id): blocked_ids.append(contact_id)
func unblock_contact(contact_id: String) -> void:
    blocked_ids.erase(contact_id)
func send_local_message(from_id: String, to_id: String, body: String) -> bool:
    var clean := body.strip_edges()
    if clean.is_empty() or clean.length() > 500 or blocked_ids.has(from_id): return false
    messages.append({"id":next_message_id,"from":from_id,"to":to_id,"body":clean,"time":Time.get_datetime_string_from_system(),"delivered":true})
    next_message_id += 1
    return true
func notify(kind: String, title: String, body: String) -> void:
    var item := {"kind":kind,"title":title,"body":body,"time":Time.get_datetime_string_from_system(),"read":false}
    notifications.push_front(item)
    if notifications.size() > 100: notifications.pop_back()
    notification_added.emit(item)
func mark_all_read() -> void:
    for n in notifications: n.read = true
