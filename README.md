# Trend App: CI/CD Deployment on AWS EKS

A React application (prebuilt `dist` folder) containerized with Nginx and deployed to AWS EKS through a Jenkins pipeline. The app runs on port 3000.

**Flow:** GitHub push → Webhook → Jenkins → Docker build → DockerHub → EKS → LoadBalancer

## Setup instructions

**Prerequisites:** Git, Docker, Terraform, AWS CLI, kubectl, an AWS account and a DockerHub account.

### 1. Run locally
```
git clone https://github.com/Thirulok007/trend-app.git
cd trend-app
docker build -t trend-app .
docker run -d -p 3000:3000 trend-app
```
Open http://localhost:3000

### 2. Provision infrastructure
```
cd terraform
terraform init
terraform apply
```
Creates the VPC, public subnets, internet gateway, IAM roles, EKS cluster `trend-eks` with 2 worker nodes, and an EC2 server for Jenkins (region `ap-southeast-2`).

### 3. Configure Jenkins
- Install the Docker, Git, Kubernetes and Pipeline plugins.
- Add DockerHub credentials with the ID `dockerhub-creds`.
- Create a Pipeline job from SCM pointing to this repository (`Jenkinsfile`).
- In GitHub, add a webhook to `http://<jenkins-ip>:8080/github-webhook/`.

## Pipeline explanation

| Stage | What it does |
|---|---|
| Build | Builds the Docker image, tagged with the build number and `latest` |
| Push | Logs in to DockerHub and pushes both tags (`thirulok2001/trend-app`) |
| Deploy | Applies `deployment.yaml` and `service.yaml`, sets the new image and waits for the rollout |

Every commit triggers the pipeline through the GitHub webhook.

## Monitoring
Prometheus and Grafana, installed with Helm:
```
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm install monitoring prometheus-community/kube-prometheus-stack -n monitoring --create-namespace --set grafana.service.type=LoadBalancer
```

## Deployment details
- **Application URL:** http://a00ced05a28254b6381a8a2e16256234-1063278291.ap-southeast-2.elb.amazonaws.com:3000
- **LoadBalancer ARN:** `arn:aws:elasticloadbalancing:ap-southeast-2:439714357813:loadbalancer/a00ced05a28254b6381a8a2e16256234`

## Screenshots

### Application
![Home page](screenshots/home.png)
![Collection page](screenshots/collection.png)

### Terraform
![Terraform apply](screenshots/terraform.png)

### EKS cluster and application
![EKS nodes](screenshots/eks-nodes.png)
![Pods and service](screenshots/kubectl.png)

### GitHub webhook and Jenkins
![Webhook](screenshots/webhook.png)
![Build triggered by push](screenshots/webhook-build.png)
![Jenkins builds](screenshots/jenkins-builds.png)

### Grafana
![Grafana dashboard](screenshots/grafana.png)

## All Screenshots
[View all project screenshots](SCREENSHOTS.md)
