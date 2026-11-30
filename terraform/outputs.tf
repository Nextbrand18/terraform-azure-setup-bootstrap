output "resource_group_name" { value = data.azurerm_resource_group.workload.name }
output "vnet_id" { value = module.vnet.id }
output "subnet_ids" { value = module.vnet.subnet_ids }
output "vm_id" { value = try(module.linux_vm[0].id, null) }
output "vm_private_ip" { value = try(module.linux_vm[0].private_ip_address, null) }
