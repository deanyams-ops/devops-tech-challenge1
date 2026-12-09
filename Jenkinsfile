
pipeline {
    agent any

    environment {
        AWS_REGION = 'us-east-2'
        AWS_ACCOUNT_ID = '876875539344'

        ECR_BACKEND = '876875539344.dkr.ecr.us-east-2.amazonaws.com/devops-backend'
        ECR_FRONTEND = '876875539344.dkr.ecr.us-east-2.amazonaws.com/devops-frontend'

        ECS_CLUSTER = 'devops-challenge-cluster'
        BACKEND_SERVICE = 'devops-challenge-backend'
        FRONTEND_SERVICE = 'devops-challenge-frontend'

        IMAGE_TAG = "${BUILD_NUMBER}"
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build Backend') {
            steps {
                sh '''
                    docker build --platform linux/amd64 \
                      -t $ECR_BACKEND:$IMAGE_TAG ./backend
                '''
            }
        }

        stage('Build Frontend') {
            steps {
                sh '''
                    docker build --platform linux/amd64 \
                      --build-arg REACT_APP_API_URL=/api \
                      -t $ECR_FRONTEND:$IMAGE_TAG ./frontend
                '''
            }
        }

        stage('Login to ECR') {
            steps {
                sh '''
                    aws ecr get-login-password --region $AWS_REGION |
                    docker login --username AWS --password-stdin \
                    $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com
                '''
            }
        }

        stage('Push Images') {
            steps {
                sh '''
                    docker push $ECR_BACKEND:$IMAGE_TAG
                    docker push $ECR_FRONTEND:$IMAGE_TAG
                '''
            }
        }

        stage('Deploy to ECS') {
            steps {
                sh '''
                    aws ecs describe-task-definition \
                      --task-definition devops-challenge-backend \
                      --region $AWS_REGION \
                      --query taskDefinition \
                      --output json > backend-task.json

                    aws ecs describe-task-definition \
                      --task-definition devops-challenge-frontend \
                      --region $AWS_REGION \
                      --query taskDefinition \
                      --output json > frontend-task.json

                    python3 - <<'PY'
import json
import os

build_number = os.environ["BUILD_NUMBER"]

for name in ["backend", "frontend"]:
    path = f"{name}-task.json"

    with open(path) as f:
        task = json.load(f)

    for key in [
        "taskDefinitionArn",
        "revision",
        "status",
        "requiresAttributes",
        "compatibilities",
        "registeredAt",
        "registeredBy"
    ]:
        task.pop(key, None)

    task["containerDefinitions"][0]["image"] = (
        f"876875539344.dkr.ecr.us-east-2.amazonaws.com/"
        f"devops-{name}:{build_number}"
    )

    with open(path, "w") as f:
        json.dump(task, f)
PY

                    aws ecs register-task-definition \
                      --cli-input-json file://backend-task.json \
                      --region $AWS_REGION

                    aws ecs register-task-definition \
                      --cli-input-json file://frontend-task.json \
                      --region $AWS_REGION

                    aws ecs update-service \
                      --cluster $ECS_CLUSTER \
                      --service $BACKEND_SERVICE \
                      --task-definition devops-challenge-backend \
                      --region $AWS_REGION

                    aws ecs update-service \
                      --cluster $ECS_CLUSTER \
                      --service $FRONTEND_SERVICE \
                      --task-definition devops-challenge-frontend \
                      --region $AWS_REGION
                '''
            }
        }
    }

    post {
        success {
            echo 'SUCCESS: Both applications have been deployed to ECS.'
        }

        failure {
            echo 'Deployment failed. Check the stage logs above.'
        }
    }
}
