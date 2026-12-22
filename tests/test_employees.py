
import pytest

from backend.app import create_app, db


@pytest.fixture
def client():
    app = create_app({
        "TESTING": True,
        "SQLALCHEMY_DATABASE_URI": "sqlite:///:memory:",
    })

    with app.app_context():
        db.create_all()

        with app.test_client() as client:
            yield client

        db.session.remove()
        db.drop_all()


def test_health_check(client):
    response = client.get("/api/health")

    assert response.status_code == 200
    assert response.json["status"] == "UP"


def test_create_employee(client):
    response = client.post(
        "/api/employees",
        json={
            "name": "Rahul Sharma",
            "email": "rahul@example.com",
            "department": "IT",
        },
    )

    assert response.status_code == 201
    assert response.json["employee"]["name"] == "Rahul Sharma"


def test_get_all_employees(client):
    client.post(
        "/api/employees",
        json={
            "name": "Rahul Sharma",
            "email": "rahul@example.com",
            "department": "IT",
        },
    )

    response = client.get("/api/employees")

    assert response.status_code == 200
    assert len(response.json) == 1


def test_get_employee_by_id(client):
    create_response = client.post(
        "/api/employees",
        json={
            "name": "Rahul Sharma",
            "email": "rahul@example.com",
            "department": "IT",
        },
    )

    employee_id = create_response.json["employee"]["id"]

    response = client.get(f"/api/employees/{employee_id}")

    assert response.status_code == 200
    assert response.json["email"] == "rahul@example.com"


def test_delete_employee(client):
    create_response = client.post(
        "/api/employees",
        json={
            "name": "Rahul Sharma",
            "email": "rahul@example.com",
            "department": "IT",
        },
    )

    employee_id = create_response.json["employee"]["id"]

    response = client.delete(f"/api/employees/{employee_id}")

    assert response.status_code == 200

    get_response = client.get(f"/api/employees/{employee_id}")

    assert get_response.status_code == 404

