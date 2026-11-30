# ==============================================================================
# WORKLOAD ROOT MODULE - OUTPUTS
# ==============================================================================

output "resource_group_names" {
  description = "Names of provisioned workload Resource Groups."
  value       = { for k, rg in azurerm_resource_group.workload : k => rg.name }
}

output "vnet_ids" {
  description = "Resource IDs of provisioned Virtual Networks."
  value       = { for k, v in module.vnets : k => v.vnet_id }
}

output "vm_private_ips" {
  description = "Private IP addresses of provisioned Linux Virtual Machines."
  value       = { for k, vm in module.virtual_machines : k => vm.private_ip_address }
}
