output "resolved_subnet_id" {
  value = data.terraform_remote_state.network.outputs.subnet_id
}

output "app_nic_id" {
  value = azurerm_network_interface.app.id
}
