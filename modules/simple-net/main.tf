variable "name_prefix" {
  type = string
}

variable "location" {
  type    = string
  default = "norwayeast"

  validation {
    condition     = contains(["norwayeast", "westeurope"], var.location) # Corrected error here
    error_message = "Location must be norwayeast or westeurope."
  }
}

variable "resource_group_name" {
  type = string
}

variable "subnets" {
  type = map(string)
  default = {
    web = "10.0.1.0/24"
    db  = "10.0.2.0/24"
  }
}

resource "azurerm_virtual_network" "this" {
  name                = "${var.name_prefix}-vnet"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = ["10.0.0.0/16"]
}

resource "azurerm_subnet" "this" {
  for_each             = var.subnets
  name                 = "${var.name_prefix}-${each.key}"
  resource_group_name  = var.resource_group_name # Corrected error here: was "var.resource_group_name"
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = [each.value]
}

output "vnet_id" {
  value = azurerm_virtual_network.this.id
}

output "web_subnet_id" {
  value = azurerm_subnet.this["web"].id # Corrected error here: was .this.
}
