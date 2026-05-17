output "vms" {
  description = "Map nom → {vm_id, ip_address} pour toutes les VMs créées"
  value = {
    for key, mod in module.vm : key => {
      vm_id      = mod.vm_id
      vm_name    = mod.vm_name
      ip_address = mod.ip_address
    }
  }
}

output "ssh_commands" {
  description = "Commandes SSH prêtes à l'emploi par VM"
  value = {
    for key, mod in module.vm : key =>
      "ssh ${var.vm_user}@${split("/", mod.ip_address)[0]}"
  }
}
