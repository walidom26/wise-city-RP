extends RefCounted
class_name WiseFactionUniformRegistry
## Client presentation registry. Authority remains the server; this file only
## resolves a server-issued uniform identity into visual material choices.

const FACTION_STYLE := {
    "police": {"label":"شرطة المدينة", "base":Color("#172d45"), "gear":Color("#101c29"), "accent":Color("#d5b25d"), "head":"cap", "vest":false, "emblem":"POLICE"},
    "army": {"label":"الجيش", "base":Color("#4b5a3b"), "gear":Color("#263326"), "accent":Color("#c2a75a"), "head":"helmet", "vest":true, "emblem":"ARMY"},
    "ems": {"label":"الإسعاف", "base":Color("#e9e9e3"), "gear":Color("#c92f3e"), "accent":Color("#1677a8"), "head":"cap", "vest":false, "emblem":"EMS"},
    "republican_guard": {"label":"الحرس الجمهوري", "base":Color("#243652"), "gear":Color("#17243a"), "accent":Color("#d7b75d"), "head":"beret", "vest":false, "emblem":"GUARD"}
}

const UNIT_PROFILE := {
    "police": {"general":"patrol", "patrol":"patrol", "traffic":"traffic", "investigations":"plainclothes", "fto":"training", "swat":"operations", "ufs":"operations"},
    "army": {"general":"garrison", "infantry":"field", "training":"training", "base_security":"security", "logistics":"logistics", "operations":"operations"},
    "ems": {"general":"clinical", "ambulance":"ambulance", "emergency":"emergency", "triage":"triage", "medical_center":"clinical", "transport":"transport"},
    "republican_guard": {"general":"duty", "personal_protection":"close_protection", "government_protection":"government_protection", "convoy":"convoy", "ceremonial":"ceremonial", "operations":"operations", "heavy_vehicles":"heavy_vehicles"}
}

static func normalize_faction(value: String) -> String:
    var faction := value.strip_edges().to_lower()
    if faction in ["شرطة", "police department"]: return "police"
    if faction in ["الجيش", "army"]: return "army"
    if faction in ["الحرس الجمهوري", "republican guard", "guard"]: return "republican_guard"
    if faction in ["الإسعاف", "ems", "medical"]: return "ems"
    return faction

static func resolve(data: Dictionary) -> Dictionary:
    var faction := normalize_faction(str(data.get("faction_id", data.get("faction", "civilian"))))
    var on_duty := bool(data.get("on_duty", data.get("faction_on_duty", false)))
    var on_leave := bool(data.get("on_leave", data.get("faction_on_leave", false)))
    var rank := int(data.get("rank", data.get("faction_rank", 0)))
    var unit := str(data.get("unit_id", data.get("unit", data.get("faction_unit", "general")))).strip_edges().to_lower()
    var assignment := str(data.get("assignment", unit)).strip_edges().to_lower()
    var mission := str(data.get("mission_profile", data.get("mission", "standard"))).strip_edges().to_lower()
    if not FACTION_STYLE.has(faction) or on_leave or not on_duty:
        return {"id":"civilian", "faction_id":faction, "rank":rank, "unit_id":unit, "assignment":assignment, "mission_profile":"civilian", "on_duty":false, "on_leave":on_leave, "official":false}
    var style: Dictionary = FACTION_STYLE[faction]
    var profile := str(UNIT_PROFILE.get(faction, {}).get(unit, "standard"))
    if mission != "standard": profile = mission
    var id := "%s:%s:rank_%d:%s" % [faction, unit if not unit.is_empty() else "general", rank, profile]
    return {"id":id, "faction_id":faction, "rank":rank, "unit_id":unit, "assignment":assignment, "mission_profile":profile, "on_duty":true, "on_leave":false, "official":true, "label":style.label, "base":style.base, "gear":style.gear, "accent":style.accent, "head":style.head, "vest":bool(style.vest), "emblem":style.emblem}
