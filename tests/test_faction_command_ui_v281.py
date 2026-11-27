from pathlib import Path

ui = Path('scripts/systems/player_experience_ui.gd').read_text(encoding='utf-8')
api = Path('scripts/systems/api_client.gd').read_text(encoding='utf-8')
backend = Path('backend/app/factions_v27.py').read_text(encoding='utf-8')

assert 'func _show_v27_faction_roster(payload: Dictionary)' in ui
assert '"v27_faction_roster":' in ui
assert 'ApiClient.set_v27_faction_member_rank(account_id, new_rank)' in ui
assert 'ApiClient.set_v27_faction_member_unit(account_id, unit_input.text.strip_edges())' in ui
assert 'ApiClient.dismiss_v27_faction_member(account_id, reason)' in ui
assert 'func dismiss_v27_faction_member(account_id: int, reason: String)' in api
assert '@app.get("/v27/factions/roster")' in backend
assert '@app.post("/v27/factions/members/dismiss")' in backend
print('V28.1 faction command UI bridge: PASS')
