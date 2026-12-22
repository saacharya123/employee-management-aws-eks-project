
pipeline {
    agent any

    stages {
        stage('Checkout') {
            steps {
                echo 'Employee Management System - GitHub Checkout'
            }
        }

        stage('Build Information') {
            steps {
                echo 'Jenkins CI Pipeline Started Successfully'
                sh 'python3 --version'
                sh 'git --version'
            }
        }
    }

    post {
        success {
            echo 'BUILD SUCCESSFUL'
        }
        failure {
            echo 'BUILD FAILED'
        }
    }
}

