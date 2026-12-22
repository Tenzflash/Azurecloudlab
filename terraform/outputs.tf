output "public_ip" {
  description = "Public IP of the VM"
  value       = azurerm_public_ip.vm.ip_address
}

output "ssh_command" {
  description = "Command to log in to the VM"
  value       = "ssh ${var.admin_username}@${azurerm_public_ip.vm.ip_address}"
}

output "website_url" {
  description = "Open this in your browser"
  value       = "http://${azurerm_public_ip.vm.ip_address}"
}
