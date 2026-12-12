"""Fixtures communes : client HTTP, base de test, utilisateur connecté."""
import pytest
from fastapi.testclient import TestClient

from app.main import app


@pytest.fixture
def client() -> TestClient:
    return TestClient(app)
