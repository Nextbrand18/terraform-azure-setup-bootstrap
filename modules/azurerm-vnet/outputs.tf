# ==============================================================================
# MODULE: AZURERM VIRTUAL NETWORK (VNET) - OUTPUTS
# ==============================================================================

output "vnet_id" {
  description = "Resource ID of the Virtual Network."
  value       = azurerm_virtual_network.this.id
}

output "vnet_name" {
  description = "Name of the Virtual Network."
  value       = azurerm_virtual_network.this.name
}

output "subnet_ids" {
  description = "Map of subnet names to their Azure Resource IDs."
  value       = { for k, s in azurerm_subnet.this : k => s.id }
}
