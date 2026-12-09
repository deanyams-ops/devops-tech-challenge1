# DevOps Technical Challenge 1
## Automated CI/CD Deployment on AWS ECS Fargate

### Project Overview

This project demonstrates the containerization and automated deployment of a frontend and backend application using Docker, Jenkins, Amazon ECR, Amazon ECS Fargate, and Terraform.

The application is deployed to AWS and accessible through an Application Load Balancer. Jenkins automates the process of building Docker images, pushing them to Amazon ECR, and deploying updated task definitions to ECS.

### Live Application

**Frontend URL:**  
http://devops-challenge-alb-329558578.us-east-2.elb.amazonaws.com

**Backend API:**  
http://devops-challenge-alb-329558578.us-east-2.elb.amazonaws.com/api

**AWS Region:** US East (Ohio) — `us-east-2`

### Technology Stack

| Technology | Purpose |
|---|---|
| AWS | Cloud infrastructure |
| Terraform | Infrastructure as Code |
| Docker | Application containerization |
| Amazon ECR | Container image registry |
| Amazon ECS Fargate | Container orchestration |
| Jenkins | CI/CD automation |
| GitHub | Source code management |
| Node.js / Express | Backend application |
| React | Frontend application |
| Nginx | Frontend web server |
| AWS Application Load Balancer | Application traffic routing |
| CloudWatch | Container logs and monitoring |

### Architecture

The deployment workflow follows this process:

1. Developers push application changes to GitHub.
2. Jenkins checks out the latest source code.
3. Jenkins builds the backend and frontend Docker images.
4. Jenkins authenticates with Amazon ECR.
5. Docker images are pushed to their respective ECR repositories.
6. Jenkins retrieves the existing ECS task definitions.
7. Jenkins updates the container image tags and registers new task definition revisions.
8. Jenkins updates the ECS services.
9. ECS Fargate deploys the updated containers.
10. The Application Load Balancer routes incoming traffic to the frontend and backend.

**Architecture flow:**

GitHub → Jenkins → Docker → Amazon ECR → Amazon ECS Fargate → Application Load Balancer → Users

### AWS Infrastructure

Terraform provisions the application infrastructure, including:

- Amazon VPC
- Public and private subnets
- Internet Gateway
- NAT Gateway
- Route tables
- Security groups
- Application Load Balancer
- Target groups and routing rules
- Amazon ECS cluster
- ECS task definitions
- ECS Fargate services
- IAM execution role
- CloudWatch log groups
- ECS service autoscaling

**ECS Cluster:** `devops-challenge-cluster`

**ECS Services:**
- `devops-challenge-frontend`
- `devops-challenge-backend`

**Container Configuration:**
- CPU: 512 units
- Memory: 1024 MiB
- Desired tasks: 1 per service
- Autoscaling minimum: 1 task
- Autoscaling maximum: 4 tasks
- CPU utilization target: 50%

### Repository Structure

```text
devops-code-challenge1/
│
├── backend/
│   ├── index.js
│   ├── package.json
│   ├── package-lock.json
│   └── Dockerfile
│
├── frontend/
│   ├── src/
│   ├── public/
│   ├── package.json
│   ├── package-lock.json
│   └── Dockerfile
│
├── terraform/
│   ├── main.tf
│   ├── providers.tf
│   ├── variables.tf
│   ├── vpc.tf
│   ├── ecs.tf
│   ├── alb.tf
│   ├── iam.tf
│   ├── services.tf
│   ├── autoscaling.tf
│   ├── outputs.tf
│   ├── .terraform.lock.hcl
│   └── .gitignore
│
├── Jenkinsfile
├── README.md
└── .gitignore
```

### Prerequisites

Install the following tools before running the project:

- Git
- Node.js and npm
- Docker Desktop
- AWS CLI
- Terraform
- An AWS account with appropriate permissions

### Running the Application Locally

Clone the repository:

```bash
git clone https://github.com/deanyams-ops/devops-tech-challenge1.git

cd devops-tech-challenge1
```

**1. Start the backend**

```bash
cd backend
npm ci
npm start
```

The backend listens on:

```text
http://localhost:8080
```

**2. Start the frontend**

Open another terminal:

```bash
cd frontend
npm ci
npm start
```

The frontend is accessible at:

```text
http://localhost:3000
```

The frontend communicates with the backend through the configured API endpoint.

### Docker Build Instructions

Build the backend image:

```bash
docker build -t devops-backend:local ./backend
```

Build the frontend image:

```bash
docker build \
  --build-arg REACT_APP_API_URL=/api \
  -t devops-frontend:local ./frontend
```

Run the backend:

```bash
docker run -d -p 8080:8080 devops-backend:local
```

The frontend image is configured to serve the production React build through Nginx on port 80.

### Infrastructure Deployment with Terraform

Navigate to the Terraform directory:

```bash
cd terraform
```

Initialize Terraform:

```bash
terraform init
```

Validate the configuration:

```bash
terraform validate
```

Format the configuration:

```bash
terraform fmt -recursive
```

Review the proposed infrastructure changes:

```bash
terraform plan
```

Apply the infrastructure configuration:

```bash
terraform apply
```

Review outputs:

```bash
terraform output
```

**Important:** Terraform state files are intentionally excluded from GitHub. Use a secure, shared remote state backend when collaborating or managing an existing deployment from another machine. Do not apply this configuration against an existing deployment without first configuring or importing its Terraform state.

### Jenkins CI/CD Pipeline

The project includes a Jenkins pipeline defined in the root-level `Jenkinsfile`.

**Pipeline stages:**

| Stage | Description |
|---|---|
| Checkout | Retrieves source code from GitHub |
| Build Backend | Builds the backend Docker image |
| Build Frontend | Builds the frontend Docker image |
| Login to ECR | Authenticates with Amazon ECR |
| Push Images | Pushes both images to ECR |
| Deploy to ECS | Registers new task definitions and updates ECS services |

Jenkins uses an EC2 instance IAM role to access AWS services. GitHub repository access is configured through Jenkins credentials.

No long-lived AWS access keys are stored in the Jenkins pipeline.

**Jenkins URL:**

http://77.114.12.113:8080

The Jenkins administrator credentials are maintained separately and are not included in this repository.

### Amazon ECR Repositories

The application uses two ECR repositories:

**Backend:**

```text
876875539344.dkr.ecr.us-east-2.amazonaws.com/devops-backend
```

**Frontend:**

```text
876875539344.dkr.ecr.us-east-2.amazonaws.com/devops-frontend
```

The Jenkins pipeline uses the Jenkins build number as the Docker image tag.

### Application Routing

The Application Load Balancer distributes requests between the frontend and backend services.

- `/` routes requests to the frontend.
- `/api` and `/api/*` route requests to the backend.

The frontend makes API requests through the `/api` endpoint.

### Monitoring and Verification

The following AWS and Jenkins resources can be used to verify deployment health:

- Jenkins Console Output
- Jenkins pipeline stage results
- Amazon ECS service status
- ECS running and desired task counts
- Amazon ECR image repositories
- CloudWatch container logs
- Application Load Balancer endpoint

### Deployment Verification Results

The deployed environment was verified successfully:

- Jenkins pipeline build completed successfully.
- Backend Docker image pushed to Amazon ECR.
- Frontend Docker image pushed to Amazon ECR.
- Backend ECS service active with 1 running task.
- Frontend ECS service active with 1 running task.
- Both ECS deployments completed successfully.
- Public frontend returned a successful backend response.
- Backend API returned a JSON response containing a unique ID.

### Security Considerations

- Terraform state and backup files are excluded from source control.
- Terraform plan files are excluded from source control.
- AWS credentials are not hardcoded into the Jenkinsfile.
- Jenkins accesses AWS using an EC2 IAM role.
- GitHub credentials are stored in Jenkins Credentials.
- Sensitive credentials should never be committed to GitHub.

### Future Improvements

Potential enhancements include:

- HTTPS using AWS Certificate Manager.
- GitHub webhooks for automatic pipeline triggering.
- Separate development, staging, and production environments.
- Centralized Terraform remote state.
- Blue/green or rolling deployment strategies.
- Additional CloudWatch alarms and dashboards.
- Automated application testing.

### Author

DevOps Technical Challenge 1

**Repository:**  
https://github.com/deanyams-ops/devops-tech-challenge1

**Deployment Platform:** AWS ECS Fargate

**Infrastructure as Code:** Terraform

**CI/CD Platform:** Jenkins
