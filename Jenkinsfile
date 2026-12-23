
pipeline {
    agent any

    stages {
        stage('Build Information') {
            steps {
                echo 'Employee Management CI Pipeline Started'
                sh 'python3 --version'
                sh 'git --version'
            }
        }

        stage('Setup Python Environment') {
            steps {
                sh 'python3 -m venv venv'
                echo 'Python virtual environment created'
            }
        }

        stage('Install Dependencies') {
            steps {
                sh 'venv/bin/pip install -r requirements-dev.txt'
            }
        }

        stage('Ruff Code Quality') {
            steps {
                sh 'venv/bin/ruff check .'
            }
        }

        stage('Pytest Automated Tests') {
            steps {
                sh 'PYTHONPATH=. venv/bin/python -m pytest -v'
            }
        }
    }

    post {
        success {
            echo 'BUILD SUCCESSFUL - All quality checks and tests passed'
        }
        failure {
            echo 'BUILD FAILED - Please check the failed stage'
        }
    }
}

