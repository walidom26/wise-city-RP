from pathlib import Path
root=Path(__file__).resolve().parents[1]
api=(root/'scripts/systems/api_client.gd').read_text()
ui=(root/'scripts/systems/player_experience_ui.gd').read_text()
backend=(root/'backend/app/v28_civic.py').read_text()
sqlite_migration=(root/'backend/migrations/V28.5_SQLITE_FROM_V28.4.sql').read_text()
postgres_migration=(root/'backend/migrations/V28.5_POSTGRES_FROM_V28.4.sql').read_text()
for fn in ['fetch_v28_civic_identity','apply_v28_driver_license','fetch_v28_license_questions','submit_v28_license_exam','decide_v28_driver_license','register_v28_owned_vehicle','fetch_v28_road_check']:
    assert f'func {fn}' in api, fn
for route in ['/rp/civic/identity','/rp/civic/licenses/apply','/rp/civic/licenses/exam/questions','/written-exam','/decision','/register','/road-check']:
    assert route in backend, route
for label in ['الهوية والتراخيص','فتح اختبار قواعد المرور','تسجيل المركبة','فحص مروري للمركبة']:
    assert label in ui, label
assert '_show_v28_license_exam(payload)' in ui
assert 'exam_correct' not in ui
assert 'DROP TABLE' not in sqlite_migration.upper() and 'DROP TABLE' not in postgres_migration.upper()
assert 'SERIAL PRIMARY KEY' in postgres_migration and 'AUTOINCREMENT' in sqlite_migration
print('PASS: V28.5 civic app, API bridge, private exam question delivery, licensing and registration UI wiring')
