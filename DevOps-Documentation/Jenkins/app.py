from flask import Flask

app = Flask(__name__)


@app.route("/")
def home():
    return "Hello from Jenkins Server - text the webhook - Deployment completed Successfully!"


if __name__ == "__main__":
    # Run on all interfaces so it works inside a Docker container too
    app.run(host="0.0.0.0", port=5000)
