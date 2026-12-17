# Trend App: CI/CD Deployment on AWS EKS

A React e-commerce application (prebuilt `dist` folder), containerized with Nginx and deployed to AWS EKS through an automated Jenkins pipeline. The app runs on **port 3000**.

## Live Deployment

| Item | Value |
|---|---|
| Application URL | http://a00ced05a28254b6381a8a2e16256234-1063278291.ap-southeast-2.elb.amazonaws.com:3000 |
| LoadBalancer ARN | `arn:aws:elasticloadbalancing:ap-southeast-2:439714357813:loadbalancer/a00ced05a28254b6381a8a2e16256234` |
| DockerHub image | `thirulok2001/trend-app` |
| AWS region | `ap-southeast-2` |

## Architecture

```
Developer -> GitHub -> (webhook) -> Jenkins on EC2
                                      |-- docker build
                                      |-- docker push -> DockerHub
                                      |-- kubectl apply -> AWS EKS (2 pods) -> LoadBalancer -> Users
Monitoring: Prometheus + Grafana inside EKS
```

## Tools Used

| Tool | Purpose |
|---|---|
| Docker | Packages the app with Nginx into an image |
| Terraform | Creates the AWS infrastructure from code |
| DockerHub | Stores the Docker images |
| AWS EKS | Runs the application on Kubernetes |
| Jenkins | Builds, pushes and deploys automatically |
| GitHub | Source control and webhook trigger |
| Prometheus and Grafana | Cluster and application monitoring |

## Repository Structure

| Path | Description |
|---|---|
| `dist/` | Prebuilt React application |
| `Dockerfile` | Image definition |
| `nginx.conf` | Nginx configuration |
| `Jenkinsfile` | Declarative CI/CD pipeline |
| `deployment.yaml` | Kubernetes Deployment (2 replicas) |
| `service.yaml` | Kubernetes LoadBalancer Service |
| `terraform/` | Infrastructure code |
| `screenshots/` | Project screenshots |
| `.gitignore`, `.dockerignore` | Files excluded from Git and Docker |

## Setup Instructions

**Prerequisites:** Git, Docker, Terraform, AWS CLI, kubectl, an AWS account, a DockerHub account and a GitHub account.

### 1. Run locally with Docker

```bash
git clone https://github.com/Thirulok007/trend-app.git
cd trend-app
docker build -t trend-app .
docker run -d -p 3000:3000 trend-app
```

Open http://localhost:3000

### 2. Provision the infrastructure

```bash
aws configure
cd terraform
terraform init
terraform apply
```

Terraform creates:

- A VPC with public subnets, an internet gateway and route tables
- IAM roles for EKS, the worker nodes and the Jenkins server
- An EKS cluster `trend-eks` with 2 worker nodes
- An EC2 server for Jenkins with its security group and key pair

### 3. Set up the Jenkins server

SSH into the EC2 server, then install Java 21 and Jenkins:

```bash
sudo apt-get update
sudo apt-get install -y fontconfig openjdk-21-jre
sudo mkdir -p /etc/apt/keyrings
sudo wget -O /etc/apt/keyrings/jenkins-keyring.asc https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key
echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" | sudo tee /etc/apt/sources.list.d/jenkins.list
sudo apt-get update
sudo apt-get install -y jenkins
sudo usermod -aG docker jenkins
sudo systemctl restart jenkins
```

Docker, kubectl and AWS CLI must also be installed on this server.

### 4. Configure Jenkins

1. Open `http://<jenkins-ip>:8080` and unlock Jenkins.
2. Install the suggested plugins, plus **Docker Pipeline** and **Kubernetes CLI**.
3. Add DockerHub credentials (Username with password) with the ID `dockerhub-creds`.
4. Create a **Pipeline** job: *Pipeline script from SCM*, Git, this repository, branch `*/main`, script path `Jenkinsfile`.
5. Enable **GitHub hook trigger for GITScm polling**.

### 5. Add the GitHub webhook

Repository **Settings > Webhooks > Add webhook**

- Payload URL: `http://<jenkins-ip>:8080/github-webhook/`
- Content type: `application/json`
- Event: push

### 6. Verify the deployment

```bash
aws eks update-kubeconfig --name trend-eks --region ap-southeast-2
kubectl get nodes
kubectl get pods
kubectl get svc trend-app-service
```

## Pipeline Explanation

The `Jenkinsfile` is a declarative pipeline. A push to GitHub starts it automatically.

| Stage | What it does |
|---|---|
| Checkout | Jenkins pulls the latest code from GitHub |
| Build | Builds the Docker image, tagged with the build number and `latest` |
| Push | Logs in to DockerHub using stored credentials and pushes both tags |
| Deploy | Connects to EKS, applies the YAML files, sets the new image and waits for the rollout |

Using the build number as a tag means every deployment can be traced to one build.

## Kubernetes

- **Deployment:** runs 2 replicas of the app. Updates are rolled out gradually.
- **Service:** type `LoadBalancer`, exposes the app publicly on port 3000.

## Monitoring

Prometheus collects cluster metrics and Grafana displays them. Both are open source and installed with Helm on the Jenkins server:

```bash
curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm install monitoring prometheus-community/kube-prometheus-stack -n monitoring --create-namespace --set grafana.service.type=LoadBalancer
kubectl get svc -n monitoring monitoring-grafana
```

Grafana user is `admin`. Get the password with:

```bash
kubectl -n monitoring get secrets monitoring-grafana -o jsonpath="{.data.admin-password}" | base64 -d ; echo
```

Dashboard: **Kubernetes / Compute Resources / Cluster** (CPU, memory, network and storage).

## Cleanup

Delete the LoadBalancers first, then destroy the infrastructure:

```bash
# on the Jenkins server
helm uninstall monitoring -n monitoring
kubectl delete -f service.yaml   # or: kubectl delete svc trend-app-service
# on the local machine
cd terraform
terraform destroy
```

## Screenshots

### Docker

**Docker image build**

![Docker image build](screenshots/01-docker-build.png)

**App running from the Docker image**

![App running from the Docker image](screenshots/02-docker-run.png)

**Image pushed to DockerHub**

![Image pushed to DockerHub](screenshots/03-dockerhub-push.png)

### Version control

**Code pushed to GitHub**

![Code pushed to GitHub](screenshots/04-git-push.png)

### Terraform and EKS

**terraform apply complete**

![terraform apply complete](screenshots/05-terraform-apply.png)

**EKS nodes Ready**

![EKS nodes Ready](screenshots/06-eks-nodes-ready.png)

**Pods and service**

![Pods and service](screenshots/kubectl.png)

### Jenkins

**Jenkins dashboard**

![Jenkins dashboard](screenshots/07-jenkins-dashboard.png)

**Plugin installation**

![Plugin installation](screenshots/08-jenkins-plugins.png)

**DockerHub credentials**

![DockerHub credentials](screenshots/09-jenkins-credentials.png)

**Pipeline from SCM**

![Pipeline from SCM](screenshots/10-pipeline-scm.png)

**Webhook trigger enabled**

![Webhook trigger enabled](screenshots/11-webhook-trigger.png)

**GitHub webhook**

![GitHub webhook](screenshots/12-github-webhook.png)

**Build started by GitHub push**

![Build started by GitHub push](screenshots/13-build-by-push.png)

**Build history**

![Build history](screenshots/14-build-history.png)

### Application

**App on the LoadBalancer URL**

![App on the LoadBalancer URL](screenshots/15-app-loadbalancer.png)

### Monitoring

**Monitoring pods**

![Monitoring pods](screenshots/16-monitoring-pods.png)

**Cluster CPU**

![Cluster CPU](screenshots/17-grafana-cpu.png)

**Cluster memory**

![Cluster memory](screenshots/18-grafana-memory.png)

**Cluster network**

![Cluster network](screenshots/19-grafana-network.png)

**Cluster storage IO**

![Cluster storage IO](screenshots/20-grafana-storage.png)
