"""Shared session/presence registry for multi-server deployments.

Redis is optional for local development. Production multi-server deployments
must set REDIS_URL; the in-memory fallback is intentionally process-local.
"""
from __future__ import annotations
import json
import os
import time
from typing import Any

try:
    import redis
except ImportError:  # pragma: no cover - exercised when optional dependency is absent
    redis = None


class ClusterRegistry:
    def __init__(self) -> None:
        self.server_id = os.getenv("GAME_SERVER_ID", "main").strip() or "main"
        self.ttl_seconds = max(15, min(300, int(os.getenv("CLUSTER_SESSION_TTL_SECONDS", "45"))))
        self.redis_url = os.getenv("REDIS_URL", "").strip()
        self._redis = None
        self._local: dict[int, dict[str, Any]] = {}
        if self.redis_url and redis is not None:
            self._redis = redis.Redis.from_url(self.redis_url, decode_responses=True, socket_connect_timeout=1, socket_timeout=1)

    @property
    def mode(self) -> str:
        return "redis" if self._redis is not None else "process_local"

    def _session_key(self, account_id: int) -> str:
        return f"wise:session:{int(account_id)}"

    def _presence_key(self) -> str:
        return f"wise:presence:{self.server_id}"

    def register(self, account_id: int, room: str) -> None:
        now = time.time()
        payload = {"account_id": int(account_id), "server_id": self.server_id, "room": room[:40], "last_seen": now}
        if self._redis is not None:
            try:
                data = json.dumps(payload, separators=(",", ":"))
                self._redis.set(self._session_key(account_id), data, ex=self.ttl_seconds)
                self._redis.zadd(self._presence_key(), {str(account_id): now})
                return
            except Exception:
                self._redis = None
        self._local[int(account_id)] = payload

    def touch(self, account_id: int, room: str) -> None:
        self.register(account_id, room)

    def remove(self, account_id: int) -> None:
        if self._redis is not None:
            try:
                self._redis.delete(self._session_key(account_id))
                self._redis.zrem(self._presence_key(), str(account_id))
                return
            except Exception:
                self._redis = None
        self._local.pop(int(account_id), None)

    def online_count(self) -> int:
        cutoff = time.time() - self.ttl_seconds
        if self._redis is not None:
            try:
                self._redis.zremrangebyscore(self._presence_key(), 0, cutoff)
                return int(self._redis.zcard(self._presence_key()))
            except Exception:
                self._redis = None
        stale = [aid for aid, item in self._local.items() if float(item.get("last_seen", 0)) < cutoff]
        for aid in stale:
            self._local.pop(aid, None)
        return len(self._local)

    def health(self) -> dict[str, Any]:
        result: dict[str, Any] = {"mode": self.mode, "server_id": self.server_id, "ttl_seconds": self.ttl_seconds}
        if self._redis is None:
            result["shared"] = False
            return result
        try:
            result["shared"] = bool(self._redis.ping())
            result["online"] = self.online_count()
        except Exception as exc:
            result["shared"] = False
            result["error"] = type(exc).__name__
        return result
