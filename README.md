# MAS Infrastructure - Terraform Deployment

## Overview

This repository contains Terraform Infrastructure as Code (IaC) for deploying Azure Container Apps environment with supporting services for the MAS (Measurement Solutions) project.

## What's in the Repository

### Pipeline

- `mas-infra-pipelines-dev.yml` - Azure DevOps pipeline for infrastructure deployment

### Terraform Configuration Files

- `main.tf` - Main configuration with data sources
- `provider.tf` - Azure provider configuration  
- `backend.tf` - Remote state backend configuration
- `var.tf` - Variable definitions and feature flags
- `outputs.tf` - Output values for deployed resources
- `dev/mas-dev.auto.tfvars` - Development environment configuration values

### Infrastructure Components (Modular Files)

- `azure_application_insights_main.tf` / `azure_application_insights_var.tf` - Application monitoring
- `azure_container_app_main.tf` / `azure_container_app_var.tf` - Container Apps configuration
- `azure_container_registry_main.tf` / `azure_container_registry_var.tf` - ACR setup
- `azure_cosmosdb_account_main.tf` / `azure_cosmosdb_account_var.tf` - MongoDB database
- `azure_key_vault_main.tf` / `azure_key_vault_var.tf` - Secrets management
- `azure_log_analytics_main.tf` / `azure_log_analytics_var.tf` - Logging workspace
- `azure_managed_identity_main.tf` / `azure_managed_identity_var.tf` - User-assigned identity
- `azure_private_dns_zone_main.tf` / `azure_private_dns_zone_var.tf` - Private DNS
- `azure_private_endpoint_main.tf` / `azure_private_endpoint_var.tf` - Private endpoints
- `azure_rbac_main.tf` / `azure_rbac_var.tf` - Role assignments
- `azure_resource_group_main.tf` / `azure_resource_group_var.tf` - Resource group
- `azure_storage_account_main.tf` / `azure_storage_account_var.tf` - Storage account
- `azure_virtual_network_main.tf` / `azure_virtual_network_var.tf` - Network configuration

## Configuration

### Key Configuration File: `mas-dev.auto.tfvars`

This file contains all the development environment values:

**Resource Group & Location**

```hcl
rg_name = "rg-z-cus-msol-mas-n-001"
location = "northcentralus"
```

**Feature Flags** (enable/disable components)

```hcl
enable_container_registry = true
enable_container_app = true
enable_cosmos_db = true
enable_key_vault = true
enable_storage_account = true
```

**Container App Settings**

```hcl
container_app_name = "mas-workstation"
container_app_env_name = "aca-env-cus-msol-mas-n-001"
```

## How to Deploy

The infrastructure is deployed via Azure DevOps pipeline only.

**Trigger**:

- Make changes to `terraform/env/dev/mas-dev.auto.tfvars`
- Commit to a feature branch
- Create pull request to `main` branch
- Merge to `main` branch triggers the pipeline

**Pipeline Process**:

1. **Terraform Init & Plan** - Validates and shows planned changes
2. **Manual Approval** - Uses `terraform-approval-dev` environment
3. **Terraform Apply** - Deploys the infrastructure

## Variables Used

The pipeline uses the `mas-api-dev-app-variables` variable group:

**Terraform Backend**:

- `terraform_backendResourceGroup`: `rg-z-cus-msol-mas-n-001`
- `terraform_backendStorageAccount`: `saszcusmsolmasnmgmt`
- `terraform_backendContainer`: `tfstatefile`
- `terraform_backendKey`: `msol-mas-n-dev.tfstate`
- `terraform_WorkingDirectory`: `$(System.DefaultWorkingDirectory)/terraform/env`
- `terraform_tfvarsFile`: `dev/mas-dev.auto.tfvars`

**Azure Connection**:

- `azureServiceConnection`: `MSOL-MAS-FX-N-SECRET`
- `subscription`: `8c9f12e3-bcfc-405a-99f7-d5f31c286229`
- `buildPool`: `MSOL-SYN-DataScience`

## Important

⚠️ **Variable Group Updates**: If infrastructure values change (resource names, subscription, backend storage, etc.), update the `mas-api-dev-app-variables` variable group in Azure DevOps Library before running the pipeline.

### Pipeline Stages

1. **Terraform Init & Plan** - Initialize and generate deployment plan
2. **Manual Approval** - Review and approve changes via Azure DevOps environment
3. **Terraform Apply** - Deploy approved infrastructure changes

### Pipeline Configuration

The pipeline is configured with:

- **Trigger**: Changes to `terraform/env/mas-dev.auto.tfvars`
- **Working Directory**: `terraform/env`
- **Variable File**: `mas-dev.auto.tfvars`
- **Backend Storage**: Remote state in Azure Storage Account
- **Service Connection**: `MSOL-MAS-FX-N-SECRET`

## Making Infrastructure Changes

### 1. Modify Configuration

Edit the `mas-dev.auto.tfvars` file to change:

- Resource names and configurations
- Feature flags to enable/disable components
- Container settings (image, CPU, memory, environment variables)
- Networking and security settings

### 2. Commit and Deploy

```bash
git add mas-dev.auto.tfvars
git commit -m "Update container configuration"
git push origin main
```

The Azure DevOps pipeline will automatically trigger and deploy the changes after manual approval.

**Note**: All infrastructure changes must go through the Azure DevOps pipeline. Local Terraform execution is not recommended for this environment.

## Container App Configuration

The infrastructure supports flexible container app configuration through variables in `mas-dev.auto.tfvars`:

```hcl
# Container Settings
container_cpu    = 0.25
container_memory = "0.5Gi"
min_replicas     = 1
max_replicas     = 2

# Environment Variables
container_env_vars = {
  AZURE_CLIENT_ID = "06cd4676-e9d8-42da-9397-b74ae8ef0cc4"
  # Add more environment variables as needed
}

# Ingress Settings
ingress_external_enabled = true
ingress_target_port      = 80
ingress_transport        = "auto"
```

## Troubleshooting

### Common Issues

1. **Pipeline Failures**: Check Azure DevOps pipeline logs for detailed error messages
2. **State Lock**: If Terraform state is locked, check for running pipelines in Azure DevOps
3. **Resource Naming**: Ensure globally unique names for storage accounts and container registries
4. **Permissions**: Verify service principal has sufficient Azure permissions in the service connection

### Pipeline Debugging

- Review the pipeline execution logs in Azure DevOps
- Check the Terraform plan output for configuration issues
- Verify the manual approval was completed by authorized users
- Ensure the `mas-dev.auto.tfvars` file contains valid configuration values

## Best Practices

- Always test changes in development environment first
- Use meaningful commit messages for infrastructure changes
- Review Terraform plans carefully before approval
- Keep sensitive values in Azure Key Vault, not in tfvars files
- Use feature flags to enable/disable components as needed

## Support

For questions or issues:

1. Check the [WIKI.md](./WIKI.md) for detailed documentation
2. Review Azure DevOps pipeline logs for deployment issues
3. Contact the infrastructure team for assistance

---

*This infrastructure is currently configured for development environment only.*
