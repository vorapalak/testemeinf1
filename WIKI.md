# MAS Infrastructure Wiki

## Overview

This repository contains Terraform Infrastructure as Code (IaC) for deploying Azure Container Apps environment and supporting services for the MAS project in development environment.

## Repository Structure

```
mas-infrastructure/
├── .ado/
│   └── mas-infra-pipelines-dev.yml        # Azure DevOps pipeline
├── terraform/env/
│   ├── main.tf                            # Main Terraform configuration
│   ├── provider.tf                        # Azure provider setup
│   ├── backend.tf                         # Remote state backend
│   ├── var.tf                             # Variable definitions
│   ├── outputs.tf                         # Output values
│   ├── azure_*_main.tf                    # Service configurations
│   ├── azure_*_var.tf                     # Service variables
│   └── dev/
│       └── mas-dev.auto.tfvars           # Environment values
├── README.md
└── WIKI.md
```

## Terraform Modules

### Infrastructure Components

**Resource Group**

- `azure_resource_group_main.tf` - Creates/references the main resource group
- Uses existing `rg-z-cus-msol-mas-n-001`

**Virtual Network**

- `azure_virtual_network_main.tf` - References existing VNET and subnets
- VNET: `vnet-z-mas-002`
- PE Subnet: `sn-z-autosol-mas-n-001`
- ACA Subnet: `sn-z-autosol-mas-n-002`

**Container Registry**

- `azure_container_registry_main.tf` - ACR with private endpoint
- Name: `acrcusmsolmasn001`
- SKU: Premium
- Public access: Disabled

**Container Apps Environment**

- `azure_container_app_main.tf` - Container Apps environment and app
- Environment: `aca-env-cus-msol-mas-n-001`
- App: `mas-workstation`
- Private network with internal load balancer

**Cosmos DB**

- `azure_cosmosdb_account_main.tf` - MongoDB-compatible database
- Name: `cosmodb-cus-msol-mas-n-001`
- MongoDB API enabled
- Private endpoint enabled

**Key Vault**

- `azure_key_vault_main.tf` - Secret and configuration storage
- Name: `kv-cus-msol-mas-n-001`
- RBAC authorization enabled
- Private endpoint enabled

**Storage Account**

- `azure_storage_account_main.tf` - Blob and file storage
- Name: `sascusmsolmasn001`
- Private endpoint enabled
- Public access disabled

**User-Assigned Managed Identity**

- `azure_managed_identity_main.tf` - Identity for Container Apps
- Name: `umi-cus-msol-mas-n-001`
- Used by container apps to access other services

**RBAC Assignments**

- `azure_rbac_main.tf` - Role assignments for managed identity
- ACR Pull permissions
- Key Vault access
- Storage account access
- Cosmos DB access

**Private Endpoints**

- `azure_private_endpoint_main.tf` - Private endpoints for all services
- `azure_private_dns_zone_main.tf` - Private DNS zones

**Monitoring**

- `azure_log_analytics_main.tf` - Log Analytics workspace
- `azure_application_insights_main.tf` - Application monitoring

## Configuration Files

### Feature Flags in `mas-dev.auto.tfvars`

Control which components get deployed:

```hcl
enable_container_registry        = true
enable_container_app_environment = true  
enable_container_app             = true
enable_cosmos_db                 = true
enable_key_vault                 = true
enable_storage_account           = true
enable_private_dns_zone          = true
enable_application_insights      = true
enable_log_analytics             = true
```

### RBAC Configuration

Enable specific permissions for the managed identity:

```hcl
enable_rbac_assignments               = true
enable_acr_push_permissions           = true
enable_cosmosdb_write_access          = true  
enable_resource_group_reader_access   = true
enable_network_contributor_access     = true
enable_private_dns_contributor_access = true
enable_monitoring_metrics_publisher   = true
```

### Pipeline Variables

The deployment uses `mas-api-dev-app-variables` variable group:

**Terraform State Backend:**

- `terraform_backendResourceGroup`: Resource group for state storage
- `terraform_backendStorageAccount`: Storage account for Terraform state
- `terraform_backendContainer`: Container name for state file
- `terraform_backendKey`: State file name

**Azure Configuration:**

- `subscription`: Target Azure subscription ID
- `azureServiceConnection`: Service connection for authentication
- `buildPool`: Agent pool for pipeline execution

**Container Configuration:**

- `containerAppName`: Name of the container app to deploy
- `acrLoginServer`: ACR login server URL
- `acr_repository`: Container repository name
- `containerCpu`: CPU allocation
- `containerMemory`: Memory allocation
- `minReplicas`: Minimum container instances
- `maxReplicas`: Maximum container instances

## Pipeline Process

### Trigger

Pipeline runs when:

1. Changes made to `terraform/env/dev/mas-dev.auto.tfvars`
2. Committed to feature branch
3. Merged to `main` branch

### Pipeline Stages

**Stage 1: Terraform Init and Plan**

- Installs Terraform
- Runs `terraform fmt -check`
- Runs `TFLint validation`
- Executes `terraform init` with backend configuration
- Runs `terraform validate`
- Executes `terraform plan` with variables from pipeline

**Stage 2: Manual Approval**

- Uses `terraform-approval-dev` environment
- Requires manual approval before applying changes
- Review planned changes before approval

**Stage 3: Terraform Apply**

- Re-runs `terraform init`
- Executes `terraform apply` with auto-approve
- Deploys all infrastructure changes

### Pipeline Commands

The pipeline passes these variables to Terraform:

```bash
terraform plan \
  -var-file=dev/mas-dev.auto.tfvars \
  -var="container_name=$(containerAppName)" \
  -var="container_image=$(acrLoginServer)/$(acr_repository):latest" \
  -var="container_cpu=$(containerCpu)" \
  -var="container_memory=$(containerMemory)" \
  -var="min_replicas=$(minReplicas)" \
  -var="max_replicas=$(maxReplicas)" \
  -var="ingress_external_enabled=$(ingressExternalEnabled)" \
  -var="ingress_target_port=$(ingressTargetPort)" \
  -var="ingress_transport=$(ingressTransport)"
```

## Development Workflow

1. **Make Infrastructure Changes**
   - Edit `terraform/env/dev/mas-dev.auto.tfvars`
   - Modify Terraform configuration files as needed

2. **Test Changes**
   - Create feature branch
   - Commit changes
   - Push to Azure DevOps

3. **Deploy Changes**
   - Create pull request to `main` branch
   - Review and merge PR
   - Pipeline automatically triggers
   - Approve deployment in `terraform-approval-dev` environment

4. **Verify Deployment**
   - Check Azure Portal for deployed resources
   - Review pipeline logs for any issues

## Important Notes
>
> **Important**: When creating private endpoints, DNS zone configuration requires manual intervention. After creating private endpoints through Terraform, a support ticket must be raised to obtain the private DNS zone IDs. These zone IDs should then be updated in the Terraform configuration variables for proper DNS resolution.

⚠️ **Variable Group Updates**: If you change resource names, subscription IDs, or backend storage configuration, update the `mas-api-dev-app-variables` variable group in Azure DevOps Library.

⚠️ **Development Only**: Current configuration is for development environment only. Production configuration would require separate variable groups and pipeline.
