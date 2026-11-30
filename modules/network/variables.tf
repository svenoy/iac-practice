# These child-module variables will receive values from the parent module. The child 
# modules will use them to create the resources. 

variable "prefix" {
  type = string

  validation {
    condition     = can(regex("^[a-z0-9-]{3,20}$", var.prefix))
    error_message = "prefix must use lowercase letters, numbers, and hyphens (3-20 chars)."
  }
  # validation added in course module 9 (on testing); it is used to simulate validation errors.
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "vnet_cidr" {
  type = string
}

variable "subnet_cidr" {
  type = string
}

# Added in module 9 (on testing); it remedies the validation error that is simulated 
# in network.tftest.hcl (where SSH is allowed to be open to the internet). The default 
# value of this variable is used in main.tf to set the source_address_prefix of the NSG 
# rule for SSH (port 22).
variable "ssh_source_prefix" {
  type    = string
  default = "VirtualNetwork"
}
