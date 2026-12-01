
output "resource_group_name" {
  description = "Azure resource group"
  value       = azurerm_resource_group.main.name
}

output "vm_name" {
  description = "Cloud virtual machine name"
  value       = azurerm_linux_virtual_machine.main.name
}

output "public_ip_address" {
  description = "Cloud VM public IP address"
  value       = azurerm_public_ip.main.ip_address
}

output "private_ip_address" {
  description = "Cloud VM private IP address"
  value       = azurerm_network_interface.main.private_ip_address
}
