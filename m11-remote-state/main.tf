# This data source block reads the state file of the network module (m8-versioning) and 
# makes its outputs available to this module (m11-remote-state). This allows us to 
# reference the subnet_id output from the network module when creating a network interface 
# in this module. The remote state data source is a powerful feature that enables sharing 
# data between modules or projects (with no hardcoded values or duplicate resources).
data "terraform_remote_state" "network" {
  backend = "azurerm"

  config = {
    resource_group_name  = "rg-demo-backend-ss963"
    storage_account_name = "stdemoss963"
    container_name       = "tfstate"
    key                  = "m8-versioning/dev/network.tfstate"
    use_azuread_auth     = true
  }
}

resource "azurerm_resource_group" "app" {
  name     = "rg-m11-app-ss963"
  location = "norwayeast"
}

# Azure lets us create a virtual network card on its own without deploying a VM.
# To create the NIC, Azure requires a valid subnet_id to plug it into, thus validating 
# that the subnet exists. (If the terraform_remote_state block failed to read the other 
# project's state file—or returned a wrong/empty ID—terraform apply would immediately 
# fail with an error.) Thus this is a good example of how to use remote state to share 
# data between projects.
# On its own, this NIC does not do much (but it could be used for a VM later; the NIC would 
# be attached to the VM when it is created, with the VM using it to connect to network).
resource "azurerm_network_interface" "app" {
  name                = "nic-m11-app-ss963"
  location            = azurerm_resource_group.app.location
  resource_group_name = azurerm_resource_group.app.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = data.terraform_remote_state.network.outputs.subnet_id
    private_ip_address_allocation = "Dynamic"
  }
}
