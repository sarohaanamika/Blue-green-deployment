# Blue-Green Deployment Pipeline

Automated blue-green deployment using Jenkins, Kubernetes, Docker, Terraform, and Ansible.

## Architecture
- Jenkins: CI/CD orchestration
- Docker: Containerization
- Kubernetes (Minikube): Container orchestration
- Terraform: Infrastructure provisioning
- Ansible: Configuration management

## Test Cases
- TC1: Both blue and green deployments active
- TC2: Service routes to correct deployment
- TC3: Traffic switching and rollback
- TC4: Automated pipeline on Git push
- TC5: Successful rollout status
