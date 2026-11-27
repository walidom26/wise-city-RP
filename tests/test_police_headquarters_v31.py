from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
main = (ROOT / "scripts/main.gd").read_text(encoding="utf-8")
hq = (ROOT / "scripts/police_headquarters.gd").read_text(encoding="utf-8")
api = (ROOT / "scripts/systems/api_client.gd").read_text(encoding="utf-8")

assert 'preload("res://scripts/police_headquarters.gd")' in main
assert 'POLICE_HEADQUARTERS.build(interior_root, offset)' in main
assert 'range(4)' in hq and 'FLOOR_HEIGHT := 4.25' in hq
assert 'range(10)' in hq and 'HQ_RangeTarget_%d' in hq
assert '"garage"' in hq and '"return_vehicle"' in hq
assert '"elevator"' in hq and '"investigations"' in hq and '"missions"' in hq
assert '"warrants"' in hq and '"custody"' in hq
assert 'helipad' not in hq.lower() and 'helipad' not in main.lower()
assert '_interact_police_hq()' in main
assert 'ApiClient.check_v27_faction_room_access("police", room_id)' in main
assert 'ApiClient.fetch_v27_faction_tasks()' in main
assert 'ApiClient.fetch_v27_faction_fleet()' in main
assert 'ApiClient.start_v27_faction_duty()' in main
assert 'func issue_v23_police_fine' in api
for operation in [
    'fetch_v23_police_equipment_catalog', 'purchase_v23_police_equipment',
    'issue_v23_police_equipment', 'return_v23_police_equipment',
    'fetch_v23_training_exam', 'submit_v23_training_exam',
    'book_v23_police_custody', 'release_v23_police_custody',
    'manage_v23_police_warrant', 'file_court_case', 'submit_case_evidence',
]:
    assert operation in api, f"Missing API method: {operation}"
for ui in [
    '_show_police_equipment', '_show_police_training_exam',
    '_show_police_custody_panel', '_show_police_warrants',
    '_show_court_cases', '_show_evidence_form', '_show_police_range_training',
]:
    assert f'func {ui}' in main, f"Missing UI: {ui}"
assert 'Control.LAYOUT_DIRECTION_RTL' in main
assert (ROOT / "tests/test_police_headquarters_runtime.gd").exists()
assert (ROOT / "backend/tests/test_police_systems_v32.py").exists()
print("PASS: police HQ structure, ten practice targets, Arabic services UI/API wiring, no helipad, runtime/backend test artifacts")
