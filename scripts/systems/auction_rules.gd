extends RefCounted
class_name WiseAuctionRules

static func validate_listing(vehicle_id: String, seller_id: String, owned_vehicle_ids: Array, starting_bid: int, duration: int) -> Dictionary:
    if vehicle_id.is_empty() or seller_id.is_empty(): return {"ok":false,"reason":"invalid_identity"}
    if not vehicle_id in owned_vehicle_ids: return {"ok":false,"reason":"not_owned"}
    if starting_bid < 100 or duration < 60 or duration > 604800: return {"ok":false,"reason":"invalid_terms"}
    return {"ok":true}

static func minimum_next_bid(current_bid: int, has_bidder: bool, increment: int = 100) -> int:
    return current_bid + increment if has_bidder else current_bid

static func may_bid(seller_id: String, bidder_id: String, amount: int, minimum: int, now_unix: int, end_unix: int) -> bool:
    return not seller_id.is_empty() and not bidder_id.is_empty() and seller_id != bidder_id and amount >= minimum and now_unix < end_unix
