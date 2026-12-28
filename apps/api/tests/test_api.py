import pytest
from fastapi.testclient import TestClient

from trail_api.main import create_app


@pytest.fixture
def client():
    with TestClient(create_app()) as client:
        yield client


def test_health(client):
    assert client.get("/health").json() == {"status": "ok"}


def test_a_trail_is_scored_from_its_reports(client):
    slug = client.post("/trails", json={"name": "Ridge Walk"}).json()["slug"]
    assert client.get(f"/trails/{slug}").json() == {"name": "Ridge Walk", "score": None}
    client.post(f"/trails/{slug}/reports", json={"condition": "muddy"})
    assert client.get(f"/trails/{slug}").json()["score"] == 3.0


def test_a_name_is_used_once(client):
    client.post("/trails", json={"name": "Ridge Walk"})
    assert client.post("/trails", json={"name": "ridge walk"}).status_code == 422


def test_unknown_trails(client):
    assert client.get("/trails/nowhere").status_code == 404
    assert client.post("/trails/nowhere/reports", json={"condition": "clear"}).status_code == 404


def test_a_bad_condition_is_refused(client):
    client.post("/trails", json={"name": "Ridge Walk"})
    response = client.post("/trails/ridge-walk/reports", json={"condition": "sunny"})
    assert response.status_code == 422


def test_loops(client):
    square = [[0, 0], [1, 1], [1, 0], [0, 1]]
    assert client.post("/loops", json={"points": square}).json() == {"length": 4.0}
    assert client.post("/loops", json={"points": [[0, 0]] * 20}).status_code == 422
