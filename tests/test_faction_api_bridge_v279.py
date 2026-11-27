from pathlib import Path
root=Path(__file__).resolve().parents[1]
s=(root/'scripts/systems/api_client.gd').read_text()
required={
 'func fetch_v27_faction_tasks(': '/v27/factions/tasks',
 'func claim_v27_faction_task(': '/v27/factions/tasks/claim',
 'func complete_v27_faction_task(': '/v27/factions/tasks/complete',
 'func start_v27_faction_duty(': '/v27/factions/duty/start',
 'func end_v27_faction_duty(': '/v27/factions/duty/end',
 'func fetch_v27_faction_duty_status(': '/v27/factions/duty/status',
}
for method,path in required.items():
    assert method in s, method
    assert path in s, path
backend=(root/'backend/app/factions_v27.py').read_text()
for route in required.values(): assert route in backend, route
print('PASS: Godot API client and FastAPI expose faction task and duty actions')

assert "/v27/factions/members/dismiss" in (root/"backend/app/factions_v27.py").read_text()
print("PASS: V28 faction dismissal route registered")
