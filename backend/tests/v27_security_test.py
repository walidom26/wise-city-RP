"""V27.2 security/operations regression; run from project root with PYTHONPATH=backend."""
import os, tempfile, subprocess, sys
from pathlib import Path
from fastapi.testclient import TestClient

_tmp = tempfile.TemporaryDirectory()
os.environ["DATABASE_URL"] = "sqlite:///" + str(Path(_tmp.name) / "v27_security.db")
os.environ["JWT_SECRET"] = "test-only-secret-for-v27-security-suite-000000000000"
os.environ["APP_ENV"] = "test"
from app.main import app

client = TestClient(app)
assert client.get("/health").status_code == 200
ready = client.get("/ready")
assert ready.status_code == 200 and ready.json()["database"] == "reachable"
version = client.get("/version")
assert version.status_code == 200 and version.json()["api_version"] == "0.28.4"

# Auth endpoints allow a bounded burst and then return 429 with Retry-After.
responses = [client.post("/auth/login", json={"email":"nobody@example.invalid","password":"bad-password"}) for _ in range(8)]
assert all(r.status_code == 401 for r in responses), [r.status_code for r in responses]
limited = client.post("/auth/login", json={"email":"nobody@example.invalid","password":"bad-password"})
assert limited.status_code == 429 and int(limited.headers.get("Retry-After", "0")) > 0

# Production must not silently start with an ephemeral signing key.
env = os.environ.copy()
env.pop("JWT_SECRET", None)
env["APP_ENV"] = "production"
env["DATABASE_URL"] = "sqlite:///:memory:"
probe = subprocess.run([sys.executable, "-c", "import app.main"], env=env, cwd=str(Path(__file__).resolve().parents[1]), capture_output=True, text=True)
assert probe.returncode != 0 and "Production requires JWT_SECRET" in (probe.stderr + probe.stdout)
print("PASS: readiness DB probe, version endpoint, login throttling, Retry-After header, and production JWT fail-closed guard")
