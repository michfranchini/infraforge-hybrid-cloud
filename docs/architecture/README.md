```mermaid

flowchart TD
    HOST["Windows Host<br/>192.168.56.1"]

    subgraph LOCAL["On-Premises — VirtualBox"]
        NET["Host-only Network<br/>192.168.56.0/24"]
        MGMT["mgmt01 — AlmaLinux 9<br/>192.168.56.10<br/>Ansible · Terraform · Azure CLI"]
        APP["app01 — Debian 13<br/>192.168.56.20"]
        LSTACK["Docker Compose<br/>Nginx · Flask · Gunicorn"]
        NET --- MGMT
        NET --- APP
        MGMT -->|SSH / Ansible| APP
        APP --- LSTACK
    end

    INTERNET["NAT / Internet"]

    subgraph AZURE["Microsoft Azure — Sweden Central"]
        subgraph VNET["VNet — 10.10.0.0/16"]
            subgraph SUBNET["Subnet — 10.10.1.0/24"]
                NSG["NSG — Restricted SSH"]
                CLOUD["cloud01 — Debian 12"]
                CSTACK["Docker Compose<br/>Nginx · Flask · Gunicorn"]
                MON["Prometheus · Grafana<br/>Node Exporter"]
                NSG --> CLOUD
                CLOUD --- CSTACK
                CLOUD --- MON
            end
        end
    end

    HOST --- NET
    MGMT --> INTERNET
    INTERNET -->|SSH / Ansible| NSG

    API["Azure Resource Manager"]
    MGMT -.->|Terraform / HTTPS| API
    API -.->|Provisioning| VNET

    GH["GitHub Repository"]
    CI["GitHub Actions<br/>Build · Test · Trivy"]
    GHCR["GitHub Container Registry"]

    MGMT -->|Git push / pull| GH
    GH --> CI
    CI --> GHCR

    ```
