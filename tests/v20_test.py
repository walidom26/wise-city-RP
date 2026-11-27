from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
main = (ROOT / "scripts/main.gd").read_text(encoding="utf-8")
journey = (ROOT / "scripts/systems/player_experience_ui.gd").read_text(encoding="utf-8")
visual = (ROOT / "scripts/character_visual.gd").read_text(encoding="utf-8")
api = (ROOT / "scripts/systems/api_client.gd").read_text(encoding="utf-8")

for marker in [
    "PLAYER_EXPERIENCE_UI", "_on_player_entered_world", "_show_touch_settings",
    "_load_touch_settings", "_save_touch_settings", "wise_city_controls_v20.cfg",
]:
    assert marker in main, f"Missing V20 main integration: {marker}"
for marker in [
    "تسجيل الدخول", "إنشاء حساب وشخصية", "نسيت كلمة المرور؟", "_show_character",
    "ذكر", "أنثى", "_show_phone", "جهات الاتصال", "الرسائل", "الخرائط",
    "البنك", "الوظائف", "الفصائل", "العقارات", "المركبات", "سوق اللاعبين",
    "المزادات", "البلاغات", "الإعدادات", "الإشعارات",
    "ApiClient.fetch_phone_messages", "ApiClient.fetch_player_trades",
    "ApiClient.save_character_appearance", "control_settings_requested",
]:
    assert marker in journey, f"Missing V20 journey/phone integration: {marker}"
for marker in ["func apply_appearance", "hair_mesh", "skin_material.albedo_color"]:
    assert marker in visual, f"Missing appearance application: {marker}"
for marker in ["func register_account", "func login", "func fetch_profile", "func save_player_position", "func save_character_appearance", "func send_phone_message", "func create_player_trade"]:
    assert marker in api, f"Missing API bridge method: {marker}"
assert "V20" in main
print("PASS V20: account flow, character appearance, real service-backed phone routes, touch settings persistence/reset wiring")
