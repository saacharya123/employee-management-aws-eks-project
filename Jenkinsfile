pipeline {
    agent any

    environment {
        AWS_ACCOUNT_ID = '456028335763'
        AWS_DEFAULT_REGION = 'ap-southeast-2'
        ECR_REGISTRY = '456028335763.dkr.ecr.ap-southeast-2.amazonaws.com'

        BACKEND_REPO = 'employee-management-backend'
        FRONTEND_REPO = 'employee-management-frontend'
    }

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

        stage('Docker Build - Backend') {
            steps {
                sh '''
                    docker build \
                      -f backend/Dockerfile \
                      -t "$ECR_REGISTRY/$BACKEND_REPO:$BUILD_NUMBER" \
                      .
                '''
            }
        }

        stage('Docker Build - Frontend') {
            steps {
                sh '''
                    docker build \
                      -f frontend/Dockerfile \
                      -t "$ECR_REGISTRY/$FRONTEND_REPO:$BUILD_NUMBER" \
                      .
                '''
            }
        }

        stage('AWS ECR Authentication') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'aws-ecr-credentials',
                        usernameVariable: 'AWS_ACCESS_KEY_ID',
                        passwordVariable: 'AWS_SECRET_ACCESS_KEY'
                    )
                ]) {
                    sh '''
                        aws sts get-caller-identity

                        aws ecr get-login-password \
                          --region "$AWS_DEFAULT_REGION" | \
                        docker login \
                          --username AWS \
                          --password-stdin "$ECR_REGISTRY"
                    '''
                }
            }
        }

        stage('Push Backend Image to ECR') {
            steps {
                sh '''
                    docker push \
                      "$ECR_REGISTRY/$BACKEND_REPO:$BUILD_NUMBER"
                '''
            }
        }

        stage('Push Frontend Image to ECR') {
            steps {
                sh '''
                    docker push \
                      "$ECR_REGISTRY/$FRONTEND_REPO:$BUILD_NUMBER"
                '''
            }
        }
    }

    post {
        success {
            echo 'BUILD SUCCESSFUL - Tests passed and Docker images pushed to AWS ECR'
        }
        failure {
            echo 'BUILD FAILED - Please check the failed stage'
        }
    }
}
