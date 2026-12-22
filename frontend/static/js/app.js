
const API_URL = "http://localhost:5000/api/employees";

let employees = [];
let editingEmployeeId = null;


// FETCH ALL EMPLOYEES
async function loadEmployees() {
    try {
        const response = await fetch(API_URL);

        if (!response.ok) {
            throw new Error("Unable to fetch employees");
        }

        employees = await response.json();

        displayEmployees(employees);
        updateDashboard(employees);

    } catch (error) {
        console.error(error);
        alert(error.message);
    }
}


// DISPLAY EMPLOYEES
function displayEmployees(employeeList) {
    const tableBody = document.getElementById("employeeTableBody");

    tableBody.innerHTML = "";

    employeeList.forEach(employee => {
        const row = document.createElement("tr");

        [employee.id, employee.name, employee.email, employee.department]
            .forEach(value => {
                const cell = document.createElement("td");
                cell.textContent = value;
                row.appendChild(cell);
            });

        const actionCell = document.createElement("td");

        const editButton = document.createElement("button");
        editButton.className = "btn btn-sm btn-warning me-2";
        editButton.textContent = "Edit";
        editButton.addEventListener("click", () => editEmployee(employee.id));

        const deleteButton = document.createElement("button");
        deleteButton.className = "btn btn-sm btn-danger";
        deleteButton.textContent = "Delete";
        deleteButton.addEventListener("click", () => deleteEmployee(employee.id));

        actionCell.appendChild(editButton);
        actionCell.appendChild(deleteButton);

        row.appendChild(actionCell);
        tableBody.appendChild(row);
    });
}


// UPDATE DASHBOARD STATISTICS
function updateDashboard(employeeList) {
    document.getElementById("totalEmployees").textContent =
        employeeList.length;

    const departments = new Set(
        employeeList.map(employee => employee.department)
    );

    document.getElementById("totalDepartments").textContent =
        departments.size;
}


// RESET FORM FOR ADD EMPLOYEE
function openAddEmployeeForm() {
    editingEmployeeId = null;

    document.getElementById("employeeForm").reset();

    document.getElementById("employeeModalLabel").textContent =
        "Add New Employee";

    document.getElementById("saveEmployeeBtn").textContent =
        "Save Employee";
}


// EDIT EMPLOYEE
function editEmployee(employeeId) {
    const employee = employees.find(emp => emp.id === employeeId);

    if (!employee) return;

    editingEmployeeId = employeeId;

    document.getElementById("employeeName").value = employee.name;
    document.getElementById("employeeEmail").value = employee.email;
    document.getElementById("employeeDepartment").value = employee.department;

    document.getElementById("employeeModalLabel").textContent =
        "Edit Employee";

    document.getElementById("saveEmployeeBtn").textContent =
        "Update Employee";

    bootstrap.Modal.getOrCreateInstance(
        document.getElementById("employeeModal")
    ).show();
}


// SAVE EMPLOYEE - CREATE OR UPDATE
document.getElementById("employeeForm").addEventListener(
    "submit",
    async function(event) {
        event.preventDefault();

        const employee = {
            name: document.getElementById("employeeName").value.trim(),
            email: document.getElementById("employeeEmail").value.trim(),
            department: document.getElementById("employeeDepartment").value.trim()
        };

        const saveButton = document.getElementById("saveEmployeeBtn");

        saveButton.disabled = true;

        try {
            const isEditing = editingEmployeeId !== null;

            const url = isEditing
                ? `${API_URL}/${editingEmployeeId}`
                : API_URL;

            const response = await fetch(url, {
                method: isEditing ? "PUT" : "POST",
                headers: {
                    "Content-Type": "application/json"
                },
                body: JSON.stringify(employee)
            });

            const result = await response.json();

            if (!response.ok) {
                throw new Error(result.error || "Unable to save employee");
            }

            alert(isEditing
                ? "Employee updated successfully!"
                : "Employee added successfully!");

            this.reset();
            editingEmployeeId = null;

            bootstrap.Modal.getOrCreateInstance(
                document.getElementById("employeeModal")
            ).hide();

            await loadEmployees();

        } catch (error) {
            alert(error.message);
        } finally {
            saveButton.disabled = false;
        }
    }
);


// DELETE EMPLOYEE
async function deleteEmployee(employeeId) {
    const employee = employees.find(emp => emp.id === employeeId);

    if (!employee) return;

    const confirmed = confirm(
        `Are you sure you want to delete ${employee.name}?`
    );

    if (!confirmed) return;

    try {
        const response = await fetch(`${API_URL}/${employeeId}`, {
            method: "DELETE"
        });

        const result = await response.json();

        if (!response.ok) {
            throw new Error(result.error || "Unable to delete employee");
        }

        alert("Employee deleted successfully!");

        await loadEmployees();

    } catch (error) {
        alert(error.message);
    }
}


// SEARCH EMPLOYEE
document.getElementById("searchEmployee").addEventListener(
    "input",
    function() {
        const searchText = this.value.trim().toLowerCase();

        const filteredEmployees = employees.filter(employee =>
            employee.id.toString().includes(searchText) ||
            employee.name.toLowerCase().includes(searchText) ||
            employee.email.toLowerCase().includes(searchText) ||
            employee.department.toLowerCase().includes(searchText)
        );

        displayEmployees(filteredEmployees);
    }
);


// ADD EMPLOYEE BUTTON
document.getElementById("addEmployeeBtn").addEventListener(
    "click",
    openAddEmployeeForm
);


// INITIAL LOAD
document.addEventListener("DOMContentLoaded", loadEmployees);

