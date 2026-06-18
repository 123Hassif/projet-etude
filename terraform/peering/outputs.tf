output "peering_stack1_to_stack2_id" {
  description = "ID du peering stack1 → stack2"
  value       = azurerm_virtual_network_peering.stack1_to_stack2.id
}

output "peering_stack2_to_stack1_id" {
  description = "ID du peering stack2 → stack1"
  value       = azurerm_virtual_network_peering.stack2_to_stack1.id
}

output "vnet_stack1_address_space" {
  description = "CIDR du VNet stack1"
  value       = data.azurerm_virtual_network.vnet_stack1.address_space
}

output "vnet_stack2_address_space" {
  description = "CIDR du VNet stack2"
  value       = data.azurerm_virtual_network.vnet_stack2.address_space
}
