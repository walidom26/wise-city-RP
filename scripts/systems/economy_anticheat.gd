extends Node
class_name EconomyAntiCheat

signal transaction_processed(tx_id: String, success: bool, message: String)
signal suspicious_activity(player_id: int, activity_type: String, severity: int, details: Dictionary)
signal economy_wipe_scheduled(wipe_type: String, scheduled_at: int)
signal price_updated(item_id: String, old_price: int, new_price: int, reason: String)

## Item database with dynamic pricing
const ITEMS: Dictionary = {
	# Weapons
	"pistol_standard": {"base_price": 1200, "category": "weapon", "max_stock": 50, "price_elasticity": 0.3, "min_price": 800, "max_price": 2000},
	"pistol_tactical": {"base_price": 2500, "category": "weapon", "max_stock": 30, "price_elasticity": 0.25, "min_price": 1800, "max_price": 4000},
	"rifle_assault": {"base_price": 8000, "category": "weapon", "max_stock": 20, "price_elasticity": 0.2, "min_price": 6000, "max_price": 12000},
	"rifle_tactical": {"base_price": 12000, "category": "weapon", "max_stock": 15, "price_elasticity": 0.15, "min_price": 9000, "max_price": 18000},
	"smg_compact": {"base_price": 5000, "category": "weapon", "max_stock": 25, "price_elasticity": 0.25, "min_price": 3500, "max_price": 7500},
	"shotgun_pump": {"base_price": 4500, "category": "weapon", "max_stock": 20, "price_elasticity": 0.3, "min_price": 3000, "max_price": 6500},
	"sniper_bolt": {"base_price": 25000, "category": "weapon", "max_stock": 5, "price_elasticity": 0.1, "min_price": 20000, "max_price": 40000},
	"taser_x26": {"base_price": 800, "category": "weapon", "max_stock": 40, "price_elasticity": 0.4, "min_price": 500, "max_price": 1200},
	"baton": {"base_price": 300, "category": "weapon", "max_stock": 100, "price_elasticity": 0.5, "min_price": 200, "max_price": 500},
	"knife_tactical": {"base_price": 500, "category": "weapon", "max_stock": 60, "price_elasticity": 0.4, "min_price": 300, "max_price": 800},
	
	# Ammo
	"ammo_9mm": {"base_price": 15, "category": "ammo", "max_stock": 5000, "price_elasticity": 0.6, "min_price": 10, "max_price": 30},
	"ammo_556": {"base_price": 25, "category": "ammo", "max_stock": 3000, "price_elasticity": 0.5, "min_price": 15, "max_price": 50},
	"ammo_762": {"base_price": 40, "category": "ammo", "max_stock": 2000, "price_elasticity": 0.4, "min_price": 25, "max_price": 80},
	"ammo_12ga": {"base_price": 30, "category": "ammo", "max_stock": 1500, "price_elasticity": 0.5, "min_price": 20, "max_price": 60},
	"ammo_taser": {"base_price": 50, "category": "ammo", "max_stock": 500, "price_elasticity": 0.3, "min_price": 35, "max_price": 100},
	
	# Armor
	"vest_light": {"base_price": 1500, "category": "armor", "max_stock": 100, "price_elasticity": 0.3, "min_price": 1000, "max_price": 2500},
	"vest_tactical": {"base_price": 3500, "category": "armor", "max_stock": 50, "price_elasticity": 0.25, "min_price": 2500, "max_price": 5000},
	"vest_heavy": {"base_price": 6000, "category": "armor", "max_stock": 20, "price_elasticity": 0.2, "min_price": 4500, "max_price": 9000},
	"vest_ballistic": {"base_price": 12000, "category": "armor", "max_stock": 10, "price_elasticity": 0.15, "min_price": 9000, "max_price": 20000},
	"riot_gear": {"base_price": 4000, "category": "armor", "max_stock": 30, "price_elasticity": 0.3, "min_price": 2800, "max_price": 6000},
	
	# Medical
	"bandage": {"base_price": 20, "category": "medical", "max_stock": 2000, "price_elasticity": 0.7, "min_price": 10, "max_price": 50},
	"medkit_basic": {"base_price": 150, "category": "medical", "max_stock": 500, "price_elasticity": 0.5, "min_price": 100, "max_price": 300},
	"medkit_advanced": {"base_price": 500, "category": "medical", "max_stock": 200, "price_elasticity": 0.4, "min_price": 350, "max_price": 800},
	"defibrillator": {"base_price": 5000, "category": "medical", "max_stock": 20, "price_elasticity": 0.2, "min_price": 3500, "max_price": 8000},
	"drug_kit_basic": {"base_price": 300, "category": "medical", "max_stock": 300, "price_elasticity": 0.5, "min_price": 200, "max_price": 500},
	"drug_kit_advanced": {"base_price": 800, "category": "medical", "max_stock": 150, "price_elasticity": 0.4, "min_price": 550, "max_price": 1200},
	
	# Vehicle parts
	"engine_level1": {"base_price": 5000, "category": "vehicle_part", "max_stock": 50, "price_elasticity": 0.2, "min_price": 3500, "max_price": 8000},
	"engine_level2": {"base_price": 12000, "category": "vehicle_part", "max_stock": 30, "price_elasticity": 0.15, "min_price": 8500, "max_price": 18000},
	"engine_level3": {"base_price": 25000, "category": "vehicle_part", "max_stock": 15, "price_elasticity": 0.1, "min_price": 18000, "max_price": 40000},
	"brake_level1": {"base_price": 2000, "category": "vehicle_part", "max_stock": 80, "price_elasticity": 0.25, "min_price": 1400, "max_price": 3500},
	"brake_level2": {"base_price": 5000, "category": "vehicle_part", "max_stock": 50, "price_elasticity": 0.2, "min_price": 3500, "max_price": 8000},
	"brake_level3": {"base_price": 10000, "category": "vehicle_part", "max_stock": 30, "price_elasticity": 0.15, "min_price": 7000, "max_price": 15000},
	"suspension_level1": {"base_price": 3000, "category": "vehicle_part", "max_stock": 60, "price_elasticity": 0.25, "min_price": 2000, "max_price": 5000},
	"suspension_level2": {"base_price": 7000, "category": "vehicle_part", "max_stock": 40, "price_elasticity": 0.2, "min_price": 5000, "max_price": 11000},
	"suspension_level3": {"base_price": 15000, "category": "vehicle_part", "max_stock": 20, "price_elasticity": 0.15, "min_price": 10000, "max_price": 25000},
	"tire_sport": {"base_price": 800, "category": "vehicle_part", "max_stock": 200, "price_elasticity": 0.4, "min_price": 500, "max_price": 1500},
	"tire_offroad": {"base_price": 1000, "category": "vehicle_part", "max_stock": 150, "price_elasticity": 0.4, "min_price": 700, "max_price": 1800},
	"tire_armored": {"base_price": 2500, "category": "vehicle_part", "max_stock": 80, "price_elasticity": 0.3, "min_price": 1800, "max_price": 4000},
	
	# Fuel
	"fuel_regular": {"base_price": 5, "category": "fuel", "max_stock": 10000, "price_elasticity": 0.8, "min_price": 3, "max_price": 12},
	"fuel_premium": {"base_price": 8, "category": "fuel", "max_stock": 5000, "price_elasticity": 0.7, "min_price": 5, "max_price": 18},
	"fuel_diesel": {"base_price": 6, "category": "fuel", "max_stock": 8000, "price_elasticity": 0.75, "min_price": 4, "max_price": 14},
	
	# Properties
	"apartment_small": {"base_price": 50000, "category": "property", "max_stock": 100, "price_elasticity": 0.1, "min_price": 40000, "max_price": 80000},
	"apartment_medium": {"base_price": 120000, "category": "property", "max_stock": 50, "price_elasticity": 0.08, "min_price": 90000, "max_price": 180000},
	"house_standard": {"base_price": 250000, "category": "property", "max_stock": 30, "price_elasticity": 0.06, "min_price": 200000, "max_price": 400000},
	"house_luxury": {"base_price": 600000, "category": "property", "max_stock": 10, "price_elasticity": 0.05, "min_price": 500000, "max_price": 1000000},
	"business_small": {"base_price": 150000, "category": "property", "max_stock": 20, "price_elasticity": 0.08, "min_price": 120000, "max_price": 250000},
	"business_large": {"base_price": 500000, "category": "property", "max_stock": 5, "price_elasticity": 0.05, "min_price": 400000, "max_price": 800000},
}

## Transaction limits (anti-cheat)
const TRANSACTION_LIMITS: Dictionary = {
	"cash_transfer": {"per_transaction": 50000, "per_hour": 200000, "per_day": 1000000},
	"bank_transfer": {"per_transaction": 100000, "per_hour": 500000, "per_day": 2000000},
	"item_purchase": {"per_transaction": 100000, "per_hour": 300000, "per_day": 1500000},
	"vehicle_purchase": {"per_transaction": 500000, "per_hour": 1000000, "per_day": 3000000},
	"property_purchase": {"per_transaction": 2000000, "per_hour": 2000000, "per_day": 5000000},
	"auction_bid": {"per_transaction": 1000000, "per_hour": 2000000, "per_day": 5000000},
	"salary_claim": {"per_transaction": 10000, "per_hour": 10000, "per_day": 50000},
}

## Suspicious activity thresholds
const SUSPICIOUS_THRESHOLDS: Dictionary = {
	"rapid_transactions": {"count": 10, "window_seconds": 60, "severity": 3},
	"large_transactions": {"amount": 100000, "count": 3, "window_seconds": 3600, "severity": 4},
	"round_numbers": {"count": 5, "window_seconds": 300, "severity": 2},
	"new_account_large_tx": {"account_age_hours": 24, "amount": 10000, "severity": 5},
	"same_amount_repeated": {"count": 4, "window_seconds": 600, "severity": 3},
	"cross_faction_transfer": {"amount": 5000, "severity": 3},
	"auction_sniping": {"last_seconds": 5, "count": 3, "severity": 3},
	"impossible_earnings": {"max_per_hour": 200000, "severity": 5},
}

var _market_data: Dictionary = {} # item_id -> {current_price, stock, volume_24h, buy_orders, sell_orders, price_history}
var _player_wallets: Dictionary = {} # player_id -> {cash, bank, transaction_history, suspicious_flags, last_suspicious_check}
var _transaction_log: Array = [] # Recent transactions for audit
var _audit_log: Array = [] # Immutable audit trail
var _price_update_timer: float = 0.0
var _wipe_schedule: Dictionary = {}
var _global_economy_stats: Dictionary = {"total_cash": 0, "total_bank": 0, "velocity_24h": 0, "inflation_rate": 0.0}

func _ready() -> void:
	_initialize_market()
	_price_update_timer = 300.0 # 5 minutes

func _initialize_market() -> void:
	for item_id, item_data in ITEMS:
		_market_data[item_id] = {
			"current_price": item_data.base_price,
			"base_price": item_data.base_price,
			"stock": item_data.max_stock,
			"max_stock": item_data.max_stock,
			"volume_24h": 0,
			"buy_orders": [],
			"sell_orders": [],
			"price_history": [item_data.base_price],
			"last_updated": Time.get_unix_time_from_system(),
			"demand_factor": 1.0,
			"supply_factor": 1.0,
		}

func _process(delta: float) -> void:
	_price_update_timer -= delta
	if _price_update_timer <= 0.0:
		_update_market_prices()
		_price_update_timer = 300.0
	
	# Clean old transaction history (keep 10000)
	if _transaction_log.size() > 10000:
		_transaction_log = _transaction_log.slice(-10000)

## Public API

func initialize_player_wallet(player_id: int, starting_cash: int = 2500, starting_bank: int = 10000) -> void:
	_player_wallets[player_id] = {
		"cash": starting_cash,
		"bank": starting_bank,
		"transaction_history": [],
		"suspicious_flags": [],
		"last_suspicious_check": Time.get_unix_time_from_system(),
		"total_earned": 0,
		"total_spent": 0,
		"hourly_earnings": {},
		"known_associates": [], # For cross-faction detection
	}

func get_wallet(player_id: int) -> Dictionary:
	return _player_wallets.get(player_id, {}).duplicate(true)

func get_market_price(item_id: String) -> int:
	var data = _market_data.get(item_id)
	if not data:
		return ITEMS.get(item_id, {}).get("base_price", 0)
	return data.current_price

func get_market_data(item_id: String) -> Dictionary:
	return _market_data.get(item_id, {}).duplicate(true)

func can_afford(player_id: int, amount: int, use_bank: bool = false) -> bool:
	var wallet = _player_wallets.get(player_id)
	if not wallet:
		return false
	return (use_bank ? wallet.bank : wallet.cash) >= amount

func transfer_cash(from_id: int, to_id: int, amount: int, reason: String = "", metadata: Dictionary = {}) -> Dictionary:
	return _process_transfer(from_id, to_id, amount, "cash", reason, metadata)

func transfer_bank(from_id: int, to_id: int, amount: int, reason: String = "", metadata: Dictionary = {}) -> Dictionary:
	return _process_transfer(from_id, to_id, amount, "bank", reason, metadata)

func _process_transfer(from_id: int, to_id: int, amount: int, account_type: String, reason: String, metadata: Dictionary) -> Dictionary:
	# Validation
	if from_id == to_id:
		return {"success": false, "error": "self_transfer"}
	
	if amount <= 0:
		return {"success": false, "error": "invalid_amount"}
	
	var from_wallet = _player_wallets.get(from_id)
	var to_wallet = _player_wallets.get(to_id)
	
	if not from_wallet or not to_wallet:
		return {"success": false, "error": "wallet_not_found"}
	
	# Check limits
	var limit_key = account_type + "_transfer"
	var limits = TRANSACTION_LIMITS.get(limit_key, {})
	if not _check_transaction_limits(from_id, amount, limits, account_type):
		return {"success": false, "error": "limit_exceeded"}
	
	# Check balance
	var from_balance = from_wallet[account_type]
	if from_balance < amount:
		return {"success": false, "error": "insufficient_funds"}
	
	# Anti-cheat checks
	var suspicious = _check_suspicious_activity(from_id, to_id, amount, account_type, reason)
	if suspicious.severity >= 5:
		# Block critical suspicious activity
		_flag_suspicious(from_id, suspicious.type, suspicious.severity, suspicious.details)
		return {"success": false, "error": "blocked_suspicious", "details": suspicious.details}
	
	# Process transfer
	from_wallet[account_type] -= amount
	to_wallet[account_type] += amount
	
	# Record transaction
	var tx_id = _generate_tx_id()
	var timestamp = Time.get_unix_time_from_system()
	
	var transaction: Dictionary = {
		"id": tx_id,
		"type": "transfer",
		"from": from_id,
		"to": to_id,
		"amount": amount,
		"account": account_type,
		"reason": reason,
		"metadata": metadata,
		"timestamp": timestamp,
		"suspicious_score": suspicious.severity,
	}
	
	_transaction_log.append(transaction)
	
	# Add to player history
	from_wallet.transaction_history.append({"tx_id": tx_id, "type": "sent", "amount": amount, "to": to_id, "timestamp": timestamp})
	to_wallet.transaction_history.append({"tx_id": tx_id, "type": "received", "amount": amount, "from": from_id, "timestamp": timestamp})
	
	# Trim history
	if from_wallet.transaction_history.size() > 1000:
		from_wallet.transaction_history = from_wallet.transaction_history.slice(-1000)
	if to_wallet.transaction_history.size() > 1000:
		to_wallet.transaction_history = to_wallet.transaction_history.slice(-1000)
	
	# Update stats
	from_wallet.total_spent += amount
	to_wallet.total_earned += amount
	
	# Update hourly earnings
	var hour_key = str(timestamp / 3600)
	from_wallet.hourly_earnings[hour_key] = from_wallet.hourly_earnings.get(hour_key, 0) - amount
	to_wallet.hourly_earnings[hour_key] = to_wallet.hourly_earnings.get(hour_key, 0) + amount
	
	# Audit log (immutable)
	_audit_log.append(transaction.duplicate(true))
	
	# Flag if suspicious but not blocking
	if suspicious.severity >= 3:
		_flag_suspicious(from_id, suspicious.type, suspicious.severity, suspicious.details)
	
	transaction_processed.emit(tx_id, true, "Transfer completed")
	return {"success": true, "tx_id": tx_id, "new_balance": from_wallet[account_type]}

func purchase_item(player_id: int, item_id: String, quantity: int = 1, use_bank: bool = false) -> Dictionary:
	var item_data = ITEMS.get(item_id)
	if not item_data:
		return {"success": false, "error": "invalid_item"}
	
	var market_data = _market_data.get(item_id)
	if not market_data:
		return {"success": false, "error": "item_not_in_market"}
	
	if market_data.stock < quantity:
		return {"success": false, "error": "out_of_stock"}
	
	var unit_price = market_data.current_price
	var total_cost = unit_price * quantity
	
	var wallet = _player_wallets.get(player_id)
	if not wallet:
		return {"success": false, "error": "wallet_not_found"}
	
	# Check limits
	var limits = TRANSACTION_LIMITS.item_purchase
	if not _check_transaction_limits(player_id, total_cost, limits, use_bank ? "bank" : "cash"):
		return {"success": false, "error": "limit_exceeded"}
	
	var account_type = use_bank ? "bank" : "cash"
	if wallet[account_type] < total_cost:
		return {"success": false, "error": "insufficient_funds"}
	
	# Process purchase
	wallet[account_type] -= total_cost
	market_data.stock -= quantity
	market_data.volume_24h += quantity
	market_data.demand_factor = min(2.0, market_data.demand_factor + 0.02 * quantity)
	
	# Record
	var tx_id = _generate_tx_id()
	var timestamp = Time.get_unix_time_from_system()
	
	var transaction: Dictionary = {
		"id": tx_id,
		"type": "purchase",
		"player": player_id,
		"item": item_id,
		"quantity": quantity,
		"unit_price": unit_price,
		"total": total_cost,
		"account": account_type,
		"timestamp": timestamp,
	}
	
	_transaction_log.append(transaction)
	wallet.transaction_history.append({"tx_id": tx_id, "type": "purchase", "item": item_id, "quantity": quantity, "cost": total_cost, "timestamp": timestamp})
	wallet.total_spent += total_cost
	
	# Update market
	_update_item_price(item_id)
	
	transaction_processed.emit(tx_id, true, "Purchase completed")
	return {"success": true, "tx_id": tx_id, "item": item_id, "quantity": quantity, "total": total_cost, "new_balance": wallet[account_type]}

func sell_item(player_id: int, item_id: String, quantity: int = 1, deposit_to_bank: bool = true) -> Dictionary:
	var item_data = ITEMS.get(item_id)
	if not item_data:
		return {"success": false, "error": "invalid_item"}
	
	var market_data = _market_data.get(item_id)
	if not market_data:
		return {"success": false, "error": "item_not_in_market"}
	
	if market_data.stock >= market_data.max_stock:
		return {"success": false, "error": "market_full"}
	
	# Sell at 70% of current price
	var unit_price = int(market_data.current_price * 0.7)
	var total_revenue = unit_price * quantity
	
	# Check daily sell limit
	var limits = TRANSACTION_LIMITS.item_purchase
	if not _check_transaction_limits(player_id, total_revenue, limits, "bank"):
		return {"success": false, "error": "limit_exceeded"}
	
	var wallet = _player_wallets.get(player_id)
	if not wallet:
		return {"success": false, "error": "wallet_not_found"}
	
	# Process sale
	wallet.bank += total_revenue
	market_data.stock += quantity
	market_data.volume_24h += quantity
	market_data.supply_factor = min(2.0, market_data.supply_factor + 0.02 * quantity)
	
	var tx_id = _generate_tx_id()
	var timestamp = Time.get_unix_time_from_system()
	
	var transaction: Dictionary = {
		"id": tx_id,
		"type": "sale",
		"player": player_id,
		"item": item_id,
		"quantity": quantity,
		"unit_price": unit_price,
		"total": total_revenue,
		"timestamp": timestamp,
	}
	
	_transaction_log.append(transaction)
	wallet.transaction_history.append({"tx_id": tx_id, "type": "sale", "item": item_id, "quantity": quantity, "revenue": total_revenue, "timestamp": timestamp})
	wallet.total_earned += total_revenue
	
	_update_item_price(item_id)
	
	transaction_processed.emit(tx_id, true, "Sale completed")
	return {"success": true, "tx_id": tx_id, "item": item_id, "quantity": quantity, "total": total_revenue, "new_balance": wallet.bank}

func _check_transaction_limits(player_id: int, amount: int, limits: Dictionary, account_type: String) -> bool:
	var wallet = _player_wallets.get(player_id)
	if not wallet:
		return false
	
	var now = Time.get_unix_time_from_system()
	var history = wallet.transaction_history
	
	# Per transaction
	if limits.has("per_transaction") and amount > limits.per_transaction:
		return false
	
	# Per hour
	if limits.has("per_hour"):
		var hour_ago = now - 3600
		var hour_total = 0
		for tx in history:
			if tx.timestamp > hour_ago and tx.type in ["sent", "purchase", "sale"]:
				hour_total += tx.get("amount", tx.get("cost", tx.get("revenue", 0)))
		if hour_total + amount > limits.per_hour:
			return false
	
	# Per day
	if limits.has("per_day"):
		var day_ago = now - 86400
		var day_total = 0
		for tx in history:
			if tx.timestamp > day_ago and tx.type in ["sent", "purchase", "sale"]:
				day_total += tx.get("amount", tx.get("cost", tx.get("revenue", 0)))
		if day_total + amount > limits.per_day:
			return false
	
	return true

func _check_suspicious_activity(from_id: int, to_id: int, amount: int, account_type: String, reason: String) -> Dictionary:
	var from_wallet = _player_wallets.get(from_id)
	var to_wallet = _player_wallets.get(to_id)
	var now = Time.get_unix_time_from_system()
	
	# Rapid transactions
	var rapid_window = now - SUSPICIOUS_THRESHOLDS.rapid_transactions.window_seconds
	var rapid_count = 0
	for tx in from_wallet.transaction_history:
		if tx.timestamp > rapid_window and tx.type == "sent":
			rapid_count += 1
	if rapid_count >= SUSPICIOUS_THRESHOLDS.rapid_transactions.count:
		return {"type": "rapid_transactions", "severity": SUSPICIOUS_THRESHOLDS.rapid_transactions.severity, "details": {"count": rapid_count}}
	
	# Large transactions
	if amount >= SUSPICIOUS_THRESHOLDS.large_transactions.amount:
		var large_window = now - SUSPICIOUS_THRESHOLDS.large_transactions.window_seconds
		var large_count = 0
		for tx in from_wallet.transaction_history:
			if tx.timestamp > large_window and tx.get("amount", 0) >= SUSPICIOUS_THRESHOLDS.large_transactions.amount:
				large_count += 1
		if large_count >= SUSPICIOUS_THRESHOLDS.large_transactions.count:
			return {"type": "large_transactions", "severity": SUSPICIOUS_THRESHOLDS.large_transactions.severity, "details": {"amount": amount, "count": large_count}}
	
	# Round numbers (money laundering indicator)
	if amount % 1000 == 0 and amount >= 5000:
		var round_window = now - SUSPICIOUS_THRESHOLDS.round_numbers.window_seconds
		var round_count = 0
		for tx in from_wallet.transaction_history:
			if tx.timestamp > round_window and tx.get("amount", 0) % 1000 == 0:
				round_count += 1
		if round_count >= SUSPICIOUS_THRESHOLDS.round_numbers.count:
			return {"type": "round_numbers", "severity": SUSPICIOUS_THRESHOLDS.round_numbers.severity, "details": {"amount": amount}}
	
	# New account large transfer
	var account_age = now - from_wallet.get("created_at", now)
	if account_age < SUSPICIOUS_THRESHOLDS.new_account_large_tx.account_age_hours * 3600:
		if amount >= SUSPICIOUS_THRESHOLDS.new_account_large_tx.amount:
			return {"type": "new_account_large_tx", "severity": SUSPICIOUS_THRESHOLDS.new_account_large_tx.severity, "details": {"account_age_hours": account_age / 3600, "amount": amount}}
	
	# Same amount repeated
	var same_window = now - SUSPICIOUS_THRESHOLDS.same_amount_repeated.window_seconds
	var same_count = 0
	for tx in from_wallet.transaction_history:
		if tx.timestamp > same_window and tx.get("amount", 0) == amount:
			same_count += 1
	if same_count >= SUSPICIOUS_THRESHOLDS.same_amount_repeated.count:
		return {"type": "same_amount_repeated", "severity": SUSPICIOUS_THRESHOLDS.same_amount_repeated.severity, "details": {"amount": amount, "count": same_count}}
	
	# Cross-faction transfer (would need faction data)
	# This is checked externally
	
	# Impossible earnings
	var hour_key = str(now / 3600)
	var hourly_earned = from_wallet.hourly_earnings.get(hour_key, 0)
	if hourly_earned > SUSPICIOUS_THRESHOLDS.impossible_earnings.max_per_hour:
		return {"type": "impossible_earnings", "severity": SUSPICIOUS_THRESHOLDS.impossible_earnings.severity, "details": {"hourly_earned": hourly_earned}}
	
	return {"type": "none", "severity": 0, "details": {}}

func _flag_suspicious(player_id: int, activity_type: String, severity: int, details: Dictionary) -> void:
	var wallet = _player_wallets.get(player_id)
	if not wallet:
		return
	
	var flag: Dictionary = {
		"type": activity_type,
		"severity": severity,
		"details": details,
		"timestamp": Time.get_unix_time_from_system(),
		"resolved": false,
	}
	
	wallet.suspicious_flags.append(flag)
	suspicious_activity.emit(player_id, activity_type, severity, details)
	
	# Auto-ban for critical
	if severity >= 5:
		# Would integrate with admin system
		pass

func _update_market_prices() -> void:
	var now = Time.get_unix_time_from_system()
	
	for item_id, market in _market_data:
		var item_data = ITEMS[item_id]
		
		# Calculate price based on supply/demand
		var demand = market.demand_factor
		var supply = market.supply_factor
		var stock_ratio = market.stock / market.max_stock
		
		# Base price elasticity
		var elasticity = item_data.price_elasticity
		
		# Price change
		var price_change = (demand - supply) * elasticity * 0.1
		price_change = clampf(price_change, -0.1, 0.1) # Max 10% per update
		
		var new_price = int(market.current_price * (1.0 + price_change))
		new_price = clampi(new_price, item_data.min_price, item_data.max_price)
		
		if new_price != market.current_price:
			var old_price = market.current_price
			market.current_price = new_price
			market.last_updated = now
			market.price_history.append(new_price)
			
			# Keep history manageable
			if market.price_history.size() > 1000:
				market.price_history = market.price_history.slice(-1000)
			
			price_updated.emit(item_id, old_price, new_price, "market_dynamics")
		
		# Decay demand/supply factors
		market.demand_factor = lerp(market.demand_factor, 1.0, 0.1)
		market.supply_factor = lerp(market.supply_factor, 1.0, 0.1)
		
		# Restock over time (slow)
		if market.stock < market.max_stock:
			var restock_rate = market.max_stock * 0.001 # 0.1% per update
			market.stock = min(market.max_stock, market.stock + restock_rate)
		
		# Reset 24h volume
		market.volume_24h = 0

func _update_item_price(item_id: String) -> void:
	var market = _market_data.get(item_id)
	if not market:
		return
	
	var item_data = ITEMS[item_id]
	var stock_ratio = market.stock / market.max_stock
	
	# Dynamic pricing based on stock
	if stock_ratio < 0.2:
		market.demand_factor = min(2.0, market.demand_factor + 0.1)
	elif stock_ratio > 0.8:
		market.supply_factor = min(2.0, market.supply_factor + 0.05)
	
	# Price will update on next market cycle

func _generate_tx_id() -> String:
	return "TX_" + str(Time.get_unix_time_from_system()) + "_" + str(randi_range(10000, 99999))

func get_transaction_history(player_id: int, limit: int = 50) -> Array[Dictionary]:
	var wallet = _player_wallets.get(player_id)
	if not wallet:
		return []
	return wallet.transaction_history.slice(-limit)

func get_suspicious_flags(player_id: int) -> Array[Dictionary]:
	var wallet = _player_wallets.get(player_id)
	if not wallet:
		return []
	return wallet.suspicious_flags.duplicate(true)

func resolve_suspicious_flag(player_id: int, flag_index: int, resolved_by: int, action: String) -> bool:
	var wallet = _player_wallets.get(player_id)
	if not wallet or flag_index >= wallet.suspicious_flags.size():
		return false
	
	wallet.suspicious_flags[flag_index].resolved = true
	wallet.suspicious_flags[flag_index].resolved_by = resolved_by
	wallet.suspicious_flags[flag_index].action = action
	wallet.suspicious_flags[flag_index].resolved_at = Time.get_unix_time_from_system()
	return true

## Wipe System

func schedule_wipe(wipe_type: String, scheduled_at: int, reason: String) -> void:
	_wipe_schedule[wipe_type] = {
		"type": wipe_type,
		"scheduled_at": scheduled_at,
		"reason": reason,
		"announced": false,
	}
	economy_wipe_scheduled.emit(wipe_type, scheduled_at)

func execute_wipe(wipe_type: String) -> Dictionary:
	var result = {"wiped": 0, "details": {}}
	
	match wipe_type:
		"cash_only":
			for player_id, wallet in _player_wallets:
				result.details[player_id] = wallet.cash
				wallet.cash = 0
				result.wiped += 1
		"bank_only":
			for player_id, wallet in _player_wallets:
				result.details[player_id] = wallet.bank
				wallet.bank = 0
				result.wiped += 1
		"full_wipe":
			for player_id, wallet in _player_wallets:
				result.details[player_id] = {"cash": wallet.cash, "bank": wallet.bank}
				wallet.cash = 2500
				wallet.bank = 10000
				wallet.total_earned = 0
				wallet.total_spent = 0
				result.wiped += 1
		"items_only":
			# Would need inventory system integration
			pass
		"market_reset":
			_initialize_market()
			result.wiped = _market_data.size()
	
	_wipe_schedule.erase(wipe_type)
	return result

func get_economy_stats() -> Dictionary:
	var total_cash = 0
	var total_bank = 0
	var active_players = 0
	
	for wallet in _player_wallets.values():
		total_cash += wallet.cash
		total_bank += wallet.bank
		if wallet.cash > 0 or wallet.bank > 0:
			active_players += 1
	
	_global_economy_stats.total_cash = total_cash
	_global_economy_stats.total_bank = total_bank
	
	# Calculate 24h velocity
	var now = Time.get_unix_time_from_system()
	var day_ago = now - 86400
	var velocity = 0
	for tx in _transaction_log:
		if tx.timestamp > day_ago:
			velocity += tx.get("amount", tx.get("total", 0))
	
	_global_economy_stats.velocity_24h = velocity
	
	# Inflation rate (simplified)
	var avg_price_change = 0.0
	var items_count = 0
	for item_id, market in _market_data:
		if market.price_history.size() >= 2:
			var change = (market.price_history[-1] - market.price_history[0]) / market.price_history[0]
			avg_price_change += change
			items_count += 1
	
	_global_economy_stats.inflation_rate = items_count > 0 ? avg_price_change / items_count : 0.0
	
	return _global_economy_stats.duplicate(true)

func get_top_richest(limit: int = 10, include_bank: bool = true) -> Array[Dictionary]:
	var players: Array = []
	for player_id, wallet in _player_wallets:
		var wealth = wallet.cash + (wallet.bank if include_bank else 0)
		players.append({"player_id": player_id, "cash": wallet.cash, "bank": wallet.bank, "total": wealth})
	
	players.sort_custom(self, "_sort_wealth")
	return players.slice(0, limit)

func _sort_wealth(a: Dictionary, b: Dictionary) -> int:
	return 1 if a.total < b.total else -1

## Admin Functions

func admin_adjust_balance(player_id: int, cash_delta: int = 0, bank_delta: int = 0, reason: String = "admin") -> bool:
	var wallet = _player_wallets.get(player_id)
	if not wallet:
		return false
	
	wallet.cash = max(0, wallet.cash + cash_delta)
	wallet.bank = max(0, wallet.bank + bank_delta)
	
	var tx_id = _generate_tx_id()
	var transaction: Dictionary = {
		"id": tx_id,
		"type": "admin_adjust",
		"player": player_id,
		"cash_delta": cash_delta,
		"bank_delta": bank_delta,
		"reason": reason,
		"timestamp": Time.get_unix_time_from_system(),
	}
	
	_transaction_log.append(transaction)
	_audit_log.append(transaction.duplicate(true))
	return true

func admin_set_price(item_id: String, price: int) -> bool:
	var market = _market_data.get(item_id)
	if not market:
		return false
	
	var item_data = ITEMS[item_id]
	price = clampi(price, item_data.min_price, item_data.max_price)
	
	var old_price = market.current_price
	market.current_price = price
	market.base_price = price
	price_updated.emit(item_id, old_price, price, "admin")
	return true

func admin_restrict_player(player_id: int, restriction_type: String, duration_hours: int = 24) -> bool:
	var wallet = _player_wallets.get(player_id)
	if not wallet:
		return false
	
	wallet[restriction_type + "_restricted_until"] = Time.get_unix_time_from_system() + duration_hours * 3600
	return true

func is_player_restricted(player_id: int, restriction_type: String) -> bool:
	var wallet = _player_wallets.get(player_id)
	if not wallet:
		return false
	
	var key = restriction_type + "_restricted_until"
	if wallet.has(key):
		return wallet[key] > Time.get_unix_time_from_system()
	return false

func get_audit_trail(player_id: int = -1, limit: int = 100) -> Array[Dictionary]:
	if player_id == -1:
		return _audit_log.slice(-limit)
	
	var result: Array = []
	for tx in _audit_log:
		if tx.get("from") == player_id or tx.get("to") == player_id or tx.get("player") == player_id:
			result.append(tx)
			if result.size() >= limit:
				break
	return result
