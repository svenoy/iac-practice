# These attributes will be needed by other modules or stacks, so they are exported as outputs from 
# this module; they will be taken into the root state file and can be referenced by other modules 
# or stacks (primarily as inputs, possible also as outputs). Thus, the root state serves as a "hub" 
# for the other modules or stacks (which are "spokes" in this architecture).
output "vnet_id" {
  description = "ID of the virtual network"
  value       = module.network.vnet_id
}

output "subnet_id" {
  description = "ID of the subnet for private storage access"
  value       = module.network.subnet_id
}
