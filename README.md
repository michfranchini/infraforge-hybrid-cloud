# InfraForge | Hybrid Cloud Infrastructure & DevOps Automation

*From bare Linux servers to automated cloud deployments.*

## Project Overview

InfraForge is a hands-on infrastructure engineering project designed to simulate the evolution of a traditional on-premises Linux environment into an automated hybrid cloud infrastructure.

The project explores the complete infrastructure and application delivery lifecycle, from Linux server provisioning and containerization to configuration management, cloud provisioning, continuous integration, automated deployment and infrastructure observability.

Built around open-source technologies and Microsoft Azure, InfraForge focuses on practical, reproducible infrastructure automation and the integration of modern DevOps practices into traditional Linux system administration.

## Project Objectives

- Build and manage a heterogeneous Linux infrastructure.
- Deploy containerized applications using Docker and Docker Compose.
- Automate server configuration and application deployment with Ansible.
- Provision Azure infrastructure through Terraform.
- Implement CI/CD pipelines with GitHub Actions.
- Establish infrastructure monitoring and observability.
- Ensure reproducibility through version-controlled configuration and Infrastructure as Code.

## Technology Stack

| Technology | Category | Purpose | Status |
|---|---|---|---|
| AlmaLinux 9 | Operating System | Infrastructure management node | Implemented |
| Debian 13 | Operating System | Application hosting node | Implemented |
| VirtualBox | Virtualization | Local infrastructure environment | Implemented |
| OpenSSH | Remote Administration | Secure remote server management | Implemented |
| Git | Version Control | Source code and configuration management | Implemented |
| Python | Programming | Application development and automation | Implemented |
| Flask | Application Framework | Lightweight REST API | Implemented |
| Gunicorn | Application Server | WSGI application serving | Implemented |
| Nginx | Reverse Proxy | HTTP request forwarding | Implemented |
| Docker Engine | Containerization | Container runtime and image management | Implemented |
| Docker Compose | Container Management | Multi-container application deployment | Implemented |
| Ansible | Configuration Management | Automated server configuration and deployment | Planned |
| Terraform | Infrastructure as Code | Automated cloud resource provisioning | Planned |
| Microsoft Azure | Cloud Computing | Cloud infrastructure hosting | Planned |
| GitHub Actions | CI/CD | Automated testing, building and deployment | Planned |
| GitHub Container Registry | Container Registry | Container image storage and distribution | Planned |
| Prometheus | Monitoring | Infrastructure and application metrics collection | Planned |
| Grafana | Observability | Metrics visualization and dashboards | Planned |


## Infrastructure Architecture

InfraForge follows a layered infrastructure design that separates management, application hosting, networking and cloud provisioning responsibilities.

The initial infrastructure consists of two Linux virtual machines hosted on VirtualBox, representing an on-premises environment. This environment will subsequently be extended to Microsoft Azure through Infrastructure as Code and automated configuration management.

### Infrastructure Layers

| Layer | Responsibility | Technologies |
|---|---|---|
| Virtualization | Local compute resources | VirtualBox |
| Operating System | Linux server administration | AlmaLinux, Debian |
| Management | Remote configuration and automation | OpenSSH, Ansible |
| Application | Containerized workload execution | Docker, Flask, Gunicorn |
| Proxy | HTTP request forwarding | Nginx |
| Cloud | Cloud infrastructure provisioning | Azure, Terraform |
| Delivery | Automated application lifecycle | GitHub Actions, GHCR |
| Observability | Infrastructure monitoring | Prometheus, Grafana |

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

## Local Infrastructure

### Management Node — mgmt01

The management node serves as the centralized infrastructure administration point.

<details>
<summary><b>Local Infrastructure Validation</b></summary>

### AlmaLinux Management Node

![Management Node](docs/screenshots/01-local-infrastructure/mgmt01-mgmt-node.webp)

### Debian Application Node

![Application Node](docs/screenshots/01-local-infrastructure/app01-application-node.webp)

### Internal Network Connectivity

![Network Connectivity](docs/screenshots/01-local-infrastructure/connectivity.webp)

</details>

| Property | Configuration |
|---|---|
| Operating System | AlmaLinux 9 |
| Hostname | mgmt01 |
| Internal IP Address | 192.168.56.10 |
| Network Interfaces | NAT and Host-only |
| Installed Tools | OpenSSH, Git, Python |
| Planned Tools | Ansible, Terraform, Azure CLI |

The management node will be responsible for infrastructure provisioning, automated configuration management and remote application deployment.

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

Inter-node ICMP connectivity has been successfully verified. SSH connectivity has been established during testing, although persistent firewall configuration remains an outstanding task.

## Containerized Application

The application consists of a lightweight REST API developed in Python using Flask and served through Gunicorn.

Nginx acts as a reverse proxy, forwarding incoming HTTP requests to the application container through a dedicated Docker bridge network.

<details>
<summary><b>Docker Environment Validation</b></summary>

### Docker Engine and Compose

![Docker Environment](docs/screenshots/01-local-infrastructure/docker.png)

### Nginx Container Validation

![Nginx Container](docs/screenshots/01-local-infrastructure/nginx-container-validation.webp)

</details>

<details>
<summary><b>Application Deployment Validation</b></summary>

### Docker Compose Deployment

![Compose Deployment](docs/screenshots/01-local-infrastructure/compose-deployment.webp)

### REST API and Health Endpoint

![Application Validation](docs/screenshots/01-local-infrastructure/application-validation.webp)

### Container Health and Resource Utilization

![Container Health](docs/screenshots/01-local-infrastructure/container-health.webp)

</details>
<details>
<summary><b>Application Deployment Validation</b></summary>

### Docker Compose Deployment

![Compose Deployment](docs/screenshots/01-local-infrastructure/compose-deployment.png)

### Application Endpoints

![Application Validation](docs/screenshots/01-local-infrastructure/application-validation.png)

### Container Health Check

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

Both endpoints have been successfully validated in the local environment. The application is currently bound to localhost to avoid unnecessary network exposure during development.
