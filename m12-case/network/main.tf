locals {
  prefix = "${var.short_name}-lyngheia-${var.environment}"
}

resource "azurerm_resource_group" "this" {
  name     = "${local.prefix}-net-rg"
  location = var.location
}

module "network" {
  source = "git::https://github.com/svenoy/iac-practice.git//modules/network?ref=network-v1.1.0"

  prefix              = local.prefix
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  vnet_cidr           = var.vnet_cidr
  subnet_cidr         = var.subnet_cidr
}
