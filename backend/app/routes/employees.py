
from flask import Blueprint, jsonify, request
from sqlalchemy.exc import IntegrityError

from backend.app.extensions import db
from backend.app.models.employee import Employee

employee_bp = Blueprint("employees", __name__)


# CREATE - Add employee
@employee_bp.route("/api/employees", methods=["POST"])
def create_employee():
    data = request.get_json(silent=True)

    if not data:
        return jsonify({"error": "JSON request body is required"}), 400

    required_fields = ["name", "email", "department"]

    for field in required_fields:
        if not data.get(field):
            return jsonify({"error": f"{field} is required"}), 400

    employee = Employee(
        name=data["name"],
        email=data["email"],
        department=data["department"]
    )

    try:
        db.session.add(employee)
        db.session.commit()
    except IntegrityError:
        db.session.rollback()
        return jsonify({"error": "Email already exists"}), 409

    return jsonify({
        "message": "Employee created successfully",
        "employee": {
            "id": employee.id,
            "name": employee.name,
            "email": employee.email,
            "department": employee.department
        }
    }), 201


# READ - Get all employees
@employee_bp.route("/api/employees", methods=["GET"])
def get_employees():
    employees = Employee.query.order_by(Employee.id).all()

    return jsonify([
        {
            "id": emp.id,
            "name": emp.name,
            "email": emp.email,
            "department": emp.department
        }
        for emp in employees
    ]), 200


# READ - Get employee by ID
@employee_bp.route("/api/employees/<int:employee_id>", methods=["GET"])
def get_employee(employee_id):
    employee = db.session.get(Employee, employee_id)

    if not employee:
        return jsonify({"error": "Employee not found"}), 404

    return jsonify({
        "id": employee.id,
        "name": employee.name,
        "email": employee.email,
        "department": employee.department
    }), 200


# UPDATE - Update employee
@employee_bp.route("/api/employees/<int:employee_id>", methods=["PUT"])
def update_employee(employee_id):
    employee = db.session.get(Employee, employee_id)

    if not employee:
        return jsonify({"error": "Employee not found"}), 404

    data = request.get_json(silent=True)

    if not data:
        return jsonify({"error": "JSON request body is required"}), 400

    for field in ["name", "email", "department"]:
        if field in data:
            if not isinstance(data[field], str) or not data[field].strip():
                return jsonify({"error": f"{field} cannot be empty"}), 400
            setattr(employee, field, data[field].strip())

    try:
        db.session.commit()
    except IntegrityError:
        db.session.rollback()
        return jsonify({"error": "Email already exists"}), 409

    return jsonify({
        "message": "Employee updated successfully"
    }), 200


# DELETE - Delete employee
@employee_bp.route("/api/employees/<int:employee_id>", methods=["DELETE"])
def delete_employee(employee_id):
    employee = db.session.get(Employee, employee_id)

    if not employee:
        return jsonify({"error": "Employee not found"}), 404

    db.session.delete(employee)
    db.session.commit()

    return jsonify({
        "message": "Employee deleted successfully"
    }), 200
