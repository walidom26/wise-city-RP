#!/usr/bin/env python3
"""Static integrity checks; these do not replace importing/running the project in Godot."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

def require(condition, message):
    if not condition:
        raise SystemExit("FAIL: " + message)
    print("PASS: " + message)

project = (ROOT / "project.godot").read_text(encoding="utf-8")
require('run/main_scene="res://scenes/main.tscn"' in project, "main scene configured")
require('GameCore="*res://scripts/systems/game_core.gd"' in project, "GameCore autoload configured")
scene = (ROOT / "scenes/main.tscn").read_text(encoding="utf-8")
require("res://scripts/main.gd" in scene, "main scene references main script")
for rel in ["scripts/main.gd", "scripts/player.gd", "scripts/vehicle.gd", "scripts/systems/game_core.gd", "scripts/systems/economy_transactions.gd", "scripts/systems/faction_rules.gd", "scripts/systems/vehicle_ownership.gd"]:
    require((ROOT / rel).is_file(), f"required file exists: {rel}")
world = json.loads((ROOT / "data/world_catalog.json").read_text(encoding="utf-8"))
require("factions" in world and "locations" in world and "vehicles" in world, "world catalog has core sections")
factions = {str(f.get("id")): f for f in world["factions"]}
require("police" in factions and "republican_guard" in factions, "Police and Republican Guard are catalogued")
require("civil_protection" not in factions, "Civil Protection faction is absent")
require("swat" in factions and factions["swat"].get("parent") == "police", "SWAT is subordinate to Police")
for asset in (ROOT / "assets/textures").glob("*.png"):
    require(asset.stat().st_size > 1000, f"texture asset non-empty: {asset.name}")
print("Static checks passed. Godot import/runtime and multiplayer tests remain required.")

for rel in [
    "scripts/systems/account_service.gd",
    "scripts/systems/phone_service.gd",
    "scripts/systems/vehicle_registry.gd",
    "scripts/systems/court_service.gd",
    "scripts/systems/admin_service.gd",
    "scripts/systems/chat_service.gd",
]:
    require((ROOT / rel).is_file(), f"V09 service exists: {rel}")
for autoload in ["AccountService", "PhoneService", "VehicleRegistry", "CourtService", "AdminService", "ChatService"]:
    require(f'{autoload}="*res://scripts/systems/' in project, f"{autoload} autoload configured")
vehicles = json.loads((ROOT / "data/vehicles_catalog.json").read_text(encoding="utf-8"))
require(len(vehicles.get("classes", [])) >= 15, "vehicle catalogue has 15+ classes")
print("V09 static checks passed. This still does not prove Godot parser/runtime correctness.")

require((ROOT / "scripts/systems/network_session.gd").is_file(), "ENet session scaffold exists")
require('NetworkSession="*res://scripts/systems/network_session.gd"' in project, "NetworkSession autoload configured")

require((ROOT / "scripts/systems/api_client.gd").is_file(), "Godot REST API client exists")
require('ApiClient="*res://scripts/systems/api_client.gd"' in project, "ApiClient autoload configured")
require((ROOT / "backend/app/main.py").is_file(), "backend API source exists")
require((ROOT / "backend/docker-compose.yml").is_file(), "PostgreSQL deployment compose exists")
for rel in ["backend/app/main.py", "backend/sql/schema_postgresql.sql", "backend/tests/smoke_test.py", "docs/IMPLEMENTATION_STATUS_V11_AR.md"]:
    require((ROOT / rel).is_file(), f"V11 file exists: {rel}")
backend_source = (ROOT / "backend/app/main.py").read_text(encoding="utf-8")
for route in ["/ws/world/{room}", "/jobs/complete", "/factions/apply", "/vehicles/buy", "/properties/buy", "/chat/messages", "/admin/tickets", "/support/tickets"]:
    require(route in backend_source, f"V11 backend route exists: {route}")
print("V11 static integrity checks passed; Godot runtime still requires device verification.")

# V12 server feature routes and content catalog checks
v12_routes = ["/friends/request", "/dispatch/calls", "/court/cases", "/auction/listings", "/business/collect", "/factions/salary", "/properties/{property_id}/access", "/character/appearance", "/vehicles/{vehicle_id}/service", "/inventory/use"]
for route in v12_routes:
    require(route in backend_source, f"V12 backend route exists: {route}")
roleplay = json.loads((ROOT / "data/roleplay_catalog_v12.json").read_text(encoding="utf-8"))
require(len(roleplay["world_regions"]) >= 10, "V12 world region content catalog exists")
require(any(f["id"] == "republican_guard" for f in roleplay["factions"]), "V12 Republican Guard ranks catalogued")
require(any(f["id"] == "swat" and f["parent"] == "police" for f in roleplay["factions"]), "V12 SWAT remains a Police unit")
require("civil_protection" not in [f["id"] for f in roleplay["factions"]], "V12 does not add Civil Protection")
require((ROOT / "docs/IMPLEMENTATION_STATUS_V12_AR.md").is_file(), "V12 implementation status document exists")
print("V12 static integrity checks passed; Godot runtime still requires device verification.")

require((ROOT / "backend/migrations/V12_SQLITE_FROM_V11.sql").is_file(), "V12 SQLite migration for existing V11 database exists")

# V13 backend/API bridge additions
for route in ["/licenses/request", "/admin/licenses", "/player-reports", "/admin/player-reports", "/gangs/territories", "/rewards/daily"]:
    require(route in backend_source, f"V13 backend route exists: {route}")
api_client = (ROOT / "scripts/systems/api_client.gd").read_text(encoding="utf-8")
for method in ["request_driving_license", "submit_player_report", "fetch_gang_territories", "claim_daily_reward", "review_license_request"]:
    require(f"func {method}" in api_client, f"Godot API bridge method exists: {method}")
for rel in ["backend/migrations/V13_SQLITE_FROM_V12.sql", "backend/migrations/V13_POSTGRES_FROM_V12.sql", "docs/IMPLEMENTATION_STATUS_V13_AR.md"]:
    require((ROOT / rel).is_file(), f"V13 delivery file exists: {rel}")
print("V13 static integrity checks passed; Godot runtime and Android export still require device testing.")

# V15: phone inbox, crafting, achievements and player-to-player item market.
v15_routes = [
    '/phone/messages', '/phone/messages/{message_id}/read',
    '/crafting/recipes', '/crafting/craft',
    '/progression/achievements', '/progression/achievements/{achievement_key}/claim',
    '/market/trades', '/market/trades/{listing_id}/buy', '/market/trades/{listing_id}/cancel',
    '/admin/players', '/admin/players/{target_account_id}', '/admin/players/teleport',
]
backend_source = (ROOT / 'backend/app/main.py').read_text(encoding='utf-8')
for route in v15_routes:
    assert route in backend_source, f'Missing V15 route: {route}'
    print(f'PASS: V15 backend route exists: {route}')
api_source = (ROOT / 'scripts/systems/api_client.gd').read_text(encoding='utf-8')
for method in ['send_phone_message', 'fetch_phone_messages', 'mark_phone_message_read', 'craft_item', 'fetch_achievements', 'claim_achievement', 'create_player_trade', 'buy_player_trade', 'cancel_player_trade', 'fetch_admin_players', 'fetch_admin_player_detail', 'admin_teleport_player']:
    assert f'func {method}(' in api_source, f'Missing V15 Godot API bridge method: {method}'
    print(f'PASS: V15 Godot API bridge method exists: {method}')
for path in ['backend/migrations/V15_SQLITE_FROM_V14.sql','backend/migrations/V15_POSTGRES_FROM_V14.sql','backend/tests/v15_test.py','docs/IMPLEMENTATION_STATUS_V15_AR.md','docs/CHANGELOG_V15_AR.md']:
    assert (ROOT / path).is_file(), f'Missing V15 delivery file: {path}'
    print(f'PASS: V15 delivery file exists: {path}')
print('V15 static integrity checks passed; Godot runtime and Android export still require device testing.')

# V17 delivery integrity checks
root = Path(__file__).resolve().parents[1]
for rel in [
    "backend/migrations/V17_SQLITE_FROM_V16.sql",
    "backend/migrations/V17_POSTGRES_FROM_V16.sql",
    "backend/tests/v17_test.py",
    "docs/IMPLEMENTATION_STATUS_V17_AR.md",
    "docs/CHANGELOG_V17_AR.md",
]:
    assert (root / rel).is_file(), f"Missing V17 delivery file: {rel}"
api = (root / "scripts/systems/api_client.gd").read_text(encoding="utf-8")
for method in ["fetch_faction_capabilities", "authorize_faction_action", "fetch_guard_headquarters_access", "grant_guard_vehicle_permit", "fetch_admin_faction_members", "assign_admin_faction_unit", "set_admin_faction_rank"]:
    assert f"func {method}(" in api, f"Missing Godot API method: {method}"
print("PASS: V17 delivery files and Godot API methods")

# V18: procedural rig, connected districts, zone-policy endpoints and migration files.
for rel in [
    "scripts/character_visual.gd",
    "backend/migrations/V18_SQLITE_FROM_V17.sql",
    "backend/migrations/V18_POSTGRES_FROM_V17.sql",
    "backend/tests/v18_test.py",
    "docs/IMPLEMENTATION_STATUS_V18_AR.md",
    "docs/CHANGELOG_V18_AR.md",
]:
    require((ROOT / rel).is_file(), f"V18 delivery file exists: {rel}")
character_source = (ROOT / "scripts/character_visual.gd").read_text(encoding="utf-8")
require("Skeleton3D" in character_source and '"LeftUpperLeg"' in character_source and '"RightUpperArm"' in character_source, "V18 articulated Skeleton3D rig and limb bones exist")
main_source = (ROOT / "scripts/main.gd").read_text(encoding="utf-8")
require("_build_v18_connected_regions" in main_source, "V18 connected outer districts builder exists")
require('"Winter Palace"' in main_source and '"Mountain Military"' in main_source, "V18 winter and mountain interiors are addressable")
for route in ["/admin/world-zones", "/world-zones", "/world-zones/me", "/combat/authorize"]:
    require(route in backend_source, f"V18 backend route exists: {route}")
for method in ["fetch_world_zones", "fetch_my_world_zone", "request_combat_authorization"]:
    require(f"func {method}(" in api_source, f"V18 Godot API bridge method exists: {method}")
require(any(x["id"] == "winter_palace" for x in world["locations"]), "V18 winter palace location catalogued")
require(any(x["id"] == "mountain_outpost" for x in world["locations"]), "V18 mountain outpost location catalogued")
print("V18 static integrity checks passed; Godot parser/runtime and Android export remain unverified.")

# V23 official factions: API enforcement, Godot bridge, migration, acceptance test and audit documents.
v23_module = (ROOT / "backend/app/factions_v23.py").read_text(encoding="utf-8")
for route in ["/v23/factions/catalog", "/v23/police/actions", "/v23/army/missions", "/v23/guard/headquarters", "/v23/ems/treat"]:
    require(route in v23_module, f"V23 backend route exists: {route}")
for method in ["fetch_v23_faction_catalog", "perform_v23_police_action", "issue_v23_police_fine", "create_v23_army_mission", "fetch_v23_guard_headquarters", "treat_v23_ems_patient"]:
    require(f"func {method}(" in api_source, f"V23 Godot API bridge method exists: {method}")
for rel in ["backend/tests/v23_test.py", "backend/migrations/V23_SQLITE_FROM_V22.sql", "backend/migrations/V23_POSTGRES_FROM_V22.sql", "docs/CHANGELOG_V23_AR.md", "docs/AUDIT_V23_AR.md", "docs/IMPLEMENTATION_STATUS_V23_AR.md"]:
    require((ROOT / rel).is_file(), f"V23 delivery file exists: {rel}")
print("V23 static integrity checks passed; visual world interaction and Android export remain unverified.")

# V26.2 integration: real admin/social bridges and world presentation wiring.
v26_source = (ROOT / "backend/app/v26_world.py").read_text(encoding="utf-8")
for route in ["/social/gifts", "/social/groups", "/social/groups/{group_id}/leave", "/social/groups/{group_id}/members/{member_id}"]:
    require(route in v26_source, f"V26.2 backend route exists: {route}")
for method in ["gift_history", "groups", "group_detail", "leave_group", "group_member_action"]:
    require(f"func {method}" in (ROOT / "scripts/systems/v26_world_service.gd").read_text(encoding="utf-8"), f"V26.2 Godot bridge method exists: {method}")
for rel in ["scripts/systems/admin_dashboard.gd", "scripts/systems/v26_social_dashboard.gd", "assets/asset_manifest.json", "docs/AUDIT_V26.2_AR.md", "README_AR.md"]:
    require((ROOT / rel).is_file(), f"V26.2 delivery file exists: {rel}")
main_v262 = (ROOT / "scripts/main.gd").read_text(encoding="utf-8")
require("_apply_world_state" in main_v262 and "world_sun.shadow_enabled" in main_v262, "V26.2 world presentation and graphics settings are wired")
print("V26.2 static integration checks passed; device/Android/audio-server tests remain external.")

# V27.1.2 original vehicle asset pack and runtime integration.
vehicle_assets = json.loads((ROOT / "assets/models/vehicles/vehicle_asset_manifest.json").read_text(encoding="utf-8"))
require(vehicle_assets.get("count") == 25 and len(vehicle_assets.get("vehicles", [])) == 25, "V27.1.2 includes 25 original vehicle GLBs")
require((ROOT / "scripts/vehicle_visual_factory.gd").is_file(), "V27.1.2 vehicle visual factory exists")
main_source = (ROOT / "scripts/main.gd").read_text(encoding="utf-8")
require("VEHICLE_VISUAL_FACTORY.apply_model(vehicle, model_id" in main_source, "Owned vehicle spawn loads model-specific GLB")
require("VEHICLE_VISUAL_FACTORY.apply_model(vehicle, faction_model_id" in main_source, "Faction vehicle dispatch loads faction-specific GLB")
require((ROOT / "tools/generate_vehicle_fleet.py").is_file(), "V27.1.2 original vehicle generator included")
print("V27.1.2 vehicle asset integration static checks passed; Godot import/runtime remains unverified in this environment.")
require('معاينة شكل المركبة المحددة في العالم' in main_source, "V27.1.2 local civilian vehicle preview control exists")
require('معاينة مركبة الفصيل المحددة' in main_source, "V27.1.2 local faction vehicle preview control exists")

# V37 open-world expansion: connected driveable regions, collision surface and zone catalog.
world_expansion_source = (ROOT / "scripts/world_expansion.gd").read_text(encoding="utf-8")
require('WORLD_EXPANSION = preload("res://scripts/world_expansion.gd")' in main_source, "V37 world expansion script is integrated into the main scene")
require('"ConnectedDriveableRoadNetwork"' in world_expansion_source and 'shape.set_faces(_road_faces)' in world_expansion_source, "V37 connected roads have a collision mesh")
require('func is_slippery(position: Vector3)' in world_expansion_source, "V37 snowy route has a slippery-surface gameplay check")
require((ROOT / "tests/test_world_expansion_runtime.gd").is_file(), "V37 Godot runtime route test exists")
v37_location_ids = {str(item.get("id")) for item in world["locations"]}
for location_id in ["downtown_skyline", "old_town", "oasis_estates", "industrial_district", "international_port", "international_airport", "desert_raceway", "military_highlands", "north_ice_palace", "north_festival_square", "gang_harbor_yard", "gang_desert_relay", "gang_north_market"]:
    require(location_id in v37_location_ids, f"V37 world location catalogued: {location_id}")
print("V37 world-expansion static checks passed; Android device/export validation remains external.")
