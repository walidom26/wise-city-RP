extends RefCounted
class_name WisePropertySystem

static func purchase(property: Dictionary, buyer_id: String, cash: int) -> Dictionary:
    if buyer_id.is_empty() or bool(property.get("owned", false)): return {"ok":false,"reason":"unavailable"}
    var price := int(property.get("price", 0))
    if price <= 0 or cash < price: return {"ok":false,"reason":"insufficient_funds"}
    property["owned"] = true
    property["owner_id"] = buyer_id
    property["keys"] = [buyer_id]
    return {"ok":true,"price":price,"cash_after":cash-price}

static func can_enter(property: Dictionary, player_id: String) -> bool:
    if not bool(property.get("owned", false)): return bool(property.get("public_access", false))
    return player_id in property.get("keys", [])
