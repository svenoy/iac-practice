resource "azurerm_resource_group" "rg" {
  name     = "ss963-drill5-rg"
  location = "norwayeast"
}

module "net" {
  source              = "./modules/simple-net"
  name_prefix         = "ss963" # Corrected error here
  resource_group_name = azurerm_resource_group.rg.name
}

output "network_id" {
  value = module.net.vnet_id # Corrected error here
}


# The child module and root module contain(ed) 4 deliberate errors involving 
# variable validation, map key lookup, and module input/output interfaces.