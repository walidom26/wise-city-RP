#!/usr/bin/env python3
"""V46 regression checks for original audio integration and faction-aware dispatch."""
import unittest
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

class V46AudioDispatchTests(unittest.TestCase):
    def test_audio_assets_are_valid_pcm_wav(self):
        paths = [
            "assets/audio/vehicles/engine_loop.wav",
            "assets/audio/vehicles/brake_squeal.wav",
            "assets/audio/vehicles/tire_skid_loop.wav",
            "assets/audio/world/city_ambience_loop.wav",
        ]
        for rel in paths:
            path = ROOT / rel
            self.assertTrue(path.is_file(), rel)
            with wave.open(str(path), "rb") as audio:
                self.assertEqual(audio.getnchannels(), 1)
                self.assertEqual(audio.getsampwidth(), 2)
                self.assertEqual(audio.getframerate(), 22050)
                self.assertGreater(audio.getnframes(), 5000)

    def test_vehicle_audio_is_attached_without_replacing_physics(self):
        vehicle = (ROOT / "scripts/vehicle.gd").read_text(encoding="utf-8")
        audio = (ROOT / "scripts/systems/vehicle_audio.gd").read_text(encoding="utf-8")
        self.assertIn('VehicleAudioScript.new()', vehicle)
        self.assertIn('add_child(_vehicle_audio)', vehicle)
        self.assertIn('ENGINE_STREAM', audio)
        self.assertIn('brake_held', audio)
        self.assertIn('handbrake_held', audio)
        self.assertIn('pitch_scale', audio)
        self.assertIn('AudioStreamWAV.LOOP_FORWARD', audio)

    def test_world_ambience_is_integrated(self):
        main = (ROOT / "scripts/main.gd").read_text(encoding="utf-8")
        audio = (ROOT / "scripts/systems/world_audio.gd").read_text(encoding="utf-8")
        self.assertIn('WORLD_AUDIO_SCRIPT.new()', main)
        self.assertIn('CITY_STREAM', audio)
        self.assertIn('_player.play()', audio)
        self.assertIn('AudioStreamWAV.LOOP_FORWARD', audio)

    def test_dispatch_routes_by_independent_faction(self):
        dispatch = (ROOT / "scripts/systems/dispatch_system.gd").read_text(encoding="utf-8")
        for faction in ['"police"', '"army"', '"republican_guard"', '"ems"', '"mechanic"', '"taxi"']:
            self.assertIn(faction + ':', dispatch)
        self.assertIn('static func accept_faction_call', dispatch)
        self.assertIn('return accept_call(calls, call_id, unit_id, allowed)', dispatch)
        self.assertNotIn('"swat":', dispatch)  # units do not become independent factions

if __name__ == "__main__":
    unittest.main(verbosity=2)
