
pipeline {
    agent any

    stages {
        stage('Checkout') {
            steps {
                echo 'Checking out Employee Management System source code'
                checkout scm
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

