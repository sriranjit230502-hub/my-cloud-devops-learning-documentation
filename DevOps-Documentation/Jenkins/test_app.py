from app import app


def test_home():
    client = app.test_client()
    response = client.get("/")

    assert response.status_code == 200
    assert response.data.decode() == "Hello from Jenkins Server - text the webhook - Deployment completed Successfully!"
