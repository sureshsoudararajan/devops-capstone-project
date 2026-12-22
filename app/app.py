from flask import Flask, jsonify, Response, request
from datetime import datetime, timezone
from prometheus_client import (
    Counter,
    Histogram,
    generate_latest,
    CONTENT_TYPE_LATEST
)
import os
import time

app = Flask(__name__)

APP_NAME = "DevOps Capstone Application"
APP_VERSION = "1.0.0"

# Total HTTP requests.
REQUEST_COUNT = Counter(
    "flask_http_requests_total",
    "Total HTTP requests",
    ["method", "endpoint", "http_status"]
)

# HTTP request duration.
REQUEST_LATENCY = Histogram(
    "flask_http_request_duration_seconds",
    "HTTP request duration in seconds",
    ["method", "endpoint"]
)


@app.before_request
def start_timer():
    if request.path != "/metrics":
        request.start_time = time.perf_counter()


@app.after_request
def record_metrics(response):
    if request.path != "/metrics":
        endpoint = request.endpoint or "unknown"

        REQUEST_COUNT.labels(
            method=request.method,
            endpoint=endpoint,
            http_status=response.status_code
        ).inc()

        duration = time.perf_counter() - request.start_time

        REQUEST_LATENCY.labels(
            method=request.method,
            endpoint=endpoint
        ).observe(duration)

    return response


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


@app.route("/metrics")
def metrics():
    return Response(
        generate_latest(),
        mimetype=CONTENT_TYPE_LATEST
    )


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=False)