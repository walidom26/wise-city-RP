extends RefCounted
class_name WiseVehicleOwnership

static func can_list_for_sale(vehicle: Dictionary, seller_id: String) -> bool:
    return not seller_id.is_empty() and str(vehicle.get("owner_id", "")) == seller_id and not bool(vehicle.get("listed", false)) and not bool(vehicle.get("impounded", false))

static func validate_sale(vehicle: Dictionary, seller_id: String, buyer_id: String, price: int, buyer_cash: int) -> Dictionary:
    if not can_list_for_sale(vehicle, seller_id):
        return {"ok": false, "reason": "seller_not_owner_or_unavailable"}
    if buyer_id.is_empty() or buyer_id == seller_id:
        return {"ok": false, "reason": "invalid_buyer"}
    if price < 1 or price > 100000000:
        return {"ok": false, "reason": "invalid_price"}
    if buyer_cash < price:
        return {"ok": false, "reason": "insufficient_funds"}
    return {"ok": true, "price": price, "seller_id": seller_id, "buyer_id": buyer_id}

static func transfer_owner(vehicle: Dictionary, seller_id: String, buyer_id: String) -> Dictionary:
    if str(vehicle.get("owner_id", "")) != seller_id or seller_id == buyer_id or buyer_id.is_empty():
        return {"ok": false, "reason": "ownership_conflict"}
    vehicle["owner_id"] = buyer_id
    vehicle["listed"] = false
    vehicle["sale_history"] = vehicle.get("sale_history", [])
    vehicle.sale_history.append({"from": seller_id, "to": buyer_id, "time": Time.get_datetime_string_from_system()})
    return {"ok": true, "vehicle": vehicle}
