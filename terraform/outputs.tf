output "resource_group_ids" {
  description = "Resource group IDs created by this environment/region state."
  value       = { for key, rg in azurerm_resource_group.this : key => rg.id }
}

output "vnet_ids" {
  value = { for key, vnet in module.vnet : key => vnet.id }
}

output "vm_private_ip_addresses" {
  value = { for key, vm in module.linux_vm : key => vm.private_ip_address }
}
