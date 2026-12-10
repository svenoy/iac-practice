output "subscription_id" {
  description = "Active Azure subscription ID read via data source"
  value       = data.azurerm_client_config.current.subscription_id
}

output "department_subnets" {
  description = "Created subnet ID per department"
  value       = { for dept, mod in module.dept_net : dept => mod.subnet_id }
}