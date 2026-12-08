# DevOps Final Project - Terraform Infrastructure

## 1. Overview

This repository contains the Infrastructure as Code (IaC) configuration for the End-to-End DevOps Final Project.

Terraform is used to provision an AWS EC2 builder instance that hosts the project's CI/CD infrastructure and remote Kubernetes cluster.

The infrastructure supports the following components:

- Docker
- Docker Compose
- Jenkins
- Kubernetes (K3s)
- Helm
- ArgoCD

---

## 2. Technologies Used

| Technology | Purpose |
|---|---|
| Terraform | Infrastructure as Code |
| AWS | Cloud infrastructure |
| AWS EC2 | Virtual server provisioning |
| AWS VPC | Network infrastructure |
| AWS IAM | Identity and access management |
| AWS Security Groups | Network access control |
| Ubuntu 24.04 LTS | Server operating system |
| SSH | Secure remote server access |

---

## 3. Infrastructure Architecture

```text
AWS Cloud - eu-north-1
|
|-- Existing Default VPC
    |
    |-- Existing Public Subnet
        |
        |-- Security Group
        |
        |-- EC2 Instance: builder
            |
            |-- Ubuntu 24.04 LTS
            |-- Docker
            |-- Docker Compose
            |-- Java
            |-- Jenkins
            |-- Helm
            |
            |-- K3s Kubernetes Cluster
                |
                |-- ArgoCD
                |-- DEV Namespace
                |-- QA Namespace
                |-- PRD Namespace
```

The existing AWS VPC and subnet are referenced by Terraform.

No additional VPC is created.

---

## 4. Repository Structure

```text
devops-terraform/
|
|-- main.tf
|-- variables.tf
|-- outputs.tf
|-- providers.tf
|-- .terraform.lock.hcl
|-- .gitignore
|-- README.md
```

| File | Description |
|---|---|
| main.tf | Defines AWS infrastructure resources |
| variables.tf | Defines configurable infrastructure parameters |
| outputs.tf | Defines infrastructure output values |
| providers.tf | Defines Terraform and AWS provider configuration |
| .terraform.lock.hcl | Records the selected provider version and checksums |
| .gitignore | Excludes sensitive and generated Terraform files |
| README.md | Infrastructure documentation |

---

## 5. Infrastructure Configuration

| Parameter | Configuration |
|---|---|
| AWS Region | eu-north-1 |
| Location | Stockholm |
| Instance Name | builder |
| Instance Type | m7i-flex.large |
| CPU | 2 vCPUs |
| Memory | 8 GiB |
| Operating System | Ubuntu 24.04 LTS |
| Root Volume | 20 GiB |
| Storage Type | gp3 |
| Storage Encryption | Enabled |
| VPC | Existing Default VPC |
| VPC CIDR | 172.31.0.0/16 |
| Public IP | Enabled |
| Instance Metadata | IMDSv2 required |

The Ubuntu AMI is retrieved dynamically using a Terraform data source.

---

## 6. Terraform Resources

The Terraform configuration manages the following resources:

### EC2 Instance

Provisions the remote builder server used to host Jenkins and the Kubernetes cluster.

### Security Group

Controls inbound and outbound network traffic.

### SSH Key Pair

Registers an existing local SSH public key with AWS.

The corresponding private key remains on the local machine.

---

## 7. Security Group Configuration

### Inbound Rules

| Port | Protocol | Purpose | Source |
|---|---|---|---|
| 22 | TCP | SSH access | Authorized public IP |
| 5001 | TCP | Application testing | Authorized public IP |

### Outbound Rules

Outbound traffic is allowed to support software installation, GitHub access, Docker Hub access and AWS API communication.

Jenkins and ArgoCD are accessed through SSH tunnels rather than publicly exposed management ports.

---

## 8. Prerequisites

Before deploying the infrastructure, install and configure:

- Terraform
- AWS CLI
- Git
- OpenSSH
- An AWS account
- An IAM identity with EC2 provisioning permissions

---

## 9. AWS Authentication

A dedicated IAM user named `terraform-builder` was created for infrastructure provisioning.

The following AWS managed policy was assigned:

```text
AmazonEC2FullAccess
```

Configure a dedicated AWS CLI profile:

```bash
aws configure --profile terraform-builder
```

Configuration:

- Default region: eu-north-1
- Default output format: json

Verify authentication:

```bash
aws sts get-caller-identity --profile terraform-builder
```

Terraform uses the dedicated AWS profile defined in `providers.tf`.

The AWS monitoring application uses a separate IAM identity with read-only permissions.

AWS credentials are not stored in the Terraform configuration.

---

## 10. SSH Key Generation

The following commands are intended for Windows PowerShell.

Create the SSH directory if necessary:

```powershell
New-Item -ItemType Directory -Force -Path "$env:USERPROFILE\.ssh"
```

Generate an ED25519 SSH key pair:

```powershell
ssh-keygen -t ed25519 -f "$env:USERPROFILE\.ssh\devops-builder" -C "devops-builder"
```

The generated files are:

```text
devops-builder
devops-builder.pub
```

The public key is registered with AWS through Terraform.

The private key must remain private and must not be committed to Git.

---

## 11. Terraform Variables

The infrastructure configuration uses the following variables:

| Variable | Purpose |
|---|---|
| aws_region | AWS deployment region |
| instance_type | EC2 instance type |
| instance_name | EC2 instance name |
| vpc_id | Existing VPC identifier |
| subnet_id | Existing subnet identifier |
| allowed_ip | Authorized public IP address in CIDR notation |

The VPC and subnet identifiers must correspond to resources available in the target AWS account.

Obtain the current public IP address using PowerShell:

```powershell
(Invoke-RestMethod -Uri "https://checkip.amazonaws.com").Trim()
```

Create a local file named `terraform.tfvars`:

```hcl
allowed_ip = "YOUR_PUBLIC_IP/32"
```

Replace `YOUR_PUBLIC_IP` with the authorized public IP address.

The `terraform.tfvars` file is excluded from Git.

---

## 12. Infrastructure Deployment

### Initialize Terraform

```bash
terraform init
```

Downloads the required provider and initializes the working directory.

### Format Configuration

```bash
terraform fmt
```

Formats Terraform configuration files.

### Validate Configuration

```bash
terraform validate
```

Validates the Terraform configuration.

### Preview Infrastructure Changes

```bash
terraform plan
```

Displays the proposed infrastructure changes.

### Deploy Infrastructure

```bash
terraform apply
```

Review the proposed changes before confirming the deployment.

The infrastructure was successfully provisioned with the following result:

```text
Apply complete! Resources: 3 added, 0 changed, 0 destroyed.
```

---

## 13. Terraform Outputs

The configuration provides the following outputs:

| Output | Description |
|---|---|
| instance_id | AWS EC2 instance identifier |
| public_ip | EC2 public IP address |
| security_group_id | AWS security group identifier |
| ssh_private_key_path | Local path to the SSH private key (not its contents) |
| ssh_command | SSH connection command |

Display all outputs:

```bash
terraform output
```

Display the SSH connection command:

```bash
terraform output -raw ssh_command
```

Display the private key path:

```bash
terraform output -raw ssh_private_key_path
```

The output contains only the path `~/.ssh/devops-builder`. The private key itself is not stored in Terraform state by this output. The output was added using `terraform apply -refresh-only`, with zero resources added, changed or destroyed.

---

## 14. Connect to the EC2 Instance

Using Windows PowerShell:

```powershell
$builderIP = terraform output -raw public_ip

ssh -i ~/.ssh/devops-builder ubuntu@$builderIP
```

The server uses Ubuntu 24.04 LTS.

---

## 15. Server Configuration

After the infrastructure was provisioned, the required software was installed manually through SSH.

### Docker

```bash
sudo apt update
sudo apt install -y docker.io
sudo systemctl enable --now docker
sudo usermod -aG docker $USER
newgrp docker
```

Verify Docker:

```bash
docker run --rm hello-world
```

### Docker Compose

```bash
sudo apt install -y docker-compose-v2
docker compose version
```

### Jenkins

Java 21 and Jenkins LTS were installed on the server.

Jenkins was configured to:

- Retrieve application source code from GitHub.
- Validate Python syntax and execute a mock security scan in parallel within the Validation stage.
- Build Docker images.
- Publish images to Docker Hub.
- Update the GitOps repository.

### Kubernetes

K3s was installed as a lightweight Kubernetes distribution:

```bash
curl -sfL https://get.k3s.io | sh -s - --disable traefik --disable servicelb
```

Verify the Kubernetes node:

```bash
sudo k3s kubectl get nodes
```

Verify Kubernetes system components:

```bash
sudo k3s kubectl get pods -A
```

### Helm and ArgoCD

Helm and ArgoCD were installed and configured to support application deployment and GitOps-based Continuous Delivery.

ArgoCD uses an ApplicationSet Git file generator to discover environment configurations under `environments/*/config.json` in the GitOps repository. Jenkins updates the DEV image tag, and ArgoCD renders the Helm chart and synchronizes the deployment. QA and PRD image promotion is manual.

Three application environments were created:

- DEV
- QA
- PRD

---

### Manual Application Test on EC2

The application was also tested directly on the builder, independently of Jenkins and Kubernetes.

On the remote Ubuntu server:

```bash
cd ~
git clone --branch dev https://github.com/Ido-2005/containerized-app.git manual-app-test
cd manual-app-test
docker build -t aws-monitor-app:manual .
```

From a local PowerShell terminal in the Terraform directory, the application was started using the separate read-only AWS CLI profile (`default` in this project):

```powershell
$builderIP = terraform output -raw public_ip
$awsCreds = aws configure export-credentials --profile default --format process | ConvertFrom-Json
@"
AWS_ACCESS_KEY_ID=$($awsCreds.AccessKeyId)
AWS_SECRET_ACCESS_KEY=$($awsCreds.SecretAccessKey)
"@ | ssh -i ~/.ssh/devops-builder ubuntu@$builderIP "docker run -d --name aws-monitor-manual --env-file /dev/stdin -p 127.0.0.1:5001:5001 aws-monitor-app:manual"
Remove-Variable awsCreds
```

This example assumes long-lived IAM credentials, as used in the project. Credentials are passed over SSH rather than committed to Git. Docker users can inspect container environment variables while the container exists.

On Ubuntu, verify the container and HTTP response:

```bash
docker ps --filter name=aws-monitor-manual
curl -s -o /dev/null -w "%{http_code}\n" http://localhost:5001
```

The test returned HTTP 200. From a separate local PowerShell terminal, establish an SSH tunnel:

```powershell
$builderIP = terraform output -raw public_ip
ssh -i ~/.ssh/devops-builder -L 5001:localhost:5001 -N ubuntu@$builderIP
```

The application was successfully verified in a browser at `http://localhost:5001`. After testing, the tunnel was closed and the temporary container was removed on Ubuntu:

```bash
docker stop aws-monitor-manual
docker rm aws-monitor-manual
docker ps -a --filter name=aws-monitor-manual
```

The image and cloned repository were retained.

---

## 16. Remote Management Access

### Jenkins

Establish an SSH tunnel from the local machine:

```powershell
$builderIP = terraform output -raw public_ip

ssh -i ~/.ssh/devops-builder -L 8080:localhost:8080 -N ubuntu@$builderIP
```

Access Jenkins:

```text
http://localhost:8080
```

### ArgoCD

On the remote Ubuntu server:

```bash
sudo k3s kubectl port-forward svc/argocd-server -n argocd 8081:443
```

On the local machine:

```powershell
$builderIP = terraform output -raw public_ip

ssh -i ~/.ssh/devops-builder -L 8081:localhost:8081 -N ubuntu@$builderIP
```

Access ArgoCD:

```text
https://localhost:8081
```

The port-forwarding session and SSH tunnel must remain active while accessing ArgoCD.

---

## 17. AWS Region and VPC Deviation

The original project requirements specify the `us-east-1` region and a specific existing VPC.

During testing, AWS returned an `UnauthorizedOperation` error when executing the `ec2:DescribeVpcs` operation in the required region.

The error indicated an explicit deny enforced by an AWS Organizations Service Control Policy (SCP).

The same operation was successfully executed in the `eu-north-1` region.

Therefore, the infrastructure was provisioned in Stockholm using an existing Default VPC.

No additional VPC was created.

The exact reason for the SCP restriction has not been confirmed.

This deviation is pending instructor approval.

---

## 18. Terraform State Management

Terraform state is stored locally.

The following files and directories are excluded from Git:

- .terraform/
- Terraform state files
- Terraform variable files
- Terraform plan files
- Crash logs
- AWS credentials
- Private SSH keys
- Environment files

The Terraform provider lock file is committed to Git to support consistent provider selection.

Local Terraform state must be retained securely because it records the relationship between the Terraform configuration and the deployed AWS resources.

Remote state storage and remote state locking were not implemented for this educational project.

---

## 19. Security Considerations

The following security measures were implemented:

- Separate AWS identities for provisioning and application monitoring.
- AWS credentials stored outside the Git repository.
- SSH authentication using an ED25519 key pair.
- SSH access restricted to an authorized public IP address.
- Encrypted EC2 root storage.
- IMDSv2 required.
- Sensitive Terraform files excluded from Git.
- Jenkins and ArgoCD accessed through SSH tunnels.

The Terraform IAM identity uses a broad EC2 managed policy for educational provisioning purposes.

A production implementation should use more restrictive, resource-specific IAM permissions.

---

## 20. Cost Management

The infrastructure was deployed using an AWS Free Plan account with available AWS credits.

The EC2 instance can be stopped when the project is not being used to reduce compute-related credit consumption.

Stopping the instance preserves the attached EBS root volume and installed software.

Storage-related usage may continue while the instance is stopped.

The public IP address may change when the instance is restarted.

After restarting the instance, refresh the Terraform state:

```bash
terraform apply -refresh-only
```

Review the proposed state changes before confirming.

Retrieve the updated public IP address:

```bash
terraform output -raw public_ip
```

Verify Jenkins and K3s after reconnecting:

```bash
sudo systemctl status jenkins --no-pager
sudo systemctl status k3s --no-pager
sudo k3s kubectl get nodes
```

AWS credit consumption and account limits should be monitored regularly.

---

## 21. Infrastructure Cleanup

When the project is no longer required, Terraform can remove the managed AWS infrastructure:

```bash
terraform destroy
```

WARNING:

This command removes the Terraform-managed infrastructure, including the EC2 instance and its root volume.

It must not be executed before project evaluation or demonstration unless the infrastructure is no longer required.

Stopping the EC2 instance is preferred when the project must remain available for a future demonstration.

---

## 22. Project Limitations

This infrastructure was designed for educational purposes.

The following limitations apply:

- The AWS region and VPC differ from the original project requirements.
- Jenkins and Kubernetes share a single EC2 instance.
- Kubernetes uses a single-node K3s cluster.
- The three environments share the same physical infrastructure.
- Software installation was performed manually through SSH.
- Terraform state is stored locally.
- High availability is not implemented.
- Automated infrastructure backups are not configured.
- The Terraform IAM identity uses broad EC2 permissions.

A production environment would require additional infrastructure isolation, automated provisioning, remote state management, monitoring, backup mechanisms and security controls.

---

## 23. Related Repositories

### Application Repository

https://github.com/Ido-2005/containerized-app

### GitOps Repository

https://github.com/Ido-2005/devops-gitops

### Docker Hub Repository

https://hub.docker.com/r/ido2005/aws-monitor-app

---

## 24. Project Status

- [x] Terraform installation
- [x] AWS CLI configuration
- [x] Dedicated Terraform IAM identity
- [x] SSH key generation
- [x] Terraform provider configuration
- [x] Infrastructure variables and outputs
- [x] Security group configuration
- [x] EC2 infrastructure provisioning
- [x] Remote SSH connectivity
- [x] Docker installation
- [x] Docker Compose installation
- [x] Jenkins installation
- [x] K3s installation
- [x] Helm installation
- [x] ArgoCD installation
- [x] SSH private key path output verified
- [x] Parallel Jenkins validation stages verified (build #11)
- [x] ArgoCD Git file generator verified
- [x] Manual EC2 Docker application build, HTTP test and cleanup
- [x] Infrastructure integration testing
- [x] Infrastructure documentation

---

## Author

Ido Mounk

End-to-End DevOps Final Project