import json
import os
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from app.server_directory import configured_servers, public_directory


def test_default_directory(monkeypatch):
    monkeypatch.delenv("GAME_SERVERS_JSON", raising=False)
    monkeypatch.setenv("GAME_SERVER_ID", "main")
    monkeypatch.setenv("GAME_SERVER_CAPACITY", "800")
    data = public_directory(local_online=12)
    assert data["servers"][0]["server_id"] == "main"
    assert data["servers"][0]["capacity"] == 800
    assert data["servers"][0]["online"] == 12
    assert data["servers"][0]["measured_capacity"] is False


def test_configured_future_servers(monkeypatch):
    monkeypatch.setenv("GAME_SERVERS_JSON", json.dumps([
        {"server_id": "main", "name": "Main", "capacity": 800, "status": "online"},
        {"server_id": "city-2", "name": "City 2", "capacity": 800, "ws_url": "wss://city-2.example/ws"},
        {"server_id": "city-2", "name": "duplicate"},
    ]))
    data = public_directory(local_online=10, local_server_id="main")
    assert [s["server_id"] for s in data["servers"]] == ["main", "city-2"]
    assert data["servers"][1]["online"] is None
    assert data["servers"][1]["ws_url"].startswith("wss://")


def test_invalid_ws_is_ignored_to_default(monkeypatch):
    monkeypatch.setenv("GAME_SERVERS_JSON", "not-json")
    monkeypatch.setenv("GAME_SERVER_WS_URL", "https://not-a-websocket")
    data = public_directory()
    assert data["servers"][0]["ws_url"] is None
