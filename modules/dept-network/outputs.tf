output "vnet_name" {
  description = "Name of the created virtual network"
  value       = azurerm_virtual_network.this.name
}

output "subnet_id" {
  description = "ID of the created subnet"
  value       = azurerm_subnet.this.id
}