output "public_ip_address" {
  description = "Adresse IP publique de la VM"
  value       = azurerm_public_ip.public_ip.ip_address
}

output "vm_name" {
  description = "Nom de la VM"
  value       = azurerm_linux_virtual_machine.vm.name
}

output "resource_group_name" {
  description = "Nom du Resource Group"
  value       = azurerm_resource_group.rg.name
}
