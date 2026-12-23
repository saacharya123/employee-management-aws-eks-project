
import os

from dotenv import load_dotenv
from flask import Flask, jsonify
from flask_cors import CORS

from backend.app.aws_secrets import get_database_url
from backend.app.extensions import db
from backend.app.models.employee import Employee as Employee
from backend.app.routes.employees import employee_bp

load_dotenv(os.path.join(os.path.dirname(__file__), "../../.env"))


def create_app(test_config=None):
    app = Flask(__name__)

    CORS(app, resources={r"/api/*": {"origins": "http://localhost:8000"}})

    app.config["SQLALCHEMY_TRACK_MODIFICATIONS"] = False

    # Apply test or custom configuration before selecting the database
    if test_config:
        app.config.update(test_config)

    # Use AWS Secrets Manager only when no database URI is supplied
    if not app.config.get("SQLALCHEMY_DATABASE_URI"):
        app.config["SQLALCHEMY_DATABASE_URI"] = get_database_url()

    # Initialize database only after configuration is complete
    db.init_app(app)

    # Register employee API routes
    app.register_blueprint(employee_bp)

    @app.route("/api/health", methods=["GET"])
    def health_check():
        return jsonify({
            "status": "UP",
            "application": "Employee Management Backend",
            "message": "Backend is running successfully"
        }), 200

    return app

