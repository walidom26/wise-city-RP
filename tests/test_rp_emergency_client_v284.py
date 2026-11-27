from pathlib import Path
root=Path(__file__).resolve().parents[1]
api=(root/"scripts/systems/api_client.gd").read_text()
ui=(root/"scripts/systems/player_experience_ui.gd").read_text()
backend=(root/"backend/app/main.py").read_text()
required_api=[
 "create_rp_emergency_incident","fetch_rp_emergency_incidents","claim_rp_emergency_incident",
 "update_rp_emergency_incident","treat_rp_emergency_patient","fetch_rp_emergency_history"
]
for symbol in required_api:
    assert f"func {symbol}" in api, symbol
for route in [
 "/rp/emergency/incidents","/rp/emergency/incidents/{incident_id}/claim",
 "/rp/emergency/incidents/{incident_id}/status","/rp/emergency/incidents/{incident_id}/treat",
 "/rp/emergency/incidents/{incident_id}/history"
]:
    assert route in backend, route
assert '["الطوارئ 911","emergency"]' in ui
assert '"emergency": "الطوارئ 911"' in ui or '"emergency":"الطوارئ 911"' in ui
for label in ["إرسال نداء إسعاف EMS","استلام البلاغ","تسجيل الوصول إلى الموقع","إنعاش متقدم"]:
    assert label in ui, label
assert "_divider()" not in ui
print("PASS: V28.4 phone app, Godot API bridge, and server endpoint wiring")
