extends RefCounted
class_name WiseEconomyTransactions

# Deterministic validation helpers. Call from a trusted server in multiplayer;
# client-side checks alone are not an anti-cheat boundary.
static func validate_transfer(sender_id: String, recipient_id: String, amount: int, sender_balance: int, daily_remaining: int = 1000000) -> Dictionary:
    if sender_id.strip_edges().is_empty() or recipient_id.strip_edges().is_empty():
        return {"ok": false, "reason": "missing_account"}
    if sender_id == recipient_id:
        return {"ok": false, "reason": "same_account"}
    if amount <= 0 or amount > 10000000:
        return {"ok": false, "reason": "invalid_amount"}
    if amount > sender_balance:
        return {"ok": false, "reason": "insufficient_funds"}
    if amount > daily_remaining:
        return {"ok": false, "reason": "daily_limit"}
    return {"ok": true, "amount": amount}

static func apply_transfer(accounts: Dictionary, sender_id: String, recipient_id: String, amount: int, daily_remaining: int = 1000000) -> Dictionary:
    if not accounts.has(sender_id) or not accounts.has(recipient_id):
        return {"ok": false, "reason": "account_not_found"}
    var sender: Dictionary = accounts[sender_id]
    var recipient: Dictionary = accounts[recipient_id]
    var check := validate_transfer(sender_id, recipient_id, amount, int(sender.get("bank", 0)), daily_remaining)
    if not check.ok:
        return check
    # Validate everything before mutating either balance.
    sender["bank"] = int(sender.bank) - amount
    recipient["bank"] = int(recipient.get("bank", 0)) + amount
    accounts[sender_id] = sender
    accounts[recipient_id] = recipient
    return {"ok": true, "amount": amount, "sender_balance": int(sender.bank), "recipient_balance": int(recipient.bank)}

static func validate_purchase(price: int, cash: int, bank: int, use_bank: bool = false) -> Dictionary:
    if price <= 0 or price > 100000000:
        return {"ok": false, "reason": "invalid_price"}
    var balance := bank if use_bank else cash
    if balance < price:
        return {"ok": false, "reason": "insufficient_funds"}
    return {"ok": true, "price": price, "remaining": balance - price}
