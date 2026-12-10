data "azurerm_client_config" "current" {}

resource "azurerm_resource_group" "rg" {
  name     = "${var.prefix}-nordlys-rg"
  location = var.location
}

module "dept_net" {
  source   = "../modules/dept-network"
  for_each = var.departments

  name_prefix         = "${var.prefix}-${each.key}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  network_number      = each.value.network_number
  allowed_ports       = each.value.allowed_ports
}