extends Node
class_name FactionGameplay

signal mission_created(mission_id: int, faction: String, mission_data: Dictionary)
signal mission_assigned(mission_id: int, player_id: int)
signal mission_updated(mission_id: int, progress: float, status: String)
signal mission_completed(mission_id: int, player_id: int, rewards: Dictionary)
signal mission_failed(mission_id: int, player_id: int, reason: String)
signal faction_xp_gained(player_id: int, faction: String, xp_amount: int, new_rank: int)
signal rank_promoted(player_id: int, faction: String, old_rank: int, new_rank: int)
signal unit_unlocked(player_id: int, faction: String, unit_id: String)
signal duty_status_changed(player_id: int, faction: String, on_duty: bool)
signal salary_paid(player_id: int, faction: String, amount: int)
signal equipment_issued(player_id: int, faction: String, items: Array[String])
signal equipment_returned(player_id: int, faction: String, items: Array[String])
signal territory_captured(faction: String, territory_id: String, progress: float)
signal territory_lost(faction: String, territory_id: String)
signal gang_war_started(attacker_gang: String, defender_gang: String, territory_id: String)
signal gang_war_ended(winner_gang: String, territory_id: String)

## Faction definitions with complete progression
const FACTIONS: Dictionary = {
	"police": {
		"name": "الشرطة",
		"description": "حفظ الأمن والنظام، مكافحة الجريمة، حماية المواطنين",
		"ranks": [
			{"id": 0, "name": "مجند", "name_en": "Recruit", "salary": 500, "xp_required": 0, "permissions": ["patrol", "arrest", "ticket"], "equipment": ["pistol_standard", "baton", "handcuffs", "radio"]},
			{"id": 1, "name": "شرطي", "name_en": "Officer", "salary": 800, "xp_required": 1000, "permissions": ["patrol", "arrest", "ticket", "investigate", "pursuit"], "equipment": ["pistol_standard", "baton", "handcuffs", "radio", "taser_x26"]},
			{"id": 2, "name": "شرطي أول", "name_en": "Senior Officer", "salary": 1200, "xp_required": 3000, "permissions": ["patrol", "arrest", "ticket", "investigate", "pursuit", "supervise"], "equipment": ["pistol_tactical", "baton", "handcuffs", "radio", "taser_x26", "rifle_assault"]},
			{"id": 3, "name": "رقيب", "name_en": "Sergeant", "salary": 1800, "xp_required": 6000, "permissions": ["patrol", "arrest", "ticket", "investigate", "pursuit", "supervise", "manage_shift"], "equipment": ["pistol_tactical", "baton", "handcuffs", "radio", "taser_x26", "rifle_tactical", "body_armor_light"]},
			{"id": 4, "name": "ملازم", "name_en": "Lieutenant", "salary": 2500, "xp_required": 12000, "permissions": ["patrol", "arrest", "ticket", "investigate", "pursuit", "supervise", "manage_shift", "command_unit"], "equipment": ["pistol_tactical", "baton", "handcuffs", "radio", "taser_x26", "rifle_tactical", "body_armor_tactical"]},
			{"id": 5, "name": "نقيب", "name_en": "Captain", "salary": 3500, "xp_required": 25000, "permissions": ["all"], "equipment": ["pistol_tactical", "baton", "handcuffs", "radio", "taser_x26", "rifle_tactical", "body_armor_tactical", "command_tablet"]},
			{"id": 6, "name": "عميد", "name_en": "Chief", "salary": 5000, "xp_required": 50000, "permissions": ["all", "admin"], "equipment": ["pistol_tactical", "baton", "handcuffs", "radio", "taser_x26", "rifle_tactical", "body_armor_tactical", "command_tablet", "helicopter_access"]},
		],
		"units": {
			"swat": {"name": "وحدة SWAT", "min_rank": 2, "xp_cost": 5000, "permissions": ["breach", "hostage_rescue", "high_risk_warrant", "sniper"], "equipment": ["rifle_tactical", "smg_compact", "shotgun_pump", "body_armor_heavy", "breaching_charge", "flashbang", "ballistic_shield"]},
			"fto": {"name": "ضابط تدريب ميداني (FTO)", "min_rank": 2, "xp_cost": 3000, "permissions": ["train_recruits", "evaluate_performance"], "equipment": ["pistol_tactical", "tablet_fto"]},
			"irc": {"name": "وحدة مكافحة الشغب (IRC)", "min_rank": 1, "xp_cost": 2000, "permissions": ["riot_control", "crowd_dispersal", "less_lethal"], "equipment": ["riot_shield", "baton", "tear_gas", "rubber_bullets", "body_armor_riot"]},
			"ufs": {"name": "وحدة الأمن الموحد (UFS)", "min_rank": 3, "xp_cost": 8000, "permissions": ["protective_detail", "vip_escort", "counter_terrorism"], "equipment": ["rifle_tactical", "pistol_tactical", "body_armor_tactical", "comms_encrypted"]},
			"k9": {"name": "وحدة الكلاب البوليسية (K9)", "min_rank": 1, "xp_cost": 4000, "permissions": ["drug_detection", "explosive_detection", "tracking", "apprehension"], "equipment": ["k9_partner", "pistol_standard", "bite_suit"]},
			"traffic": {"name": "شرطة المرور", "min_rank": 0, "xp_cost": 1000, "permissions": ["traffic_stop", "speed_enforcement", "dui_checkpoint", "accident_investigation"], "equipment": ["radar_gun", "breathalyzer", "ticket_book", "reflective_vest"]},
			"detective": {"name": "المباحث", "min_rank": 2, "xp_cost": 6000, "permissions": ["investigate_crimes", "interrogate", "forensics", "surveillance", "warrants"], "equipment": ["pistol_tactical", "camera", "evidence_kit", "forensic_kit", "unmarked_vehicle"]},
		},
		"vehicles": ["police_cruiser", "police_interceptor", "police_suv", "police_motorcycle", "swat_bearcat", "police_helicopter"],
		"stations": ["downtown_station", "north_station", "south_station", "airport_station", "hq"],
		"activities": {
			"patrol": {"xp": 50, "cash": 100, "cooldown": 300, "description": "دورية روتينية في القطاع"},
			"traffic_stop": {"xp": 30, "cash": 80, "cooldown": 120, "description": "إيقاف مركبة مخالفة"},
			"pursuit": {"xp": 200, "cash": 500, "cooldown": 600, "description": "مطاردة مشتبه به", "min_rank": 1},
			"investigation": {"xp": 150, "cash": 300, "cooldown": 900, "description": "تحقيق في جريمة", "min_rank": 1},
			"arrest": {"xp": 100, "cash": 200, "cooldown": 180, "description": "القبض على مطلوب"},
			"swat_operation": {"xp": 500, "cash": 1500, "cooldown": 1800, "description": "عملية SWAT", "min_rank": 2, "unit": "swat"},
			"hostage_rescue": {"xp": 800, "cash": 2500, "cooldown": 3600, "description": "إنقاذ رهائن", "min_rank": 3, "unit": "swat"},
			"riot_control": {"xp": 300, "cash": 800, "cooldown": 1200, "description": "فض شغب", "unit": "irc"},
			"vip_escort": {"xp": 400, "cash": 1000, "cooldown": 1800, "description": "مرافقة شخصية مهمة", "unit": "ufs"},
			"drug_bust": {"xp": 600, "cash": 2000, "cooldown": 2400, "description": "مداهمة مخدرات", "unit": "k9"},
		},
		"duty_locations": ["hq", "downtown_station", "north_station", "south_station", "airport_station"],
	},
	"army": {
		"name": "الجيش",
		"description": "الدفاع عن الوطن، تأمين الحدود، العمليات العسكرية",
		"ranks": [
			{"id": 0, "name": "مجند", "name_en": "Recruit", "salary": 600, "xp_required": 0, "permissions": ["guard_duty", "patrol", "training"], "equipment": ["rifle_assault", "knife_tactical", "radio", "helmet", "vest_light"]},
			{"id": 1, "name": "جندي", "name_en": "Soldier", "salary": 900, "xp_required": 1500, "permissions": ["guard_duty", "patrol", "training", "checkpoint", "convoy"], "equipment": ["rifle_assault", "knife_tactical", "radio", "helmet", "vest_light", "grenade"]},
			{"id": 2, "name": "عريف", "name_en": "Corporal", "salary": 1300, "xp_required": 4000, "permissions": ["guard_duty", "patrol", "training", "checkpoint", "convoy", "lead_fireteam"], "equipment": ["rifle_tactical", "knife_tactical", "radio", "helmet", "vest_tactical", "grenade", "binoculars"]},
			{"id": 3, "name": "رقيب", "name_en": "Sergeant", "salary": 1900, "xp_required": 8000, "permissions": ["guard_duty", "patrol", "training", "checkpoint", "convoy", "lead_squad", "manage_logistics"], "equipment": ["rifle_tactical", "knife_tactical", "radio", "helmet", "vest_tactical", "grenade", "binoculars", "map_tablet"]},
			{"id": 4, "name": "ملازم", "name_en": "Lieutenant", "salary": 2800, "xp_required": 18000, "permissions": ["command_platoon", "plan_operations", "call_artillery", "manage_intel"], "equipment": ["rifle_tactical", "pistol_tactical", "knife_tactical", "radio", "helmet", "vest_tactical", "tablet_command"]},
			{"id": 5, "name": "قائد", "name_en": "Commander", "salary": 4200, "xp_required": 40000, "permissions": ["command_company", "strategic_planning", "allocate_resources", "admin"], "equipment": ["rifle_tactical", "pistol_tactical", "knife_tactical", "radio", "helmet", "vest_heavy", "tablet_command", "vehicle_command"]},
		],
		"units": {
			"infantry": {"name": "المشاة", "min_rank": 0, "xp_cost": 0, "permissions": ["foot_patrol", "urban_combat", "trench_warfare"], "equipment": ["rifle_assault", "grenade", "vest_light"]},
			"armored": {"name": "القوات المدرعة", "min_rank": 2, "xp_cost": 5000, "permissions": ["tank_crew", "ifv_crew", "armored_assault"], "equipment": ["rifle_tactical", "tank_access", "vest_tactical"]},
			"artillery": {"name": "المدفعية", "min_rank": 2, "xp_cost": 4000, "permissions": ["fire_mission", "counter_battery", "fire_support"], "equipment": ["radio_artillery", "vest_light", "range_finder"]},
			"engineers": {"name": "المهندسين العسكريين", "min_rank": 1, "xp_cost": 3000, "permissions": ["build_fortifications", "clear_mines", "bridge_building", "demolition"], "equipment": ["rifle_assault", "mine_detector", "explosives", "building_tools", "vest_tactical"]},
			"medical": {"name": "الخدمات الطبية", "min_rank": 1, "xp_cost": 2000, "permissions": ["combat_medic", "triage", "medevac"], "equipment": ["medic_bag", "stretcher", "radio_medical", "vest_medic"]},
			"intelligence": {"name": "الاستخبارات", "min_rank": 3, "xp_cost": 10000, "permissions": ["recon", "surveillance", "interrogation", "cyber_ops"], "equipment": ["radio_encrypted", "drone", "camera", "vest_light", "laptop_intel"]},
			"special_forces": {"name": "القوات الخاصة", "min_rank": 4, "xp_cost": 25000, "permissions": ["direct_action", "hostage_rescue", "recon", "unconventional_warfare", "counter_terrorism"], "equipment": ["rifle_tactical", "smg_compact", "pistol_tactical", "knife_tactical", "vest_heavy", "night_vision", "parachute", "radio_encrypted"]},
			"aviation": {"name": "طيران الجيش", "min_rank": 3, "xp_cost": 15000, "permissions": ["transport_heli", "attack_heli", "recon_heli", "medevac_heli"], "equipment": ["helmet_pilot", "flight_suit", "radio_aviation", "pistol_tactical"]},
		},
		"vehicles": ["army_truck", "army_jeep", "apc", "ifv", "main_battle_tank", "attack_helicopter", "transport_helicopter", "artillery_spg"],
		"bases": ["main_base", "border_outpost_north", "border_outpost_south", "training_camp", "airbase"],
		"activities": {
			"border_patrol": {"xp": 80, "cash": 150, "cooldown": 300, "description": "دورية حدودية"},
			"checkpoint_duty": {"xp": 60, "cash": 120, "cooldown": 240, "description": "خدمة نقطة تفتيش"},
			"convoy_escort": {"xp": 150, "cash": 400, "cooldown": 600, "description": "مرافقة قافلة"},
			"training_exercise": {"xp": 200, "cash": 300, "cooldown": 900, "description": "تمرين تدريبي"},
			"live_fire_exercise": {"xp": 300, "cash": 600, "cooldown": 1800, "description": "تمرين بالذخيرة الحية", "min_rank": 2},
			"field_training": {"xp": 100, "cash": 200, "cooldown": 480, "description": "تدريب ميداني"},
			"fortification_build": {"xp": 250, "cash": 500, "cooldown": 1200, "description": "بناء تحصينات", "unit": "engineers"},
			"mine_clearance": {"xp": 300, "cash": 800, "cooldown": 1800, "description": "إزالة ألغام", "unit": "engineers"},
			"artillery_strike": {"xp": 400, "cash": 1000, "cooldown": 2400, "description": "ضربة مدفعية", "unit": "artillery"},
			"recon_mission": {"xp": 350, "cash": 900, "cooldown": 1800, "description": "مهمة استطلاع", "unit": ["intelligence", "special_forces"]},
			"direct_action": {"xp": 600, "cash": 2000, "cooldown": 3600, "description": "عملية مباشرة", "unit": "special_forces"},
			"heli_transport": {"xp": 200, "cash": 500, "cooldown": 900, "description": "نقل جوي", "unit": "aviation"},
			"cas_attack": {"xp": 500, "cash": 1500, "cooldown": 2400, "description": "دعم جوي قريب", "unit": "aviation"},
		},
		"duty_locations": ["main_base", "border_outpost_north", "border_outpost_south", "training_camp", "airbase"],
	},
	"republican_guard": {
		"name": "الحرس الجمهوري",
		"description": "حماية المنشآت الحيوية، مرافقة كبار الشخصيات، أمن الدولة",
		"ranks": [
			{"id": 0, "name": "مجند", "name_en": "Recruit", "salary": 800, "xp_required": 0, "permissions": ["static_guard", "access_control", "patrol_facility"], "equipment": ["rifle_assault", "baton", "radio", "helmet", "vest_light", "handcuffs"]},
			{"id": 1, "name": "حارس", "name_en": "Guard", "salary": 1200, "xp_required": 2000, "permissions": ["static_guard", "access_control", "patrol_facility", "escort_assist", "cctv_monitor"], "equipment": ["rifle_tactical", "baton", "radio", "helmet", "vest_tactical", "handcuffs", "body_cam"]},
			{"id": 2, "name": "حارس أول", "name_en": "Senior Guard", "salary": 1800, "xp_required": 5000, "permissions": ["static_guard", "access_control", "patrol_facility", "escort_assist", "cctv_monitor", "lead_team", "threat_assessment"], "equipment": ["rifle_tactical", "pistol_tactical", "baton", "radio", "helmet", "vest_tactical", "handcuffs", "body_cam", "drone_portable"]},
			{"id": 3, "name": "قائد فريق", "name_en": "Team Leader", "salary": 2800, "xp_required": 12000, "permissions": ["static_guard", "access_control", "patrol_facility", "escort_lead", "cctv_monitor", "lead_team", "threat_assessment", "manage_shift", "intel_analysis"], "equipment": ["rifle_tactical", "pistol_tactical", "baton", "radio", "helmet", "vest_heavy", "handcuffs", "body_cam", "tablet_intel"]},
			{"id": 4, "name": "قائد", "name_en": "Commander", "salary": 4500, "xp_required": 30000, "permissions": ["all", "strategic_security", "coordinate_agencies", "admin"], "equipment": ["rifle_tactical", "pistol_tactical", "baton", "radio_encrypted", "helmet", "vest_heavy", "handcuffs", "body_cam", "tablet_intel", "command_vehicle"]},
		],
		"units": {
			"facility_protection": {"name": "حماية المنشآت", "min_rank": 0, "xp_cost": 0, "permissions": ["static_guard", "perimeter_patrol", "intrusion_response", "access_control"], "equipment": ["rifle_assault", "vest_light", "radio", "cctv_access"]},
			"vip_protection": {"name": "حماية الشخصيات", "min_rank": 2, "xp_cost": 8000, "permissions": ["close_protection", "advance_team", "route_planning", "threat_assessment", "evacuation"], "equipment": ["rifle_tactical", "pistol_tactical", "smg_compact", "vest_heavy", "radio_encrypted", "medic_kit", "jammer"]},
			"counter_terrorism": {"name": "مكافحة الإرهاب", "min_rank": 3, "xp_cost": 15000, "permissions": ["ct_operations", "hostage_rescue", "high_risk_arrest", "intel_fusion"], "equipment": ["rifle_tactical", "smg_compact", "pistol_tactical", "knife_tactical", "vest_heavy", "night_vision", "breaching", "flashbang", "radio_encrypted"]},
			"honor_guard": {"name": "حرس الشرف", "min_rank": 1, "xp_cost": 3000, "permissions": ["ceremonial_duty", "state_events", "foreign_dignitaries"], "equipment": ["ceremonial_rifle", "sword", "dress_uniform", "vest_light"]},
			"intelligence": {"name": "استخبارات الحرس", "min_rank": 3, "xp_cost": 10000, "permissions": ["internal_security", "background_checks", "threat_monitoring", "cyber_defense"], "equipment": ["laptop_intel", "radio_encrypted", "vest_light", "pistol_tactical"]},
			"emergency_response": {"name": "الاستجابة السريعة", "min_rank": 2, "xp_cost": 5000, "permissions": ["rapid_deployment", "crisis_management", "facility_lockdown"], "equipment": ["rifle_tactical", "smg_compact", "vest_tactical", "radio", "breaching", "shield"]},
		},
		"vehicles": ["guard_sedan", "guard_suv", "guard_van", "guard_motorcycle", "armored_limousine", "tactical_vehicle"],
		"facilities": ["presidential_palace", "parliament", "ministry_compound", "supreme_court", "central_bank", "tv_station", "airport_vip", "border_crossing_main"],
		"activities": {
			"static_guard": {"xp": 40, "cash": 100, "cooldown": 180, "description": "حراسة ثابتة"},
			"patrol_facility": {"xp": 60, "cash": 120, "cooldown": 240, "description": "دورية المنشأة"},
			"access_control": {"xp": 30, "cash": 80, "cooldown": 120, "description": "التحكم بالدخول"},
			"vip_escort": {"xp": 300, "cash": 800, "cooldown": 1800, "description": "مرافقة شخصية مهمة", "unit": "vip_protection"},
			"advance_security": {"xp": 200, "cash": 500, "cooldown": 900, "description": "تأمين مسبق", "unit": "vip_protection"},
			"ct_operation": {"xp": 600, "cash": 2000, "cooldown": 3600, "description": "عملية مكافحة إرهاب", "unit": "counter_terrorism"},
			"hostage_rescue_guard": {"xp": 800, "cash": 3000, "cooldown": 7200, "description": "إنقاذ رهائن", "unit": "counter_terrorism"},
			"ceremonial_duty": {"xp": 100, "cash": 200, "cooldown": 600, "description": "واجب احتفالي", "unit": "honor_guard"},
			"intel_analysis": {"xp": 150, "cash": 300, "cooldown": 900, "description": "تحليل استخباراتي", "unit": "intelligence"},
			"rapid_response": {"xp": 400, "cash": 1000, "cooldown": 1800, "description": "استجابة سريعة", "unit": "emergency_response"},
			"facility_lockdown": {"xp": 500, "cash": 1500, "cooldown": 3600, "description": "إغلاق منشأة", "unit": "emergency_response"},
		},
		"duty_locations": ["presidential_palace", "parliament", "ministry_compound", "supreme_court", "central_bank", "tv_station", "airport_vip", "border_crossing_main", "guard_hq"],
	},
	"ems": {
		"name": "الإسعاف",
		"description": "الاستجابة للطوارئ الطبية، إنقاذ الأرواح، النقل الطبي",
		"ranks": [
			{"id": 0, "name": "متدرب", "name_en": "Intern", "salary": 400, "xp_required": 0, "permissions": ["assist_medic", "drive_ambulance", "basic_cpr"], "equipment": ["medic_bag_basic", "stretcher", "radio", "uniform_ems"]},
			{"id": 1, "name": "مسعف", "name_en": "Paramedic", "salary": 800, "xp_required": 1500, "permissions": ["assist_medic", "drive_ambulance", "basic_cpr", "advanced_airway", "iv_therapy", "defibrillation", "drug_admin_basic"], "equipment": ["medic_bag_advanced", "stretcher", "radio", "uniform_ems", "defibrillator", "drug_kit_basic"]},
			{"id": 2, "name": "مسعف أول", "name_en": "Senior Paramedic", "salary": 1200, "xp_required": 4000, "permissions": ["assist_medic", "drive_ambulance", "basic_cpr", "advanced_airway", "iv_therapy", "defibrillation", "drug_admin_advanced", "intubation", "triage_lead"], "equipment": ["medic_bag_advanced", "stretcher", "radio", "uniform_ems", "defibrillator", "drug_kit_advanced", "ventilator_portable", "ultrasound_portable"]},
			{"id": 3, "name": "طبيب طوارئ", "name_en": "Emergency Doctor", "salary": 2000, "xp_required": 10000, "permissions": ["all_medical", "surgical_field", "pronounce_death", "medical_command", "mass_casualty_triage"], "equipment": ["medic_bag_surgical", "stretcher", "radio", "uniform_ems", "defibrillator", "drug_kit_full", "ventilator_portable", "ultrasound_portable", "surgical_kit_field", "tablet_medical"]},
			{"id": 4, "name": "رئيس القسم", "name_en": "Chief", "salary": 3500, "xp_required": 25000, "permissions": ["all_medical", "admin", "manage_staff", "allocate_resources", "protocol_development"], "equipment": ["medic_bag_surgical", "stretcher", "radio", "uniform_ems", "defibrillator", "drug_kit_full", "tablet_medical", "command_vehicle"]},
		],
		"units": {
			"ground_ambulance": {"name": "الإسعاف البري", "min_rank": 0, "xp_cost": 0, "permissions": ["emergency_response", "patient_transport", "interfacility_transfer", "event_standby"], "equipment": ["ambulance", "medic_bag_advanced", "stretcher_powered", "defibrillator", "ventilator", "monitor_vitals"]},
			"air_ambulance": {"name": "الإسعاف الجوي", "min_rank": 2, "xp_cost": 8000, "permissions": ["medevac", "scene_response", "interhospital_air", "search_rescue_medical"], "equipment": ["helicopter_ems", "medic_bag_advanced", "stretcher_powered", "defibrillator", "ventilator", "monitor_vitals", "hoist", "night_vision"]},
			"tactical_ems": {"name": "الإسعاف التكتيكي (TEMS)", "min_rank": 2, "xp_cost": 6000, "permissions": ["warm_zone_entry", "tactical_casualty_care", "swat_medic", "force_protection"], "equipment": ["medic_bag_tactical", "vest_ballistic", "helmet_ballistic", "radio_encrypted", "tourniquet", "chest_seal", "needle_decompression"]},
			"disaster_response": {"name": "الاستجابة للكوارث", "min_rank": 1, "xp_cost": 3000, "permissions": ["mass_casualty", "field_hospital", "triage", "decontamination", "search_rescue_medical"], "equipment": ["tent_field_hospital", "generator", "water_purification", "medic_bag_mass_casualty", "radio_disaster"]},
			"community_health": {"name": "الصحة المجتمعية", "min_rank": 1, "xp_cost": 2000, "permissions": ["health_screening", "vaccination", "health_education", "wellness_checks"], "equipment": ["screening_kit", "vaccine_cooler", "education_materials", "uniform_community"]},
		},
		"vehicles": ["ambulance_basic", "ambulance_advanced", "ambulance_supervisor", "ems_motorcycle", "ems_helicopter", "mass_casualty_bus", "command_vehicle_ems"],
		"stations": ["main_hospital", "north_station", "south_station", "airport_station", "industrial_station", "ems_hq"],
		"activities": {
			"emergency_response": {"xp": 100, "cash": 200, "cooldown": 120, "description": "استجابة طارئة"},
			"patient_transport": {"xp": 50, "cash": 150, "cooldown": 180, "description": "نقل مريض"},
			"cpr_resuscitation": {"xp": 300, "cash": 500, "cooldown": 300, "description": "إنعاش قلبي رئوي"},
			"trauma_care": {"xp": 250, "cash": 600, "cooldown": 240, "description": "رعاية إصابات"},
			"medevac_air": {"xp": 400, "cash": 1000, "cooldown": 900, "description": "إخلاء جوي طبي", "unit": "air_ambulance"},
			"tactical_casualty": {"xp": 500, "cash": 1500, "cooldown": 1800, "description": "إصابة تكتيكية", "unit": "tactical_ems"},
			"mass_casualty_triage": {"xp": 600, "cash": 2000, "cooldown": 3600, "description": "فرز إصابات جماعية", "unit": "disaster_response"},
			"field_hospital_setup": {"xp": 300, "cash": 800, "cooldown": 2400, "description": "إعداد مستشفى ميداني", "unit": "disaster_response"},
			"community_screening": {"xp": 80, "cash": 200, "cooldown": 600, "description": "فحص صحي مجتمعي", "unit": "community_health"},
			"vaccination_drive": {"xp": 100, "cash": 300, "cooldown": 900, "description": "حملة تطعيم", "unit": "community_health"},
		},
		"duty_locations": ["main_hospital", "north_station", "south_station", "airport_station", "industrial_station", "ems_hq"],
	},
	"mechanic": {
		"name": "الميكانيكي",
		"description": "إصلاح المركبات، الصيانة، التعديل، المساعدة على الطريق",
		"ranks": [
			{"id": 0, "name": "متدرب", "name_en": "Apprentice", "salary": 300, "xp_required": 0, "permissions": ["basic_repair", "tire_change", "oil_change", "battery_jump"], "equipment": ["tool_basic", "jack", "tire_iron", "uniform_mechanic"]},
			{"id": 1, "name": "ميكانيكي", "name_en": "Mechanic", "salary": 600, "xp_required": 1000, "permissions": ["basic_repair", "tire_change", "oil_change", "battery_jump", "brake_service", "engine_diagnostic", "transmission_service"], "equipment": ["tool_standard", "scanner_obd2", "jack", "lift_access", "uniform_mechanic"]},
			{"id": 2, "name": "ميكانيكي أول", "name_en": "Senior Mechanic", "salary": 1000, "xp_required": 3000, "permissions": ["all_repair", "engine_rebuild", "transmission_rebuild", "custom_fabrication", "performance_tuning", "supervise_apprentices"], "equipment": ["tool_advanced", "scanner_advanced", "welder", "lathe_access", "dyno_access", "uniform_mechanic"]},
			{"id": 3, "name": "كبير الميكانيكيين", "name_en": "Master Mechanic", "salary": 1600, "xp_required": 8000, "permissions": ["all_repair", "shop_management", "parts_ordering", "warranty_work", "certify_vehicles"], "equipment": ["tool_master", "scanner_master", "shop_management_software", "uniform_mechanic"]},
			{"id": 4, "name": "مالك ورشة", "name_en": "Shop Owner", "salary": 2500, "xp_required": 20000, "permissions": ["all", "business_management", "hire_staff", "set_prices", "franchise"], "equipment": ["tool_master", "business_tablet", "accounting_software", "uniform_mechanic"]},
		],
		"units": {},
		"vehicles": ["tow_truck_light", "tow_truck_heavy", "service_van", "flatbed_truck", "mobile_repair_unit"],
		"shops": ["downtown_shop", "highway_shop", "industrial_shop", "racing_shop"],
		"activities": {
			"roadside_assistance": {"xp": 80, "cash": 200, "cooldown": 180, "description": "مساعدة على الطريق"},
			"tow_service": {"xp": 100, "cash": 300, "cooldown": 240, "description": "خدمة سحب"},
			"basic_service": {"xp": 50, "cash": 150, "cooldown": 120, "description": "صيانة أساسية"},
			"major_repair": {"xp": 200, "cash": 800, "cooldown": 600, "description": "إصلاح كبير"},
			"performance_tune": {"xp": 300, "cash": 1500, "cooldown": 1800, "description": "ضبط أداء", "min_rank": 2},
			"custom_build": {"xp": 500, "cash": 3000, "cooldown": 3600, "description": "بناء مخصص", "min_rank": 3},
			"vehicle_inspection": {"xp": 60, "cash": 100, "cooldown": 180, "description": "فحص مركبة"},
		},
		"duty_locations": ["downtown_shop", "highway_shop", "industrial_shop", "racing_shop"],
	},
	"taxi": {
		"name": "التاكسي",
		"description": "نقل الركاب، خدمة التوصيل، جولات سياحية",
		"ranks": [
			{"id": 0, "name": "سائق جديد", "name_en": "New Driver", "salary": 250, "xp_required": 0, "permissions": ["drive_taxi", "accept_rides", "basic_navigation"], "equipment": ["taxi_license", "phone_mount", "uniform_taxi"]},
			{"id": 1, "name": "سائق", "name_en": "Driver", "salary": 500, "xp_required": 800, "permissions": ["drive_taxi", "accept_rides", "basic_navigation", "airport_runs", "package_delivery"], "equipment": ["taxi_license", "phone_mount", "uniform_taxi", "gps_advanced"]},
			{"id": 2, "name": "سائق متميز", "name_en": "Senior Driver", "salary": 800, "xp_required": 2500, "permissions": ["drive_taxi", "accept_rides", "basic_navigation", "airport_runs", "package_delivery", "vip_clients", "long_distance", "mentor_new"], "equipment": ["taxi_license", "phone_mount", "uniform_taxi", "gps_advanced", "tablet_dispatch"]},
			{"id": 3, "name": "قائد أسطول", "name_en": "Fleet Lead", "salary": 1300, "xp_required": 6000, "permissions": ["drive_taxi", "manage_drivers", "dispatch", "schedule", "quality_control"], "equipment": ["taxi_license", "tablet_dispatch", "management_software", "uniform_taxi"]},
			{"id": 4, "name": "مالك شركة", "name_en": "Company Owner", "salary": 2200, "xp_required": 15000, "permissions": ["all", "business_management", "fleet_expansion", "contracts", "franchise"], "equipment": ["business_tablet", "accounting_software", "fleet_management", "uniform_taxi"]},
		],
		"units": {},
		"vehicles": ["taxi_sedan", "taxi_hybrid", "taxi_suv", "taxi_van", "taxi_luxury", "taxi_wheelchair"],
		"depots": ["main_depot", "airport_depot", "hotel_depot", "mall_depot"],
		"activities": {
			"standard_ride": {"xp": 30, "cash": 100, "cooldown": 60, "description": "رحلة عادية"},
			"airport_run": {"xp": 80, "cash": 250, "cooldown": 180, "description": "توصيل مطار"},
			"package_delivery": {"xp": 40, "cash": 120, "cooldown": 90, "description": "توصيل طرد"},
			"vip_transport": {"xp": 150, "cash": 500, "cooldown": 300, "description": "نقل VIP", "min_rank": 2},
			"long_distance": {"xp": 200, "cash": 800, "cooldown": 600, "description": "مسافات طويلة", "min_rank": 2},
			"tour_guide": {"xp": 100, "cash": 300, "cooldown": 240, "description": "جولة سياحية", "min_rank": 1},
			"corporate_contract": {"xp": 300, "cash": 1500, "cooldown": 1800, "description": "عقد شركات", "min_rank": 3},
		},
		"duty_locations": ["main_depot", "airport_depot", "hotel_depot", "mall_depot"],
	},
}

## Gang system (separate from official factions)
const GANG_SYSTEM: Dictionary = {
	"ranks": [
		{"id": 0, "name": "عضو جديد", "permissions": ["hangout", "petty_crime"], "cut": 0.1},
		{"id": 1, "name": "عضو", "permissions": ["hangout", "petty_crime", "drug_sell", "vehicle_theft"], "cut": 0.15},
		{"id": 2, "name": "متمرس", "permissions": ["hangout", "petty_crime", "drug_sell", "vehicle_theft", "robbery", "extortion"], "cut": 0.2},
		{"id": 3, "name": "قائد طاقم", "permissions": ["all_crime", "manage_crew", "territory_claim", "alliance_negotiate"], "cut": 0.3},
		{"id": 4, "name": "نائب القائد", "permissions": ["all", "manage_gang", "declare_war", "manage_finances"], "cut": 0.4},
		{"id": 5, "name": "زعيم العصابة", "permissions": ["all", "admin_gang"], "cut": 0.5},
	],
	"activities": {
		"hangout": {"xp": 10, "cash": 50, "heat": 5, "cooldown": 60, "description": "التجمع في المنطقة"},
		"petty_crime": {"xp": 30, "cash": 200, "heat": 20, "cooldown": 120, "description": "جرائم صغيرة"},
		"drug_sell": {"xp": 50, "cash": 500, "heat": 30, "cooldown": 180, "description": "بيع مخدرات"},
		"vehicle_theft": {"xp": 80, "cash": 1000, "heat": 40, "cooldown": 300, "description": "سرقة مركبة"},
		"robbery": {"xp": 150, "cash": 3000, "heat": 60, "cooldown": 600, "description": "سرقة مسلحة"},
		"extortion": {"xp": 100, "cash": 2000, "heat": 35, "cooldown": 480, "description": "ابتزاز"},
		"territory_defense": {"xp": 200, "cash": 0, "heat": 10, "cooldown": 300, "description": "دفاع عن المنطقة"},
		"gang_war_attack": {"xp": 500, "cash": 5000, "heat": 100, "cooldown": 3600, "description": "هجوم حرب عصابات"},
	},
	"territories": {}, # Populated dynamically
}

var _player_faction_data: Dictionary = {} # player_id -> {faction, rank, xp, duty_status, current_mission, unit, equipment_issued, salary_accumulated, last_salary_paid, statistics}
var _active_missions: Dictionary = {} # mission_id -> mission_data
var _mission_counter: int = 0
var _gang_data: Dictionary = {} # gang_name -> {members, territory, bank, reputation, wars}

func _ready() -> void:
	pass

## Faction Management

func get_faction_data(faction_id: String) -> Dictionary:
	return FACTIONS.get(faction_id, {}).duplicate(true)

func get_all_factions() -> Array[String]:
	return FACTIONS.keys()

func can_join_faction(player_id: int, faction_id: String) -> bool:
	if not FACTIONS.has(faction_id):
		return false
	var data = _player_faction_data.get(player_id)
	if data and data.faction != "civilian":
		return false
	return true

func join_faction(player_id: int, faction_id: String) -> Dictionary:
	if not can_join_faction(player_id, faction_id):
		return {"success": false, "reason": "cannot_join"}
	
	var faction = FACTIONS[faction_id]
	var rank_data = faction.ranks[0]
	
	_player_faction_data[player_id] = {
		"faction": faction_id,
		"rank": 0,
		"xp": 0,
		"duty_status": false,
		"current_mission": -1,
		"unit": "",
		"equipment_issued": [],
		"salary_accumulated": 0,
		"last_salary_paid": Time.get_unix_time_from_system(),
		"statistics": {
			"missions_completed": 0,
			"arrests": 0,
			"patrols_done": 0,
			"distance_patrolled": 0.0,
			"criminals_arrested": 0,
			"vehicles_impounded": 0,
			"tickets_issued": 0,
			"assists": 0,
			"commends": 0,
			"complaints": 0,
		},
		"joined_at": Time.get_unix_time_from_system(),
	}
	
	return {"success": true, "faction": faction_id, "rank": rank_data}

func leave_faction(player_id: int) -> Dictionary:
	var data = _player_faction_data.get(player_id)
	if not data or data.faction == "civilian":
		return {"success": false, "reason": "not_in_faction"}
	
	# Return equipment
	if data.equipment_issued:
		_return_all_equipment(player_id)
	
	# End duty
	if data.duty_status:
		end_duty(player_id)
	
	var old_faction = data.faction
	_player_faction_data.erase(player_id)
	
	return {"success": true, "old_faction": old_faction}

func get_player_faction_data(player_id: int) -> Dictionary:
	return _player_faction_data.get(player_id, {}).duplicate(true)

func is_player_on_duty(player_id: int) -> bool:
	var data = _player_faction_data.get(player_id)
	return data and data.duty_status

func start_duty(player_id: int, location: String = "") -> Dictionary:
	var data = _player_faction_data.get(player_id)
	if not data or data.faction == "civilian":
		return {"success": false, "reason": "no_faction"}
	
	if data.duty_status:
		return {"success": false, "reason": "already_on_duty"}
	
	var faction = FACTIONS[data.faction]
	if location.is_empty() or location not in faction.duty_locations:
		location = faction.duty_locations[0]
	
	data.duty_status = true
	data.duty_location = location
	data.duty_started_at = Time.get_unix_time_from_system()
	duty_status_changed.emit(player_id, data.faction, true)
	
	# Issue duty equipment
	_issue_duty_equipment(player_id)
	
	return {"success": true, "location": location}

func end_duty(player_id: int) -> Dictionary:
	var data = _player_faction_data.get(player_id)
	if not data or not data.duty_status:
		return {"success": false, "reason": "not_on_duty"}
	
	data.duty_status = false
	var duty_duration = Time.get_unix_time_from_system() - data.duty_started_at
	data.total_duty_time = data.get("total_duty_time", 0) + duty_duration
	
	# Return equipment
	_return_duty_equipment(player_id)
	
	# Pay salary for duty time
	_pay_duty_salary(player_id, duty_duration)
	
	duty_status_changed.emit(player_id, data.faction, false)
	
	return {"success": true, "duty_duration": duty_duration}

func _issue_duty_equipment(player_id: int) -> void:
	var data = _player_faction_data.get(player_id)
	if not data:
		return
	
	var faction = FACTIONS[data.faction]
	var rank_data = faction.ranks[data.rank]
	var equipment = rank_data.equipment.duplicate()
	
	# Add unit equipment if in unit
	if data.unit != "" and faction.units.has(data.unit):
		var unit = faction.units[data.unit]
		for item in unit.equipment:
			if item not in equipment:
				equipment.append(item)
	
	data.equipment_issued = equipment
	equipment_issued.emit(player_id, data.faction, equipment)

func _return_duty_equipment(player_id: int) -> void:
	var data = _player_faction_data.get(player_id)
	if not data:
		return
	
	if data.equipment_issued:
		equipment_returned.emit(player_id, data.faction, data.equipment_issued)
		data.equipment_issued = []

func _return_all_equipment(player_id: int) -> void:
	var data = _player_faction_data.get(player_id)
	if not data:
		return
	
	if data.equipment_issued:
		equipment_returned.emit(player_id, data.faction, data.equipment_issued)
		data.equipment_issued = []

func _pay_duty_salary(player_id: int, duty_seconds: int) -> void:
	var data = _player_faction_data.get(player_id)
	if not data:
		return
	
	var faction = FACTIONS[data.faction]
	var rank_data = faction.ranks[data.rank]
	var hourly_salary = rank_data.salary
	var earned = (duty_seconds / 3600.0) * hourly_salary
	
	data.salary_accumulated += earned
	salary_paid.emit(player_id, data.faction, int(earned))

func pay_accumulated_salary(player_id: int) -> int:
	var data = _player_faction_data.get(player_id)
	if not data:
		return 0
	
	var amount = int(data.salary_accumulated)
	data.salary_accumulated = 0.0
	data.last_salary_paid = Time.get_unix_time_from_system()
	salary_paid.emit(player_id, data.faction, amount)
	return amount

## Rank Progression

func add_faction_xp(player_id: int, xp_amount: int) -> Dictionary:
	var data = _player_faction_data.get(player_id)
	if not data or data.faction == "civilian":
		return {"success": false}
	
	data.xp += xp_amount
	var faction = FACTIONS[data.faction]
	var old_rank = data.rank
	var new_rank = old_rank
	
	for i in range(faction.ranks.size()):
		if data.xp >= faction.ranks[i].xp_required:
			new_rank = i
		else:
			break
	
	if new_rank > old_rank:
		data.rank = new_rank
		rank_promoted.emit(player_id, data.faction, old_rank, new_rank)
		
		# Issue new rank equipment
		_issue_duty_equipment(player_id)
		
		return {"success": true, "promoted": true, "old_rank": old_rank, "new_rank": new_rank, "new_rank_name": faction.ranks[new_rank].name}
	
	return {"success": true, "promoted": false, "xp": data.xp, "next_rank_xp": faction.ranks[min(new_rank + 1, faction.ranks.size() - 1)].xp_required}

func join_unit(player_id: int, unit_id: String) -> Dictionary:
	var data = _player_faction_data.get(player_id)
	if not data or data.faction == "civilian":
		return {"success": false, "reason": "no_faction"}
	
	var faction = FACTIONS[data.faction]
	if not faction.units.has(unit_id):
		return {"success": false, "reason": "invalid_unit"}
	
	var unit = faction.units[unit_id]
	if data.rank < unit.min_rank:
		return {"success": false, "reason": "rank_too_low"}
	
	if data.xp < unit.xp_cost:
		return {"success": false, "reason": "insufficient_xp"}
	
	if data.unit != "":
		return {"success": false, "reason": "already_in_unit"}
	
	data.xp -= unit.xp_cost
	data.unit = unit_id
	unit_unlocked.emit(player_id, data.faction, unit_id)
	_issue_duty_equipment(player_id)
	
	return {"success": true, "unit": unit_id}

func leave_unit(player_id: int) -> Dictionary:
	var data = _player_faction_data.get(player_id)
	if not data or data.unit == "":
		return {"success": false, "reason": "not_in_unit"}
	
	var old_unit = data.unit
	data.unit = ""
	_issue_duty_equipment(player_id) # Re-issue base equipment
	return {"success": true, "old_unit": old_unit}

## Mission System

func create_mission(faction: String, mission_type: String, target_data: Dictionary = {}, assigned_players: Array[int] = []) -> int:
	if not FACTIONS.has(faction) or not FACTIONS[faction].activities.has(mission_type):
		return -1
	
	var activity = FACTIONS[faction].activities[mission_type]
	var mission_id = _mission_counter
	_mission_counter += 1
	
	var mission: Dictionary = {
		"id": mission_id,
		"faction": faction,
		"type": mission_type,
		"status": "available", # available, assigned, in_progress, completed, failed, expired
		"created_at": Time.get_unix_time_from_system(),
		"expires_at": Time.get_unix_time_from_system() + activity.cooldown * 2,
		"assigned_players": assigned_players.duplicate(),
		"progress": 0.0,
		"objectives": _generate_objectives(faction, mission_type, target_data),
		"rewards": {"xp": activity.xp, "cash": activity.cash},
		"target_data": target_data.duplicate(true),
		"started_at": 0,
		"completed_at": 0,
	}
	
	_active_missions[mission_id] = mission
	mission_created.emit(mission_id, faction, mission.duplicate(true))
	
	# Auto-assign if players provided
	for player_id in assigned_players:
		assign_mission(mission_id, player_id)
	
	return mission_id

func _generate_objectives(faction: String, mission_type: String, target_data: Dictionary) -> Array[Dictionary]:
	var objectives: Array = []
	var activity = FACTIONS[faction].activities[mission_type]
	
	match mission_type:
		"patrol", "border_patrol", "patrol_facility":
			objectives.append({"type": "reach_waypoints", "count": randi_range(3, 6), "completed": 0, "description": "الوصول إلى نقاط الدورية"})
		"traffic_stop":
			objectives.append({"type": "stop_vehicle", "count": randi_range(2, 4), "completed": 0, "description": "إيقاف مركبات مخالفة"})
		"pursuit":
			objectives.append({"type": "pursue_suspect", "count": 1, "completed": 0, "description": "مطاردة المشتبه به"})
			objectives.append({"type": "arrest_suspect", "count": 1, "completed": 0, "description": "القبض على المشتبه به"})
		"investigation", "drug_bust":
			objectives.append({"type": "collect_evidence", "count": randi_range(3, 5), "completed": 0, "description": "جمع الأدلة"})
			objectives.append({"type": "arrest_suspect", "count": randi_range(1, 3), "completed": 0, "description": "القبض على المتورطين"})
		"arrest":
			objectives.append({"type": "locate_target", "count": 1, "completed": 0, "description": "تحديد مكان المطلوب"})
			objectives.append({"type": "arrest_target", "count": 1, "completed": 0, "description": "القبض على المطلوب"})
		"swat_operation", "hostage_rescue", "ct_operation", "hostage_rescue_guard":
			objectives.append({"type": "breach_entry", "count": 1, "completed": 0, "description": "اقتحام المدخل"})
			objectives.append({"type": "clear_rooms", "count": randi_range(3, 8), "completed": 0, "description": "تطهير الغرف"})
			objectives.append({"type": "secure_hostages", "count": randi_range(1, 5), "completed": 0, "description": "تأمين الرهائن"})
			objectives.append({"type": "extract", "count": 1, "completed": 0, "description": "الانسحاب الآمن"})
		"riot_control":
			objectives.append({"type": "form_line", "count": 1, "completed": 0, "description": "تشكيل خط الدفاع"})
			objectives.append({"type": "disperse_crowd", "count": randi_range(2, 4), "completed": 0, "description": "تفريق الحشد"})
			objectives.append({"type": "arrest_instigators", "count": randi_range(1, 3), "completed": 0, "description": "القبض على المحرضين"})
		"vip_escort", "advance_security":
			objectives.append({"type": "secure_route", "count": 1, "completed": 0, "description": "تأمين الطريق"})
			objectives.append({"type": "escort_vip", "count": 1, "completed": 0, "description": "مرافقة الشخصية"})
			objectives.append({"type": "counter_ambush", "count": 1, "completed": 0, "description": "إحباط كمين"})
		"recon_mission", "direct_action":
			objectives.append({"type": "infiltrate", "count": 1, "completed": 0, "description": "التسلل"})
			objectives.append({"type": "gather_intel", "count": randi_range(2, 4), "completed": 0, "description": "جمع المعلومات"})
			objectives.append({"type": "exfiltrate", "count": 1, "completed": 0, "description": "الخروج الآمن"})
		"emergency_response":
			objectives.append({"type": "reach_scene", "count": 1, "completed": 0, "description": "الوصول للموقع"})
			objectives.append({"type": "treat_patients", "count": randi_range(1, 4), "completed": 0, "description": "معالجة المرضى"})
			objectives.append({"type": "transport_hospital", "count": randi_range(1, 3), "completed": 0, "description": "نقل للمستشفى"})
		"medevac_air":
			objectives.append({"type": "launch_heli", "count": 1, "completed": 0, "description": "إقلاع المروحية"})
			objectives.append({"type": "extract_patient", "count": randi_range(1, 2), "completed": 0, "description": "استخراج المريض"})
			objectives.append({"type": "deliver_hospital", "count": 1, "completed": 0, "description": "تسليم للمستشفى"})
		"tactical_casualty":
			objectives.append({"type": "enter_warm_zone", "count": 1, "completed": 0, "description": "دخول المنطقة الدافئة"})
			objectives.append({"type": "treat_under_fire", "count": randi_range(1, 3), "completed": 0, "description": "علاج تحت النيران"})
			objectives.append({"type": "evacuate_casualty", "count": randi_range(1, 2), "completed": 0, "description": "إخلاء المصاب"})
		"roadside_assistance", "tow_service":
			objectives.append({"type": "reach_vehicle", "count": 1, "completed": 0, "description": "الوصول للمركبة"})
			objectives.append({"type": "perform_service", "count": 1, "completed": 0, "description": "أداء الخدمة"})
		"standard_ride", "airport_run", "package_delivery":
			objectives.append({"type": "pickup_passenger", "count": 1, "completed": 0, "description": "استلام الراكب/الطرد"})
			objectives.append({"type": "deliver_destination", "count": 1, "completed": 0, "description": "تسليم للوجهة"})
	
	return objectives

func assign_mission(mission_id: int, player_id: int) -> bool:
	var mission = _active_missions.get(mission_id)
	if not mission:
		return false
	
	if mission.status != "available":
		return false
	
	var data = _player_faction_data.get(player_id)
	if not data or data.faction != mission.faction:
		return false
	
	if data.current_mission != -1:
		return false
	
	mission.assigned_players.append(player_id)
	mission.status = "assigned"
	data.current_mission = mission_id
	mission_assigned.emit(mission_id, player_id)
	return true

func start_mission(mission_id: int) -> bool:
	var mission = _active_missions.get(mission_id)
	if not mission or mission.status != "assigned":
		return false
	
	mission.status = "in_progress"
	mission.started_at = Time.get_unix_time_from_system()
	mission_updated.emit(mission_id, 0.0, "in_progress")
	return true

func update_mission_progress(mission_id: int, objective_type: String, amount: int = 1) -> Dictionary:
	var mission = _active_missions.get(mission_id)
	if not mission or mission.status != "in_progress":
		return {"success": false}
	
	var updated = false
	for obj in mission.objectives:
		if obj.type == objective_type and obj.completed < obj.count:
			obj.completed += amount
			obj.completed = min(obj.completed, obj.count)
			updated = true
	
	if updated:
		var total_count = 0
		var total_completed = 0
		for obj in mission.objectives:
			total_count += obj.count
			total_completed += obj.completed
		
		mission.progress = total_count > 0 ? float(total_completed) / total_count : 1.0
		mission_updated.emit(mission_id, mission.progress, "in_progress")
		
		if mission.progress >= 1.0:
			return complete_mission(mission_id)
	
	return {"success": true, "progress": mission.progress}

func complete_mission(mission_id: int) -> Dictionary:
	var mission = _active_missions.get(mission_id)
	if not mission:
		return {"success": false}
	
	mission.status = "completed"
	mission.completed_at = Time.get_unix_time_from_system()
	mission.progress = 1.0
	
	var rewards = mission.rewards.duplicate()
	var players_paid: Array = []
	
	for player_id in mission.assigned_players:
		var data = _player_faction_data.get(player_id)
		if data:
			data.current_mission = -1
			data.statistics.missions_completed += 1
			
			# Add faction-specific stats
			if mission.type == "arrest" or mission.type == "pursuit" or mission.type == "drug_bust":
				data.statistics.arrests += 1
			if mission.type == "patrol" or mission.type == "border_patrol" or mission.type == "patrol_facility":
				data.statistics.patrols_done += 1
			
			add_faction_xp(player_id, rewards.xp)
			players_paid.append(player_id)
	
	mission_completed.emit(mission_id, players_paid[0] if players_paid else -1, rewards)
	return {"success": true, "rewards": rewards, "players": players_paid}

func fail_mission(mission_id: int, reason: String) -> void:
	var mission = _active_missions.get(mission_id)
	if not mission:
		return
	
	mission.status = "failed"
	
	for player_id in mission.assigned_players:
		var data = _player_faction_data.get(player_id)
		if data:
			data.current_mission = -1
	
	mission_failed.emit(mission_id, mission.assigned_players[0] if mission.assigned_players else -1, reason)

func get_available_missions(faction: String, player_rank: int) -> Array[Dictionary]:
	var missions: Array = []
	var faction_data = FACTIONS.get(faction, {})
	
	for mission in _active_missions.values():
		if mission.faction != faction or mission.status != "available":
			continue
		
		var activity = faction_data.activities.get(mission.type, {})
		if activity.has("min_rank") and player_rank < activity.min_rank:
			continue
		if activity.has("unit") and mission.target_data.get("unit") != activity.unit:
			continue
		
		missions.append(mission.duplicate(true))
	
	return missions

func get_player_mission(player_id: int) -> Dictionary:
	var data = _player_faction_data.get(player_id)
	if not data or data.current_mission == -1:
		return {}
	return _active_missions.get(data.current_mission, {}).duplicate(true)

## Gang System

func create_gang(leader_id: int, gang_name: String, gang_tag: String) -> Dictionary:
	if _gang_data.has(gang_name):
		return {"success": false, "reason": "name_taken"}
	
	if gang_tag.length() < 2 or gang_tag.length() > 5:
		return {"success": false, "reason": "invalid_tag"}
	
	for g in _gang_data.values():
		if g.tag == gang_tag:
			return {"success": false, "reason": "tag_taken"}
	
	_gang_data[gang_name] = {
		"name": gang_name,
		"tag": gang_tag.to_upper(),
		"leader": leader_id,
		"members": {leader_id: {"rank": 5, "joined_at": Time.get_unix_time_from_system(), "contribution": 0}},
		"territories": {},
		"bank": 0,
		"reputation": 0,
		"wars": {},
		"allies": [],
		"enemies": [],
		"created_at": Time.get_unix_time_from_system(),
	}
	
	return {"success": true, "gang_name": gang_name}

func join_gang(player_id: int, gang_name: String) -> Dictionary:
	var gang = _gang_data.get(gang_name)
	if not gang:
		return {"success": false, "reason": "gang_not_found"}
	
	if gang.members.has(player_id):
		return {"success": false, "reason": "already_member"}
	
	gang.members[player_id] = {"rank": 0, "joined_at": Time.get_unix_time_from_system(), "contribution": 0}
	return {"success": true}

func leave_gang(player_id: int) -> Dictionary:
	for gang_name, gang in _gang_data:
		if gang.members.has(player_id):
			if gang.leader == player_id:
				# Disband or transfer leadership
				if gang.members.size() > 1:
					# Find highest rank member
					var new_leader = -1
					var highest_rank = -1
					for m_id, m_data in gang.members:
						if m_id != player_id and m_data.rank > highest_rank:
							highest_rank = m_data.rank
							new_leader = m_id
					if new_leader != -1:
						gang.leader = new_leader
						gang.members[new_leader].rank = 5
					else:
						_gang_data.erase(gang_name)
						return {"success": true, "disbanded": true}
				else:
					_gang_data.erase(gang_name)
					return {"success": true, "disbanded": true}
			else:
				gang.members.erase(player_id)
			return {"success": true}
	
	return {"success": false, "reason": "not_in_gang"}

func get_gang_data(gang_name: String) -> Dictionary:
	return _gang_data.get(gang_name, {}).duplicate(true)

func get_player_gang(player_id: int) -> String:
	for gang_name, gang in _gang_data:
		if gang.members.has(player_id):
			return gang_name
	return ""

## Statistics & Leaderboards

func get_faction_leaderboard(faction: String, stat: String = "xp", limit: int = 10) -> Array[Dictionary]:
	var entries: Array = []
	
	for player_id, data in _player_faction_data:
		if data.faction == faction:
			entries.append({
				"player_id": player_id,
				"rank": data.rank,
				"xp": data.xp,
				"missions": data.statistics.missions_completed,
				"arrests": data.statistics.arrests,
			})
	
	entries.sort_custom(self, "_sort_by_stat", stat)
	return entries.slice(0, limit)

func _sort_by_stat(a: Dictionary, b: Dictionary, stat: String) -> int:
	if stat == "xp":
		return 1 if a.xp < b.xp else -1
	elif stat == "missions":
		return 1 if a.missions < b.missions else -1
	elif stat == "arrests":
		return 1 if a.arrests < b.arrests else -1
	return 0

func cleanup_expired_missions() -> void:
	var now = Time.get_unix_time_from_system()
	var to_remove: Array = []
	
	for mission_id, mission in _active_missions:
		if mission.expires_at < now and mission.status in ["available", "assigned"]:
			to_remove.append(mission_id)
		elif mission.status == "in_progress" and mission.started_at > 0:
			# Mission timeout (2 hours max)
			if now - mission.started_at > 7200:
				fail_mission(mission_id, "timeout")
	
	for mid in to_remove:
		_active_missions.erase(mid)

func get_faction_stats(faction: String) -> Dictionary:
	var total_members = 0
	var on_duty = 0
	var total_xp = 0
	var rank_distribution: Dictionary = {}
	
	for data in _player_faction_data.values():
		if data.faction == faction:
			total_members += 1
			total_xp += data.xp
			if data.duty_status:
				on_duty += 1
			var rank_name = FACTIONS[faction].ranks[data.rank].name
			rank_distribution[rank_name] = rank_distribution.get(rank_name, 0) + 1
	
	return {
		"total_members": total_members,
		"on_duty": on_duty,
		"total_xp": total_xp,
		"average_xp": total_members > 0 ? total_xp / total_members : 0,
		"rank_distribution": rank_distribution,
	}
