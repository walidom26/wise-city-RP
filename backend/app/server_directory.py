"""Server directory for future multi-shard deployments.

The directory is configuration-driven and deliberately does not claim that a
configured capacity is a measured capacity. Runtime occupancy is local to the
current process until a shared presence service is introduced.
"""
from __future__ import annotations
import json
import os
from typing import Any

_ALLOWED_STATUS = {"online", "draining", "maintenance", "offline", "configured"}


def _clean(value: Any, default: str = "", limit: int = 96) -> str:
    text = str(value if value is not None else default).strip()
    return text[:limit]


def _server(raw: dict[str, Any]) -> dict[str, Any]:
    server_id = _clean(raw.get("server_id"), "main", 40)
    if not server_id or any(ch not in "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-_" for ch in server_id):
        raise ValueError("invalid server_id")
    status = _clean(raw.get("status"), "configured", 20).lower()
    if status not in _ALLOWED_STATUS:
        status = "configured"
    capacity = max(1, min(100000, int(raw.get("capacity", 800))))
    ws_url = _clean(raw.get("ws_url"), "", 512)
    if ws_url and not ws_url.startswith(("wss://", "ws://")):
        raise ValueError("ws_url must use ws:// or wss://")
    return {
        "server_id": server_id,
        "name": _clean(raw.get("name"), server_id, 80),
        "region": _clean(raw.get("region"), "unknown", 40),
        "world": _clean(raw.get("world"), "wise-city", 48),
        "protocol": max(1, int(raw.get("protocol", 21))),
        "capacity": capacity,
        "status": status,
        "ws_url": ws_url or None,
        "measured_capacity": bool(raw.get("measured_capacity", False)),
    }


def configured_servers() -> list[dict[str, Any]]:
    raw_json = os.getenv("GAME_SERVERS_JSON", "").strip()
    if raw_json:
        try:
            raw_list = json.loads(raw_json)
            if not isinstance(raw_list, list):
                raise ValueError("GAME_SERVERS_JSON must be a list")
            servers = [_server(item) for item in raw_list if isinstance(item, dict)]
        except (ValueError, TypeError, json.JSONDecodeError):
            servers = []
    else:
        servers = []
    if not servers:
        configured_ws = os.getenv("GAME_SERVER_WS_URL", "").strip()
        if not configured_ws.startswith(("wss://", "ws://")):
            configured_ws = ""
        servers = [_server({
            "server_id": os.getenv("GAME_SERVER_ID", "main"),
            "name": os.getenv("GAME_SERVER_NAME", "WISE CITY — الخادم الرئيسي"),
            "region": os.getenv("GAME_SERVER_REGION", "unknown"),
            "world": os.getenv("GAME_SERVER_WORLD", "wise-city"),
            "protocol": os.getenv("GAME_PROTOCOL", "21"),
            "capacity": os.getenv("GAME_SERVER_CAPACITY", "800"),
            "status": os.getenv("GAME_SERVER_STATUS", "online"),
            "ws_url": configured_ws,
            "measured_capacity": os.getenv("GAME_SERVER_MEASURED_CAPACITY", "false").lower() == "true",
        })]
    seen: set[str] = set()
    result: list[dict[str, Any]] = []
    for item in servers:
        if item["server_id"] not in seen:
            seen.add(item["server_id"])
            result.append(item)
    return result


def public_directory(local_online: int = 0, local_server_id: str = "main") -> dict[str, Any]:
    servers = configured_servers()
    for item in servers:
        if item["server_id"] == local_server_id:
            item["online"] = max(0, int(local_online))
        else:
            item["online"] = None
    return {
        "protocol": max(item["protocol"] for item in servers),
        "servers": servers,
        "scope": "configured_directory_local_presence",
        "notes": [
            "capacity is an operator-configured limit, not a universal performance guarantee",
            "online is local-process presence until shared presence/Redis is enabled",
        ],
    }
