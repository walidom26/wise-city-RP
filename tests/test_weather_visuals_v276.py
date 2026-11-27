from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
weather = (ROOT / 'scripts/systems/weather_visuals.gd').read_text(encoding='utf-8')
main = (ROOT / 'scripts/main.gd').read_text(encoding='utf-8')
assert 'GPUParticles3D' in weather
assert 'ParticleProcessMaterial' in weather
assert '"rain", "storm"' in weather
assert '"snow"' in weather
assert '"fog", "storm"' in weather
assert 'follow_target.global_position' in weather
assert 'weather_visuals.configure(player, world_environment)' in main
assert 'weather_visuals.set_weather(world_weather, bool(touch_settings.get("weather_effects", true)))' in main
assert 'world_weather = str(state.get("weather", "clear"))' in main
print('PASS: rain/storm GPU precipitation path exists')
print('PASS: snow GPU precipitation path exists')
print('PASS: fog/storm atmospheric path exists')
print('PASS: weather visuals follow the local player')
print('PASS: server world-state and user graphics preference are wired')
print('NOTE: Godot import/render/device validation still required')
