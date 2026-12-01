# InfraForge | Hybrid Cloud Infrastructure & DevOps Automation

*From bare Linux servers to automated cloud deployments.*

## Project Overview

InfraForge is a hands-on infrastructure engineering project designed to simulate the evolution of a traditional on-premises Linux environment into an automated hybrid cloud infrastructure.

The project explores the complete infrastructure and application delivery lifecycle, from Linux server provisioning and containerization to configuration management, cloud provisioning, continuous integration, secure container image delivery, Ansible-based deployment and infrastructure observability.

Built around open-source technologies and Microsoft Azure, InfraForge focuses on practical, reproducible infrastructure automation and the integration of modern DevOps practices into traditional Linux system administration.

**Project status:** All five implementation phases were completed and validated. All eight Terraform-managed Azure resources were subsequently destroyed.

## Project Objectives

- Build and manage a heterogeneous Linux infrastructure.
- Deploy containerized applications using Docker and Docker Compose.
- Automate server configuration and application deployment with Ansible.
- Provision Azure infrastructure through Terraform.
- Implement continuous integration and secure container image delivery with GitHub Actions and Trivy.
- Establish infrastructure monitoring and observability.
- Ensure reproducibility through version-controlled configuration and Infrastructure as Code.

## Technology Stack

| Technology | Category | Purpose | 
|---|---|---|
| AlmaLinux 9 | Operating System | Infrastructure management node | 
| Debian 13 / 12 | Operating System | Local and Azure application hosting nodes | 
| VirtualBox | Virtualization | Local infrastructure environment | 
| OpenSSH | Remote Administration | Secure remote server management | 
| Git | Version Control | Source code and configuration management | 
| Python | Programming | Application development and automation | 
| Flask | Application Framework | Lightweight REST API | 
| Gunicorn | Application Server | WSGI application serving | 
| Nginx | Reverse Proxy | HTTP request forwarding | Implemented |
| Docker Engine | Containerization | Container runtime and image management | 
| Docker Compose | Container Management | Multi-container application deployment | 
| Ansible | Configuration Management | Automated server configuration and deployment | 
| Terraform | Infrastructure as Code | Automated cloud resource provisioning | 
| Microsoft Azure | Cloud Computing | Cloud infrastructure hosting | 
| GitHub Actions | Continuous Integration | Automated builds, testing, scanning and image publishing | 
| GitHub Container Registry | Container Registry | Container image storage and distribution | 
| Trivy | Container Security | Container image vulnerability scanning | 
| Node Exporter | Monitoring | Linux host metrics | 
| Prometheus | Monitoring | Infrastructure metrics collection | 
| Grafana | Observability | Metrics visualization and dashboards | 


## Infrastructure Architecture

InfraForge follows a layered infrastructure design that separates management, application hosting, networking and cloud provisioning responsibilities.

The initial infrastructure consists of two Linux virtual machines hosted on VirtualBox, representing an on-premises environment. This environment was extended to Microsoft Azure through Infrastructure as Code and automated configuration management. The same application was deployed to Debian hosts in both environments.

```mermaid
flowchart TB
    GH[GitHub repository] --> CI[GitHub Actions]
    CI --> BUILD[Build and smoke test]
    BUILD --> SCAN[Trivy security gate]
    SCAN --> REG[GitHub Container Registry]
    subgraph Local[Local VirtualBox environment]
        MGMT[mgmt01 - AlmaLinux 9]
        APP[app01 - Debian 13]
        MGMT -->|Ansible over SSH| APP
        APP --> LOCAL[Nginx / Flask / Gunicorn]
    end
    subgraph Azure[Azure - Sweden Central]
        NET[VNet / Subnet / NSG]
        VM[cloud01 - Debian 12]
        NET --- VM
        VM --> CLOUD[Nginx / Flask / Gunicorn]
        VM --> EXP[Node Exporter]
        EXP --> PROM[Prometheus]
        PROM --> GRAF[Grafana]
    end
    MGMT -->|Terraform / Azure API| NET
    MGMT -->|Ansible over SSH| VM
    MGMT -. SSH port forwarding .-> GRAF
```

The local and cloud environments share a deployment workflow, not a private site-to-site network. The CI pipeline publishes images independently; the tested Ansible deployments build the application from source rather than pulling from GHCR.

### Infrastructure Layers

| Layer | Responsibility | Technologies |
|---|---|---|
| Virtualization | Local compute resources | VirtualBox |
| Operating System | Linux server administration | AlmaLinux, Debian |
| Management | Remote configuration and automation | OpenSSH, Ansible |
| Application | Containerized workload execution | Docker, Flask, Gunicorn |
| Proxy | HTTP request forwarding | Nginx |
| Cloud | Cloud infrastructure provisioning | Azure, Terraform |
| Delivery | Automated container image delivery | GitHub Actions, Trivy, GHCR |
| Observability | Cloud host monitoring | Prometheus, Node Exporter, Grafana |

The separation between infrastructure provisioning, system configuration and application deployment is a fundamental design principle of this project.

## Network Architecture

The local infrastructure uses a dual-interface networking model to separate external connectivity from internal infrastructure communication.

Each virtual machine is equipped with two virtual network adapters:

- **NAT:** Provides outbound Internet connectivity for package installation, container image retrieval and access to external services.
- **Host-only:** Provides dedicated communication between the physical host and the virtual machines.

### Network Addressing

| Node | Hostname | Host-only IP | Operating System |
|---|---|---|---|
| Physical Host | Windows Host | 192.168.56.1 | Windows |
| Management Node | mgmt01 | 192.168.56.10 | AlmaLinux 9 |
| Application Node | app01 | 192.168.56.20 | Debian 13 |

**Internal network:** 192.168.56.0/24

**NAT network:** 10.0.2.0/24 (separate VirtualBox NAT environments)

Static IP addressing ensures predictable communication between infrastructure components, while local hostname resolution simplifies remote administration and future automation tasks.

The host-only interfaces do not provide the default route. Outbound Internet traffic is routed through the NAT interfaces.

### Network Design Objectives

- Predictable internal IP addressing.
- Separation of internal and external connectivity.
- Remote Linux administration through SSH.
- Support for agentless configuration management.
- Controlled exposure of application services.

### Azure Network

| Component | Configuration |
|---|---|
| Region | Sweden Central |
| Virtual network | `10.10.0.0/16` |
| Application subnet | `10.10.1.0/24` |
| Cloud node | `cloud01` — Debian 12 |
| Access | Static public IP, SSH restricted to the authorized source CIDR |
| Network security | NSG associated with the VM network interface |

The local and Azure environments are managed by the same Ansible control node. No site-to-site VPN was implemented.

## Local Infrastructure

### Management Node — mgmt01

The management node serves as the centralized infrastructure administration point.

<details>
<summary><b>Local Infrastructure Validation</b></summary>

### AlmaLinux Management Node

![Management Node](docs/screenshots/01-local-infrastructure/mgmt01-mgmt-node.png)

### Debian Application Node

![Application Node](docs/screenshots/01-local-infrastructure/app01-application-node.png)

### Internal Network Connectivity

![Network Connectivity](docs/screenshots/01-local-infrastructure/connectivity.png)

</details>

| Property | Configuration |
|---|---|
| Operating System | AlmaLinux 9 |
| Hostname | mgmt01 |
| Internal IP Address | 192.168.56.10 |
| Network Interfaces | NAT and Host-only |
| Installed Tools | OpenSSH, Git, Python, Ansible, Terraform, Azure CLI |

The management node is responsible for infrastructure provisioning, automated configuration management and remote application deployment.

### Application Node — app01

The application node hosts the containerized application stack.

| Property | Configuration |
|---|---|
| Operating System | Debian 13 Trixie |
| Hostname | app01 |
| Internal IP Address | 192.168.56.20 |
| Network Interfaces | NAT and Host-only |
| Container Runtime | Docker Engine |
| Container Management | Docker Compose |
| Application Stack | Flask, Gunicorn, Nginx |

### Infrastructure Validation

The local environment has been validated through IP connectivity tests, Linux service inspection, remote administration tests and container runtime validation.

Inter-node ICMP connectivity has been successfully verified. SSH connectivity has been established during testing, although local firewall restrictions required troubleshooting and remained an environment-specific concern.

## Containerized Application

The application consists of a lightweight REST API developed in Python using Flask and served through Gunicorn.

Nginx acts as a reverse proxy, forwarding incoming HTTP requests to the application container through a dedicated Docker bridge network.

<details>
<summary><b>Docker Environment Validation</b></summary>

### Docker Engine and Compose

![Docker Environment](docs/screenshots/01-local-infrastructure/docker.png)

### Nginx Container Validation

![Nginx Container](docs/screenshots/01-local-infrastructure/nginx-container-validation.png)

</details>

<details>
<summary><b>Application Deployment Validation</b></summary>

### Docker Compose Deployment

![Compose Deployment](docs/screenshots/01-local-infrastructure/compose-deployment.png)

### REST API and Health Endpoint

![Application Validation](docs/screenshots/01-local-infrastructure/application-validation.png)

### Container Health and Resource Utilization

![Container Health](docs/screenshots/01-local-infrastructure/container-health.png)

</details>


### Application Components

| Component | Responsibility | Port |
|---|---|---|
| Nginx | Reverse proxy | 80 |
| Gunicorn | WSGI application server | 5000 |
| Flask | REST API and application logic | 5000 |
| Host Port Mapping | Local application access | 8080 |

### Application Endpoints

| Endpoint | Method | Purpose |
|---|---|---|
| / | GET | Returns application metadata and environment information |
| /health | GET | Returns application health status |

### Example Application Response

```json
{
    "application": "Hybrid Cloud DevOps Lab",
    "environment": "on-premises",
    "hostname": "167687c60faa",
    "status": "running",
    "version": "1.0.0"
}
```

### Health Check Response

```json
{
    "status": "healthy"
}
```

### Implemented Features

- Custom Docker image built using a Dockerfile.
- Non-root application container execution.
- Environment-based application configuration.
- Dedicated Docker bridge networking.
- Internal DNS-based service discovery.
- Nginx reverse proxy.
- Declarative multi-container deployment.
- Automated container health checks.
- Container restart policies.

### Deployment

The application stack can be built and started using:

```bash
docker compose up -d --build
```

Container status can be inspected with:

```bash
docker compose ps
```

Application availability can be validated through:

```bash
curl http://127.0.0.1:8080/
curl http://127.0.0.1:8080/health
```

Both endpoints have been successfully validated in the local environment. The application was bound to localhost to avoid unnecessary network exposure during development.

## Ansible Configuration Management

Ansible automates package installation, Docker configuration and application deployment through three modular roles:

| Role | Responsibility |
|---|---|
| `common` | Base packages and system preparation |
| `docker` | Docker Engine and Compose installation |
| `application` | Application files, Nginx configuration, Compose templating and health validation |

The `configure.yml`, `deploy.yml` and `validate.yml` playbooks separate configuration, deployment and validation. Environment-specific variables allow the same application stack to run locally and on Azure. Debian deployment and repeat execution were tested; the RHEL-compatible installation branch was prepared but not validated end to end.

<details>
<summary><b>Ansible Deployment and Validation</b></summary>

### Ansible Control Node

![Ansible Control Node](docs/screenshots/02-ansible/ansible-control-node.png)

### SSH Connectivity

![SSH Connectivity](docs/screenshots/02-ansible/ansible-connectivity.png)

### Facts and Privilege Escalation

![Facts and Privilege Escalation](docs/screenshots/02-ansible/ansible-facts-and-privileges.png)

### Docker Role Execution

![Docker Role Execution](docs/screenshots/02-ansible/ansible-docker-role.png)

### Docker Role Idempotence

![Docker Role Idempotence](docs/screenshots/02-ansible/ansible-docker-idempotence.png)

### Application Deployment

![Application Deployment](docs/screenshots/02-ansible/ansible-application-deployment.png)

### Application Idempotence

![Application Idempotence](docs/screenshots/02-ansible/ansible-application-idempotence.png)

</details>

## Azure Infrastructure as Code

Terraform provisions eight managed resources:

- Resource group
- Virtual network
- Application subnet
- Network security group
- Static public IP
- Network interface
- NIC-to-NSG association
- Linux virtual machine

The validated deployment used Debian 12 in Sweden Central, availability zone 2, on a `Standard_B2ls_v2` VM. Region, VM size and authorized SSH source CIDR are configurable. SSH uses public-key authentication. Once provisioned, the VM was configured using the same Ansible roles used for the local application node.

<details>
<summary><b>Azure Provisioning and Deployment</b></summary>

### Terraform and Azure Toolchain

![Terraform and Azure Toolchain](docs/screenshots/03-terraform-azure/terraform-azure-toolchain.png)

### Terraform Initialization

![Terraform Initialization](docs/screenshots/03-terraform-azure/terraform-initialization.png)

### Terraform Plan

![Terraform Plan](docs/screenshots/03-terraform-azure/terraform-plan.png)

### Infrastructure Provisioning

![Infrastructure Provisioning](docs/screenshots/03-terraform-azure/terraform-provisioned-infrastructure.png)

### Azure Virtual Machine

![Azure Virtual Machine](docs/screenshots/03-terraform-azure/azure-virtual-machine.png)

### Azure SSH Connectivity

![Azure SSH Connectivity](docs/screenshots/03-terraform-azure/azure-ssh-connectivity.png)

### Ansible Cloud Deployment

![Ansible Cloud Deployment](docs/screenshots/03-terraform-azure/ansible-cloud-deployment.png)

### Cloud Application Validation

![Cloud Application Validation](docs/screenshots/03-terraform-azure/ansible-cloud-validation.png)

### Hybrid Environment Validation

![Hybrid Environment Validation](docs/screenshots/03-terraform-azure/hybrid-validation.png)

</details>

## CI & Secure Container Delivery

The GitHub Actions workflow implements the following sequence:

```mermaid
flowchart LR
    A[Push / manual trigger] --> B[Docker build]
    B --> C[Application smoke test]
    C --> D[Trivy vulnerability report]
    D --> E{Security gate}
    E -->|Pass| F[Publish to GHCR]
    E -->|Fail| G[Stop pipeline]
```

The workflow builds the application image, starts a test container and checks its HTTP response. Trivy reports HIGH and CRITICAL vulnerabilities and enforces a separate gate for CRITICAL vulnerabilities with available fixes. Passing images are published to GHCR with commit SHA and `latest` tags.

The workflow implements continuous integration and container image delivery, not automated deployment to the target hosts.

<details>
<summary><b>CI Pipeline and Container Registry</b></summary>

### Successful GitHub Actions Pipeline

![Successful GitHub Actions Pipeline](docs/screenshots/04-cicd/github-actions-success.png)

### GitHub Container Registry

![GitHub Container Registry](docs/screenshots/04-cicd/ghcr.png)

### Published Container Package

![Published Container Package](docs/screenshots/04-cicd/package.png)

</details>

## Monitoring & Observability

A separate Docker Compose stack was deployed on the Azure VM:

| Component | Purpose |
|---|---|
| Node Exporter | Exposes Linux host metrics |
| Prometheus | Scrapes and stores time-series metrics every 15 seconds |
| Grafana | Queries Prometheus and visualizes host metrics |

Prometheus and Grafana bind to the cloud host's loopback interface. Grafana's Prometheus data source is provisioned through YAML. The Node Exporter Full dashboard (ID 1860) was used for visualization.

Both Prometheus scrape targets were verified as UP. PromQL queries returned live host metrics, and Grafana connectivity was validated through SSH port forwarding.

Example CPU utilization query:

```promql
100 * (1 - avg(rate(node_cpu_seconds_total{mode="idle"}[1m])))
```

<details>
<summary><b>Monitoring and Observability Validation</b></summary>

### Monitoring Stack Deployment

![Monitoring Stack Deployment](docs/screenshots/05-monitoring/monitoring-stack-deployment.png)

### Prometheus Targets

![Prometheus Targets](docs/screenshots/05-monitoring/prometheus-targets.png)

### PromQL Metrics Query

![PromQL Metrics Query](docs/screenshots/05-monitoring/prometheus-query.png)

### Grafana Dashboard

![Grafana Dashboard](docs/screenshots/05-monitoring/grafana-dashboard.png)

</details>

## Repository Structure

The intended repository layout is:

```text
.
├── .github/workflows/container-ci.yml
├── app/
│   ├── app.py
│   ├── Dockerfile
│   └── requirements.txt
├── nginx/default.conf
├── compose.yaml
├── ansible/
│   ├── inventory/
│   ├── playbooks/
│   └── roles/
├── terraform/
│   ├── providers.tf
│   ├── variables.tf
│   ├── main.tf
│   ├── network.tf
│   ├── compute.tf
│   ├── outputs.tf
│   └── .terraform.lock.hcl
├── monitoring/
│   ├── compose.yaml
│   ├── prometheus.yml
│   └── grafana/provisioning/datasources/prometheus.yml
├── docs/
├── .gitignore
└── README.md
```

## Deployment Guide

The commands below describe the deployment workflow used in the lab; the complete guide has not been independently retested from a fresh clone. Configure inventories, SSH credentials and environment-specific variables for your own lab before running them.

### Prerequisites

- Linux management node with Git, Python, Ansible and Terraform
- SSH access and appropriate administrative permissions on the target Linux hosts
- An Azure subscription and Azure CLI for cloud deployment
- Ansible `community.docker` collection
- Sufficient Azure quota and an authorized source IP for SSH access

### 1. Local deployment

Configure the local inventory in `ansible/inventory/hosts.yml` with your target address, SSH user and key path. Set the required variables in `inventory/group_vars/all.yml`.

From the repository root:

```bash
cd ansible
ansible-galaxy collection install community.docker
ansible-playbook -i inventory/hosts.yml playbooks/deploy.yml
ansible-playbook -i inventory/hosts.yml playbooks/validate.yml
```

On the application host:

```bash
curl -fsS http://127.0.0.1:8080/health
```

### 2. Azure provisioning

From the repository root, authenticate and select the intended subscription:

```bash
az login
az account show --output table
cd terraform
export TF_VAR_subscription_id="$(az account show --query id -o tsv)"
export TF_VAR_allowed_ssh_cidr="YOUR_PUBLIC_IP/32"
export TF_VAR_location=swedencentral
export TF_VAR_availability_zone=2
export TF_VAR_vm_size=Standard_B2ls_v2
```

Replace `YOUR_PUBLIC_IP` with your authorized public IP. Ensure the public SSH key referenced by the Terraform configuration exists. Never upload the private key.

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan -out=infraforge.tfplan
terraform apply infraforge.tfplan
terraform output -raw public_ip_address
```

Review the plan, selected subscription and expected costs before applying. Region and SKU availability depend on the subscription.

### 3. Cloud application deployment

Create a cloud inventory using your Terraform output. Example inventory structure:

```yaml
all:
  children:
    application_servers:
      hosts:
        cloud01:
          ansible_host: YOUR_AZURE_PUBLIC_IP
          ansible_user: azureadmin
          ansible_ssh_private_key_file: ~/.ssh/infraforge_azure
          ansible_python_interpreter: /usr/bin/python3
          app_environment: azure
```

Save the environment-specific inventory locally as `ansible/inventory/cloud.yml`. Ensure the shared application and Docker variables are available to this inventory.

From `ansible/`:

```bash
ansible-playbook -i inventory/cloud.yml playbooks/deploy.yml
ansible-playbook -i inventory/cloud.yml playbooks/validate.yml
```

### 4. Cloud monitoring

Copy the `monitoring/` directory to the Azure host, then run on that host:

```bash
cd ~/monitoring
sudo docker compose up -d
sudo docker compose ps
curl -fsS 'http://127.0.0.1:9090/api/v1/query?query=up'
curl -fsS http://127.0.0.1:3000/api/health
```

From a workstation with authorized SSH access, forward the monitoring interfaces without publishing additional cloud ports:

```bash
ssh -N -o ExitOnForwardFailure=yes \
  -L 127.0.0.1:3000:127.0.0.1:3000 \
  -L 127.0.0.1:9090:127.0.0.1:9090 \
  -i ~/.ssh/infraforge_azure azureadmin@YOUR_AZURE_PUBLIC_IP
```

Open Grafana at `http://127.0.0.1:3000` and Prometheus at `http://127.0.0.1:9090/targets`. Change Grafana's initial administrator password and import dashboard 1860 using the provisioned Prometheus data source.

If only the management node is authorized to connect to Azure, establish the tunnel there and use an additional authorized SSH hop from the workstation. The original lab used the management node's host-only interface for browser access.

## Security Considerations

- Azure inbound SSH is restricted to the configured source CIDR, with public-key authentication rather than password authentication.
- The application container runs as a non-root user.
- Monitoring web interfaces are not exposed through public Azure inbound rules.
- The CI workflow scans container images and prevents publication when its configured critical vulnerability gate fails.
- Terraform state, saved plans, private keys, live inventories and credentials must remain outside the public repository.
- Node Exporter uses host networking and exposes port 9100; further network-level restrictions are recommended for production use.

## Troubleshooting & Lessons Learned

| Issue | Resolution |
|---|---|
| Intermittent local SSH connectivity | Network, listening socket and firewall diagnostics |
| Azure regional and SKU restrictions | Parameterized region and VM size; validated subscription availability |
| Docker packages unavailable on a fresh Debian host | Forced APT metadata refresh after configuring the Docker repository |
| Container smoke test failed during startup | Added bounded retries and failure diagnostics |
| Grafana unreachable from the workstation on port 3000 | Verified service health and SSH forwarding, then mapped the working local port 9090 to remote port 3000 |

These issues demonstrated the importance of separating network reachability, authentication, service health and application readiness during troubleshooting.

## Resource Cleanup

After validation, review and destroy the Azure resources from the Terraform directory:

```bash
terraform plan -destroy -out=destroy.tfplan
terraform apply destroy.tfplan
terraform state list
az group exists --name rg-infraforge
```

The final lab execution reported:

```text
Apply complete! Resources: 0 added, 0 changed, 8 destroyed.
```

The Terraform state contained no remaining resources, and the Azure resource group check returned `false`. Monitoring configuration files were preserved before deprovisioning.

## Known Limitations & Future Improvements

- Monitoring currently covers the Azure host, not both environments.
- The monitoring stack is deployed separately rather than through Ansible.
- The CI workflow publishes images to GHCR; target deployment still builds from source.
- No site-to-site VPN, high availability or production TLS configuration was implemented.
- RHEL-compatible Docker installation remains untested end to end.
- Some container images and workflow dependencies require stricter version pinning for reproducibility.
- Future improvements include deployment from immutable GHCR images, automated monitoring provisioning, and infrastructure security scanning.

InfraForge is an educational infrastructure lab, not a production-ready platform.

