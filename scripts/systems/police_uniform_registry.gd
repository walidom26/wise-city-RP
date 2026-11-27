extends RefCounted
## Canonical WISE CITY police uniform mapping for ranks 0–13.
## This is a client-side presentation registry; membership and rank authority remain server-owned.

const TEAM_DATA := {
	"recruit": {"title":"مستجد الشرطة", "english":"RECRUIT", "shirt":Color("#26394a"), "gear":Color("#1a2733"), "accent":Color("#8da3b4"), "patch":"wise_city_police.svg", "carrier":false, "helmet":false},
	"patrol": {"title":"الشرطة النظامية", "english":"PATROL", "shirt":Color("#172d45"), "gear":Color("#101c29"), "accent":Color("#d5b25d"), "patch":"wise_city_police.svg", "carrier":false, "helmet":false},
	"fto": {"title":"مدرب ميداني FTO", "english":"FTO", "shirt":Color("#203c53"), "gear":Color("#172632"), "accent":Color("#e1a64a"), "patch":"fto.svg", "carrier":false, "helmet":false},
	"swat": {"title":"وحدة SWAT التكتيكية", "english":"SWAT", "shirt":Color("#171f28"), "gear":Color("#19232d"), "accent":Color("#91a5b4"), "patch":"swat.svg", "carrier":true, "helmet":true},
	"ufs": {"title":"القوات الخاصة UFS", "english":"UFS", "shirt":Color("#26352b"), "gear":Color("#26352a"), "accent":Color("#d8b45a"), "patch":"ufs.svg", "carrier":true, "helmet":true},
	"command": {"title":"قيادة الشرطة", "english":"COMMAND", "shirt":Color("#18253b"), "gear":Color("#111a2b"), "accent":Color("#d4b45f"), "patch":"wise_city_police.svg", "carrier":false, "helmet":false}
}

static func team_for_rank(rank: int, requested_unit: String = "") -> String:
	# Rank and team assignment are separate server-owned values. The rank gives
	# the default presentation, while an approved unit assignment can override
	# it only inside that unit's eligible rank band.
	var safe_rank := clampi(rank, 0, 13)
	var unit := requested_unit.strip_edges().to_lower()
	match unit:
		"fto", "field_training_officer":
			if safe_rank in [4, 5]: return "fto"
		"swat", "special_weapons_and_tactics":
			if safe_rank in [6, 7]: return "swat"
		"ufs", "special_forces":
			if safe_rank == 8: return "ufs"
		"patrol", "traffic", "investigations":
			if safe_rank > 0 and safe_rank <= 8: return "patrol"
		"general", "":
			pass
	# Fallback is deterministic for legacy profiles and unassigned members.
	match safe_rank:
		0: return "recruit"
		1, 2, 3: return "patrol"
		4, 5: return "fto"
		6, 7: return "swat"
		8: return "ufs"
		_: return "command"

static func rank_title(rank: int) -> String:
	var names := ["مستجد", "شرطي", "شرطي أول", "عريف", "مدرب FTO", "مدرب FTO أول", "ضابط SWAT", "قائد SWAT", "ضابط UFS", "ملازم", "نقيب", "رائد", "نائب القائد", "القائد"]
	return names[clampi(rank, 0, 13)]

static func leadership_star_count(rank: int, role: String = "") -> int:
	var normalized := role.strip_edges().to_lower()
	if normalized in ["chief", "commander", "leader", "القائد"]: return 3
	if normalized in ["first_deputy", "deputy_first", "نائب أول"]: return 2
	if normalized in ["second_deputy", "deputy_second", "نائب ثان"]: return 1
	match clampi(rank, 0, 13):
		13: return 3
		12: return 2
		11: return 1
		_: return 0

static func get_uniform(rank: int, requested_unit: String = "", on_duty: bool = true, leadership_role: String = "", irc_badge: String = "") -> Dictionary:
	var safe_rank := clampi(rank, 0, 13)
	var team := team_for_rank(safe_rank, requested_unit)
	var data: Dictionary = TEAM_DATA[team].duplicate(true)
	data["rank"] = safe_rank
	data["rank_title"] = rank_title(safe_rank)
	data["team"] = team
	data["on_duty"] = on_duty
	data["unit_id"] = requested_unit.strip_edges().to_lower()
	data["rank_patch"] = "rank_%02d.svg" % safe_rank
	data["leadership_stars"] = leadership_star_count(safe_rank, leadership_role) if team == "command" else 0
	var badge := irc_badge.strip_edges().to_lower()
	if badge in ["green", "light_green"]:
		badge = "lime"
	data["irc_badge"] = badge if badge in ["lime", "gold"] else ""
	return data
