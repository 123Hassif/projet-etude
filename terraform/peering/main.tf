terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
  required_version = ">= 1.3.0"
}

provider "azurerm" {
  features {}
}

# ─────────────────────────────────────────────
# Récupération des VNets existants via data sources
# ─────────────────────────────────────────────
data "azurerm_virtual_network" "vnet_stack1" {
  name                = var.vnet_stack1_name
  resource_group_name = var.rg_stack1_name
}

data "azurerm_virtual_network" "vnet_stack2" {
  name                = var.vnet_stack2_name
  resource_group_name = var.rg_stack2_name
}

# ─────────────────────────────────────────────
# Peering stack1 → stack2
# ─────────────────────────────────────────────
resource "azurerm_virtual_network_peering" "stack1_to_stack2" {
  name                      = "peering-stack1-to-stack2"
  resource_group_name       = var.rg_stack1_name
  virtual_network_name      = data.azurerm_virtual_network.vnet_stack1.name
  remote_virtual_network_id = data.azurerm_virtual_network.vnet_stack2.id

  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = false
  use_remote_gateways          = false
}

# ─────────────────────────────────────────────
# Peering stack2 → stack1
# (le peering Azure est bidirectionnel, les 2 sens sont obligatoires)
# ─────────────────────────────────────────────
resource "azurerm_virtual_network_peering" "stack2_to_stack1" {
  name                      = "peering-stack2-to-stack1"
  resource_group_name       = var.rg_stack2_name
  virtual_network_name      = data.azurerm_virtual_network.vnet_stack2.name
  remote_virtual_network_id = data.azurerm_virtual_network.vnet_stack1.id

  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = false
  use_remote_gateways          = false
}
