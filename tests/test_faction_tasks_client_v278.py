from pathlib import Path
root=Path(__file__).resolve().parents[1]
s=(root/'scripts/systems/api_client.gd').read_text()
for method in ('fetch_v27_faction_tasks','claim_v27_faction_task','complete_v27_faction_task'):
    assert f'func {method}(' in s,method
for faction in ('police','army','republican_guard','ems','government','mechanic','taxi','media','gang'):
    assert f'"{faction}"' in s
print('PASS: Godot REST bridge exposes faction task list/claim/complete and all nine faction facility IDs')
