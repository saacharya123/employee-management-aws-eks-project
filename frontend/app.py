import os

import requests
from flask import Flask, Response, jsonify, render_template, request

app = Flask(__name__)

BACKEND_URL = os.getenv(
    "BACKEND_URL",
    "http://localhost:5000"
)


@app.route("/")
def home():
    return render_template("index.html")


@app.route(
    "/api/employees",
    defaults={"path": ""},
    methods=["GET", "POST", "PUT", "DELETE"]
)
@app.route(
    "/api/employees/<path:path>",
    methods=["GET", "POST", "PUT", "DELETE"]
)
def proxy_employees(path):
    backend_url = f"{BACKEND_URL}/api/employees"

    if path:
        backend_url = f"{backend_url}/{path}"

    try:
        backend_response = requests.request(
            method=request.method,
            url=backend_url,
            params=request.args,
            json=request.get_json(silent=True),
            timeout=10
        )

        return Response(
            backend_response.content,
            status=backend_response.status_code,
            content_type=backend_response.headers.get(
                "Content-Type",
                "application/json"
            )
        )

    except requests.RequestException:
        return jsonify({
            "error": "Backend service is unavailable"
        }), 502


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000, debug=True)
