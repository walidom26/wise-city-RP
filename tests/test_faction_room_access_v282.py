from pathlib import Path
api=Path('scripts/systems/api_client.gd').read_text(encoding='utf-8')
backend=Path('backend/app/factions_v27.py').read_text(encoding='utf-8')
assert 'func check_v27_faction_room_access(faction_id: String, room_id: String)' in api
assert '"/v27/factions/rooms/access"' in api
assert '@app.post("/v27/factions/rooms/access")' in backend
assert 'reason":"wrong_faction"' in backend
assert 'reason":"off_duty"' in backend
assert 'reason":"rank_too_low"' in backend
assert 'reason":"wrong_unit"' in backend
assert '@app.get("/v27/factions/facilities")' in backend
print('V28.2 faction room access client/server bridge: PASS')
