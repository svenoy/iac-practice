# mock_provider enables Terraform to simulate Azure locally. This is useful for testing 
# modules without needing to connect to Azure. The mock_provider is a feature of the 
# Terraform Test Framework (tftest) and is not part of the Terraform language itself.
mock_provider "azurerm" {}

variables {
  prefix              = "ss963-m9"
  location            = "norwayeast"
  resource_group_name = "ss963-m9-rg"
  vnet_cidr           = "10.10.0.0/16"
  subnet_cidr         = "10.10.1.0/24"
}

run "subnets_have_expected_cidrs" {
  command = plan

  assert {
    condition     = azurerm_subnet.this.address_prefixes[0] == "10.10.1.0/24"
    error_message = "Primary subnet must be 10.10.1.0/24."
  }

  assert {
    condition     = azurerm_subnet.data.address_prefixes[0] == "10.10.2.0/24"
    error_message = "Data subnet must be 10.10.2.0/24."
  }
}

run "vnet_uses_prefix" {
  command = plan

  assert {
    condition     = azurerm_virtual_network.this.name == "vnet-ss963-m9"
    error_message = "VNet name must match <prefix>-vnet."
  }
}

run "rejects_invalid_prefix" {
  command = plan

  variables {
    prefix = "Invalid Prefix"
  }

  expect_failures = [var.prefix]
}

# This test is used to simulate validation errors (NSG rule is given in main.tf).
# The test checks that NSG rule does not allow SSH (port 22) to be open to internet 
# (source address prefix "*"). The test is expected to fail because the NSG rule in 
# main.tf allows SSH to be open to internet.
run "ssh_not_open_to_internet" {
  command = plan

  assert {
    condition = alltrue([
      for r in azurerm_network_security_group.this.security_rule :
      r.source_address_prefix != "*" if r.destination_port_range == "22"
    ])
    error_message = "SSH (port 22) must not be open to *."
  }
}