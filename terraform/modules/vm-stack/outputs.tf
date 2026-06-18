# ============================================================
# MODULE: vm-stack — Outputs
# ============================================================

output "resource_group_name" {
  description = "Nom du Resource Group créé"
  value       = azurerm_resource_group.main.name
}

output "resource_group_id" {
  description = "ID du Resource Group"
  value       = azurerm_resource_group.main.id
}

output "vnet_id" {
  description = "ID du Virtual Network"
  value       = azurerm_virtual_network.main.id
}

output "vnet_name" {
  description = "Nom du Virtual Network"
  value       = azurerm_virtual_network.main.name
}

output "subnet_id" {
  description = "ID du subnet principal"
  value       = azurerm_subnet.main.id
}

output "nsg_id" {
  description = "ID du Network Security Group"
  value       = azurerm_network_security_group.main.id
}

output "vm_names" {
  description = "Liste des noms de VMs (Linux)"
  value       = azurerm_linux_virtual_machine.vm[*].name
}

output "vm_ids" {
  description = "Liste des IDs de VMs (Linux)"
  value       = azurerm_linux_virtual_machine.vm[*].id
}

output "vm_private_ips" {
  description = "Adresses IP privées des VMs"
  value       = azurerm_network_interface.vm[*].private_ip_address
}

output "vm_public_ips" {
  description = "Adresses IP publiques des VMs (si activé)"
  value       = var.enable_public_ip ? azurerm_public_ip.vm[*].ip_address : []
}

output "bastion_public_ip" {
  description = "IP publique du Bastion (si activé)"
  value       = var.enable_bastion ? azurerm_public_ip.bastion[0].ip_address : null
}
