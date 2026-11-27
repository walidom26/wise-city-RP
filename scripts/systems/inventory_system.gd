extends RefCounted
class_name WiseInventory

static func add_item(inventory: Array, item_id: String, quantity: int, max_stack: int = 99) -> bool:
    if item_id.is_empty() or quantity <= 0 or quantity > 1000: return false
    for entry in inventory:
        if entry is Dictionary and str(entry.get("id", "")) == item_id:
            var next_amount := int(entry.get("quantity", 0)) + quantity
            if next_amount > max_stack: return false
            entry["quantity"] = next_amount
            return true
    if quantity > max_stack: return false
    inventory.append({"id":item_id,"quantity":quantity})
    return true

static func remove_item(inventory: Array, item_id: String, quantity: int) -> bool:
    if quantity <= 0: return false
    for i in range(inventory.size()):
        var entry = inventory[i]
        if str(entry.get("id", "")) == item_id and int(entry.get("quantity", 0)) >= quantity:
            entry["quantity"] = int(entry["quantity"]) - quantity
            if int(entry["quantity"]) == 0: inventory.remove_at(i)
            return true
    return false
