extends Node
## Local vehicle ownership prototype. Production ownership must be validated atomically by server.
signal vehicle_changed(vehicle: Dictionary)
var vehicles: Dictionary = {}
var next_id := 1000
const CLASSES := ["Economy","Family","Luxury","Sports","SUV","Offroad","Pickup","Electric","Motorcycle","Taxi","Bus","Truck","Delivery","Police","SWAT","Ambulance","Army","Republican Guard","Armored"]
func register_vehicle(owner_id: String, model_id: String, vehicle_class: String, price: int) -> String:
    if owner_id.is_empty() or model_id.is_empty() or price < 0 or not CLASSES.has(vehicle_class): return ""
    var id := "WC-" + str(next_id)
    next_id += 1
    var record := {"id":id,"owner_id":owner_id,"model_id":model_id,"class":vehicle_class,"price":price,"fuel":100.0,"health":100.0,"locked":true,"stored":true,"plate":"WC" + str(next_id),"created":Time.get_datetime_string_from_system()}
    vehicles[id] = record
    vehicle_changed.emit(record.duplicate(true))
    return id
func transfer_vehicle(vehicle_id: String, current_owner: String, new_owner: String) -> bool:
    if not vehicles.has(vehicle_id) or new_owner.is_empty(): return false
    var v: Dictionary = vehicles[vehicle_id]
    if str(v.owner_id) != current_owner: return false
    v.owner_id = new_owner
    v.stored = true
    v.locked = true
    vehicle_changed.emit(v.duplicate(true))
    return true
func set_vehicle_condition(vehicle_id: String, fuel: float, health: float) -> bool:
    if not vehicles.has(vehicle_id): return false
    var v: Dictionary = vehicles[vehicle_id]
    v.fuel = clampf(fuel, 0.0, 100.0)
    v.health = clampf(health, 0.0, 100.0)
    return true
func get_owned(owner_id: String) -> Array[Dictionary]:
    var out: Array[Dictionary] = []
    for v in vehicles.values():
        if str(v.owner_id) == owner_id: out.append(v.duplicate(true))
    return out
