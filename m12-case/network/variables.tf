variable "environment" {
  description = "Deployment environment (dev or prod)"
  type        = string

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "Environment must be either dev or prod."
  }
}

variable "short_name" {
  description = "Lowercase student identifier used in resource names"
  type        = string
  default     = "ss963"

  validation {
    condition     = can(regex("^[a-z0-9]+$", var.short_name))
    error_message = "short_name must contain only lowercase letters and numbers."
  }
}

variable "location" {
  description = "Allowed Azure region"
  type        = string
  default     = "norwayeast"
}

variable "vnet_cidr" {
  description = "Address space for the virtual network"
  type        = string
}

variable "subnet_cidr" {
  description = "Address prefix for the application subnet"
  type        = string
}
