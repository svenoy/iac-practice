output "storage_account_name" {
  description = "Name of the brewery order storage account"
  value       = azurerm_storage_account.orders.name
}

output "container_name" {
  description = "Private blob container for order files"
  value       = azurerm_storage_container.orders.name
}

output "private_endpoint_ip" {
  description = "Private IP address assigned inside the network subnet"
  value       = azurerm_private_endpoint.blob.private_service_connection[0].private_ip_address
}

output "consumed_subnet_id" {
  description = "Subnet ID read from the network remote state"
  value       = data.terraform_remote_state.network.outputs.subnet_id
}