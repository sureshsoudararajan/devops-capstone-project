from flask import Flask, jsonify
from datetime import datetime, timezone
import os

app = Flask(__name__)

APP_NAME = "DevOps Capstone Application"
APP_VERSION = "1.0.0"


@app.route("/")
def home():
    return jsonify({
        "message": "Welcome to DevOps Capstone Project",
        "application": APP_NAME,
        "version": APP_VERSION,
        "status": "running"
    })


@app.route("/health")
def health():
    return jsonify({
        "status": "healthy",
        "timestamp": datetime.now(timezone.utc).isoformat()
    }), 200


@app.route("/api/info")
def info():
    return jsonify({
        "application": APP_NAME,
        "version": APP_VERSION,
        "environment": os.getenv("APP_ENV", "development"),
        "technology": "Python Flask"
    })


@app.route("/api/status")
def status():
    return jsonify({
        "status": "operational",
        "service": "flask-api",
        "environment": os.getenv("APP_ENV", "development")
    })


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=False)