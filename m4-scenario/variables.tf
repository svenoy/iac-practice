variable "prefix" {
  description = "Unique student prefix"
  type        = string
  default     = "ss963"
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "norwayeast"
}

variable "departments" {
  description = "Network settings per department"
  type = map(object({
    network_number = number
    allowed_ports  = list(number)
  }))
  default = {
    sales = {
      network_number = 10
      allowed_ports  = [443]
    }
    it = {
      network_number = 20
      allowed_ports  = [22, 443]
    }
  }
}