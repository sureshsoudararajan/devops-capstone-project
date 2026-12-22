import sys
from pathlib import Path

# Add project root to Python path
sys.path.insert(
    0,
    str(Path(__file__).resolve().parents[2])
)

from app.app import app


def test_home():
    client = app.test_client()

    response = client.get("/")

    assert response.status_code == 200

    data = response.get_json()

    assert data["status"] == "running"
    assert data["application"] == "DevOps Capstone Application"


def test_health():
    client = app.test_client()

    response = client.get("/health")

    assert response.status_code == 200

    data = response.get_json()

    assert data["status"] == "healthy"
    assert "timestamp" in data


def test_info():
    client = app.test_client()

    response = client.get("/api/info")

    assert response.status_code == 200

    data = response.get_json()

    assert data["application"] == "DevOps Capstone Application"
    assert data["technology"] == "Python Flask"


def test_status():
    client = app.test_client()

    response = client.get("/api/status")

    assert response.status_code == 200

    data = response.get_json()

    assert data["status"] == "operational"
    assert data["service"] == "flask-api"


def test_not_found():
    client = app.test_client()

    response = client.get("/invalid-endpoint")

    assert response.status_code == 404

def test_production_environment(monkeypatch):
    monkeypatch.setenv("APP_ENV", "production")

    client = app.test_client()

    response = client.get("/api/info")

    data = response.get_json()

    assert response.status_code == 200
    assert data["environment"] == "production"