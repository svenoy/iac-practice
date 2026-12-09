# Root outputs are saved in this stack's remote state file. Separate stacks (such as 
# m12-case/storage) read these values using a terraform_remote_state data source.
# Child modules cannot read remote state directly; a root stack passes values down
# to child modules through input variables.
output "vnet_id" {
  description = "ID of the virtual network"
  value       = module.network.vnet_id
}

output "subnet_id" {
  description = "ID of the subnet for private storage access"
  value       = module.network.subnet_id
}
