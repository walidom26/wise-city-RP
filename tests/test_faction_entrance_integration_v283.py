from pathlib import Path
main = Path('scripts/main.gd').read_text(encoding='utf-8')
api = Path('scripts/systems/api_client.gd').read_text(encoding='utf-8')
backend = Path('backend/app/factions_v27.py').read_text(encoding='utf-8')
assert 'var pending_landmark: Dictionary = {}' in main
assert 'ApiClient.check_v27_faction_room_access(str(access.faction_id), str(access.room_id))' in main
assert '"v27_faction_room_access":' in main
assert 'bool(payload.get("allowed", false))' in main
assert 'player.global_position.distance_to(target_position) <= 15.0' in main
assert '_enter_interior(str(target.get("name", "المبنى"))' in main
assert '_landmark_access(str(nearest.role))' in main
for role in [
    '"Police": return {"faction_id":"police", "room_id":"public_lobby"}',
    '"Hospital": return {"faction_id":"ems", "room_id":"reception"}',
    '"Republican Guard": return {"faction_id":"republican_guard", "room_id":"reception"}',
    '"Government": return {"faction_id":"government", "room_id":"citizen_services"}',
    '"Mountain Military": return {"faction_id":"army", "room_id":"gate"}',
    '"Mechanic": return {"faction_id":"mechanic", "room_id":"service_reception"}',
    '"Taxi": return {"faction_id":"taxi", "room_id":"dispatch_desk"}',
]:
    assert role in main, role
assert 'func check_v27_faction_room_access(faction_id: String, room_id: String)' in api
assert 'elif role == "Mechanic":' in main
assert 'elif role == "Taxi":' in main
assert '@app.post("/v27/factions/rooms/access")' in backend
print('V28.3 server-verified city facility entrance integration: PASS')
