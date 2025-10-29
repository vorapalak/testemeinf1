# RG
rg_name = "containerapps-rg"
# Location
location = "East US"
# Log Analytics Workspace variables
log_analytics_workspace_name = "containerapps-log-workspace"
log_analytics_sku            = "PerGB2018"
# Application Insights variables
application_insights_name = "containerapps-app-insights"
application_insights_type = "web"
# Key Vault variables
kv_sku = "standard"
# Azure Container Registry variables
acr_name          = "containerappsemrsnacr"
acr_sku           = "Premium"
acr_admin_enabled = true
# Storage Account variables
storage_account_name             = "containerappsstaemrsn"
storage_account_tier             = "Standard"
storage_account_replication_type = "LRS"
# Security compliance settings
storage_account_public_network_access_enabled   = false
storage_account_allow_nested_items_to_be_public = false
storage_account_shared_access_key_enabled       = true
storage_account_min_tls_version                 = "TLS1_2" # Enforces latest TLS for security compliance
storage_account_blob_properties = {
  versioning_enabled       = true # Enable versioning for better data protection
  change_feed_enabled      = false
  default_service_version  = "2020-06-12"
  last_access_time_enabled = false
  container_delete_retention_policy = {
    days = 30 # Longer retention for production
  }
  delete_retention_policy = {
    days = 90 # REQUIRED: Blob soft delete enabled for security compliance (longer retention for prod)
  }
}
storage_account_network_rules = {
  default_action             = "Deny"
  bypass                     = ["AzureServices"]
  ip_rules                   = []
  virtual_network_subnet_ids = []
}
storage_account_containers  = []
storage_account_queues      = []
storage_account_tables      = []
storage_account_file_shares = []
# VNET variables
# vnet_address_space      = ["10.0.0.0/16"]
# subnet_address_prefixes = ["10.0.1.0/24"]
# Private DNS Zone variables
pvt_dns_zone_domain = "test.emrsn.com"
# Cosmos DB variables
cosmos_db_name       = "containerapps-cosmosdb"
cosmos_db_offer_type = "Standard"
cosmos_db_kind       = "GlobalDocumentDB"
# Container Apps Environment variables
container_app_env_name = "containerapps-env"
logs_destination       = "log-analytics" # Options: log-analytics, app-insights, none
# Container Apps variables
container_app_name          = "containerappsemrsn"
container_app_revision_mode = "Single" # Options: Single, Multiple
# Tags
tags = {
  environment = "demo"
  project     = "containerapps"
  owner       = "emrsn"
}
