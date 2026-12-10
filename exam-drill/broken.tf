terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

data "azurerm_client_config" "current" {}

variable "subnets" {
  type = map(string)
  default = {
    web = "10.0.1.0/24"
    db  = "10.0.2.0/24"
  }
}

resource "azurerm_resource_group" "main" {
  name     = "ss963-drill-rg"
  location = "norwayeast"
}

resource "azurerm_virtual_network" "vnet" {
  name                = "ss963-drill-vnet"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name # Corrected error here: was "azurerm_resource_group.rg.name" but should be "azurerm_resource_group.main.name"
  address_space       = ["10.0.0.0/16"]
}

resource "azurerm_subnet" "snet" {
  for_each             = var.subnets
  name                 = "snet-${each.key}"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [each.value] # Corrected error here: was "each.value" but should be "[each.value]"
}

resource "azurerm_network_interface" "nic" {
  name                = "ss963-drill-nic"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.snet["web"].id # Corrected error here: was "azurerm_subnet.snet[0].id"
    private_ip_address_allocation = "Dynamic"
  }
}

output "sub_id" {
  value = data.azurerm_client_config.current.subscription_id # Corrected error here: data. was missing
}
