# a. data "terraform_remote_state" "network" reads subnet_id from m12-case/dev/network.tfstate.
# b. azurerm_storage_account.orders disables public blob access, enables 7-day soft delete, and 
#    blocks accidental deletion (prevent_destroy = true).
# c. azurerm_storage_container.orders creates a private orders container.
# d. azurerm_private_endpoint.blob connects the storage account to your remote subnet_id over a 
#    private VNet IP. (In Azure, an endpoint is a private IP address in your VNet that connects 
#    you privately and securely to a service powered by Azure Private Link.)

locals {
  prefix               = "${var.short_name}-lyngheia-${var.environment}"
  storage_account_name = "stlyngheia${var.environment}${var.short_name}"
}

data "terraform_remote_state" "network" {
  backend = "azurerm"

  config = {
    resource_group_name  = "rg-demo-backend-ss963"
    storage_account_name = "stdemoss963"
    container_name       = "tfstate"
    key                  = "m12-case/dev/network.tfstate"
    use_azuread_auth     = true
  }
}

resource "azurerm_resource_group" "this" {
  name     = "${local.prefix}-stor-rg"
  location = var.location
}

resource "azurerm_storage_account" "orders" {
  name                            = local.storage_account_name
  resource_group_name             = azurerm_resource_group.this.name
  location                        = azurerm_resource_group.this.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false

  blob_properties {
    delete_retention_policy {
      days = 7
    }
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_storage_container" "orders" {
  name                  = "orders"
  storage_account_id    = azurerm_storage_account.orders.id
  container_access_type = "private"
}

resource "azurerm_private_endpoint" "blob" {
  name                = "pe-${local.prefix}-blob"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  subnet_id           = data.terraform_remote_state.network.outputs.subnet_id

  private_service_connection {
    name                           = "psc-${local.prefix}-blob"
    private_connection_resource_id = azurerm_storage_account.orders.id
    is_manual_connection           = false
    subresource_names              = ["blob"]
  }
}