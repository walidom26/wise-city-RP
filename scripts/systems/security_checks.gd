extends RefCounted
class_name WiseSecurityChecks

static func valid_money_amount(amount: int) -> bool:
    return amount > 0 and amount <= 10000000

static func valid_chat(message: String) -> bool:
    var clean := message.strip_edges()
    return not clean.is_empty() and clean.length() <= 350

static func can_transfer(sender_balance: int, amount: int, recipient_id: String, sender_id: String) -> bool:
    return amount > 0 and amount <= sender_balance and not recipient_id.is_empty() and recipient_id != sender_id

static func is_valid_player_name(value: String) -> bool:
    return value.length() >= 3 and value.length() <= 24 and value.find(" ") >= 0
