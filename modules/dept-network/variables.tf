variable "name_prefix" {
  description = "Prefix for all resources in this department network"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Target resource group name"
  type        = string
}

variable "network_number" {
  description = "Second octet (1-254) used to build 10.X.0.0/16"
  type        = number

  validation {
    condition     = var.network_number >= 1 && var.network_number <= 254
    error_message = "network_number must be between 1 and 254."
  }
}

variable "allowed_ports" {
  description = "Inbound TCP ports to allow on the subnet"
  type        = list(number)
  default     = [443]
}