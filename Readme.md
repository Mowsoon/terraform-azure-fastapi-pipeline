# Enterprise-Grade Serverless API & DevOps Pipeline

## Overview (Context & Purpose)
This repository contains a full-stack implementation of a serverless microservice hosted on Azure. It demonstrates advanced Cloud Architecture, DevOps orchestration, and Site Reliability Engineering (SRE) practices.

**Portfolio Context & "Over-Engineering" Disclaimer:** This repository is an anonymized extract from a real-world enterprise project. While the actual production infrastructure was bootstrapped using Azure CLI scripts (due to specific operational right segregations and organizational constraints), this repository deliberately includes a complete **Terraform (IaC)** implementation. This "over-engineering" showcases the ability to design highly modular, reproducible, and state-managed cloud infrastructures matching industry Gold Standards.

---

## Part 1: Architecture & SRE Principles (Explanation)

The project is built on three core pillars: Clean Code, Zero Trust Security, and CI/CD Automation.

### 1. Zero Trust & Identity Lifecycle Management
The infrastructure completely eliminates the reliance on static, long-lived credentials where possible, adopting a "Secretless" architecture.
* **Workload Identity Federation (WIF):** The Azure DevOps pipelines (`azure-pipelines-*.yml`) authenticate to Azure Resource Manager using OIDC ephemeral tokens. No Service Principal Keys are stored.
* **Managed Identities (System Assigned):** The Container App does not use passwords to pull images from the Container Registry (ACR) or to read application secrets from Azure Key Vault. It relies on strict Azure RBAC role assignments (`AcrPull`, `Key Vault Secrets User`).
* **Automated Secret Rotation:** For external systems requiring static secrets (e.g., Entra ID SSO), a dedicated cron-triggered pipeline (`azure-pipelines-secret-rotation.yml`) autonomously generates a new secret, updates the Container App configuration, and revokes the old credential every 90 days.

### 2. Infrastructure as Code (Terraform)
The `terraform/` directory defines the entire cloud footprint using AzureRM.
* **Modularity:** The infrastructure is encapsulated in a reusable module (`modules/module_name`), decoupling resource definitions from environment-specific variables.
* **Remote State:** State files are securely managed in an Azure Storage Account container with locking mechanisms to prevent concurrent state corruption.
* **Automated Provisioning:** Evaluated and applied via a dedicated CI/CD pipeline (`azure-pipelines-tf.yml`) featuring `terraform plan` and `terraform apply` stages.

### 3. Continuous Integration & Deployment (CI/CD)
The application deployment (`azure-pipelines-app.yml`) acts as a rigorous Quality & Security Gate.
* **SAST & Linting:** Code is statically analyzed using `flake8` (enforcing PEP 8, Max Cyclomatic Complexity ≤ 10) and `bandit` for security flaws.
* **Container Security:** Docker images are scanned for critical CVEs using `Trivy` prior to deployment.
* **Zero-Downtime Rollout:** Revisions are pushed to Azure Container Apps seamlessly, routing traffic only when the new container passes its `liveness` and `readiness` HTTP probes.

---

## Part 2: Technical Stack (Reference)

### Application (Backend)
* **Language:** Python 3.12
* **Framework:** FastAPI
* **Data Processing:** Pandas, OpenPyXL
* **Containerization:** Multi-stage Docker build (distroless/minimal footprint running as a non-root user).

### Cloud Infrastructure (Azure)
* **Compute:** Azure Container Apps (Consumption Plan)
* **Storage/Registry:** Azure Container Registry (ACR)
* **Security:** Azure Key Vault, Microsoft Entra ID (Easy Auth)
* **Observability:** Azure Log Analytics Workspace

### Automation & Tooling
* **IaC:** Terraform `~> 1.8`
* **Pipelines:** Azure DevOps (YAML)

---

## Part 3: Repository Structure (Reference)

```text
.
├── azure-pipelines-app.yml            # CI/CD: Application build, scan, and deploy
├── azure-pipelines-secret-rotation.yml# CI/CD: Automated Entra ID credential rotation
├── azure-pipelines-tf.yml             # CI/CD: Terraform Plan & Apply
├── Dockerfile                         # Multi-stage optimized container image
├── src/                               # Application source code (Domain-Driven Design structure)
│   ├── api/                           # FastAPI routing
│   ├── core/                          # Fail-fast configuration management
│   ├── domain/                        # Dataclasses and entities
│   ├── integrations/                  # External API wrappers (Requests)
│   ├── services/                      # Core business logic (Orchestration, Pandas processing)
│   └── main.py                        # ASGI Server entry point
└── terraform/
    ├── environments/prod/             # Environment-specific tfvars and backend configurations
    └── modules/module_name/           # Core infrastructure definitions (ACR, ACA, KV, RBAC)
```

---

## Part 4: Operations & Execution (How-to)

### Local Development
1. Clone the repository and initialize a virtual environment (`python -m venv .venv`).
2. Install dependencies: `pip install -r requirements.txt`.
3. Create a `.env` file at the root containing the mandatory variables defined in `src/core/config.py`.
   * *Note: Set `DEFAULT_PM_EMAIL` to bypass the Azure Easy Auth proxy header requirement locally.*
4. Start the ASGI server: `uvicorn src.main:app --reload`.

### Pipeline Triggers
* **Infrastructure Changes:** Push to `main` modifying any file within the `terraform/` path triggers `azure-pipelines-tf.yml`.
* **Application Rollout:** Push to `main` modifying `src/`, `Dockerfile`, or `requirements.txt` triggers `azure-pipelines-app.yml`.
* **Security Rotation:** Executes automatically via Cron schedule.


>[!warning] Legal Disclaimer:
> This repository is published strictly for portfolio and demonstration purposes. It does not grant any license for reproduction, distribution, or commercial use.