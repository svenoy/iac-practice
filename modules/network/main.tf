# This reusable building block encapsulates low-level Azure networking resources and their naming rules.
# Callers cannot see or touch internal resources directly; they only interact through the input 
# and output interface. Values enter via variables.tf, get assigned to resource arguments here, and 
# selected resource attributes leave via outputs.tf.
# This folder has no state file and is never deployed on its own (and has no knowledge of environments).
# Its outputs.tf defines its output interface, exposing the specific resource attributes needed by callers.

resource "azurerm_virtual_network" "this" {
  name                = "vnet-${var.prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = [var.vnet_cidr]
}

resource "azurerm_subnet" "app" {
  name                 = "snet-${var.prefix}"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = [var.subnet_cidr]
}

# For M10 on refactoring, we want to rename the subnet resource from "this" to "app". The "moved" 
# block tells Terraform that the resource has been renamed, so that it can update the state file 
# accordingly without destroying and recreating the resource.
moved {
  from = azurerm_subnet.this
  to   = azurerm_subnet.app
}

resource "azurerm_subnet" "data" {
  name                 = "${var.prefix}-data-subnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = [cidrsubnet(var.vnet_cidr, 8, 2)]
}

# Added in course module 9 (on testing); it is used to simulate validation errors 
# (as specified in network.tftest.hcl). SSH (port 22) is here allowed to be open to 
# the internet (source address prefix "*"), but a test checks that it is not.
# (In M10: don't change resource name to "app".)
resource "azurerm_network_security_group" "this" {
  name                = "${var.prefix}-nsg"
  location            = var.location
  resource_group_name = var.resource_group_name

  security_rule {
    name                       = "ssh"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.ssh_source_prefix # I first used "*" to simulate validation error, but then a variable fixed the validation error.
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "this" {
  subnet_id                 = azurerm_subnet.app.id
  network_security_group_id = azurerm_network_security_group.this.id
}
