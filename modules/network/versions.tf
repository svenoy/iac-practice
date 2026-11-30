terraform {
  required_version = ">= 1.7.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.0.0"
    }
  }
}

# File added in course module 9 (on testing); it is needed to ensure that the 
# azurerm provider is installed when running the tests.
