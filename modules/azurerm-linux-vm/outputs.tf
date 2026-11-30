# ==============================================================================
# MODULE: AZURERM LINUX VIRTUAL MACHINE - OUTPUTS
# ==============================================================================

output "vm_id" {
  description = "Resource ID of the Linux Virtual Machine."
  value       = azurerm_linux_virtual_machine.this.id
}

output "private_ip_address" {
  description = "Private IP address assigned to the VM NIC."
  value       = azurerm_network_interface.this.private_ip_address
}

output "principal_id" {
  description = "System-Assigned Managed Identity Principal ID."
  value       = azurerm_linux_virtual_machine.this.identity[0].principal_id
}
