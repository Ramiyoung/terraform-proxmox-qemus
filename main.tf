module "vm" {
  # Pointe directement sur le module racine du repo via SSH.
  # Mettre à jour ref= lors d'un bump de version (tag ou SHA court).
  source   = "git@github.com:Ramiyoung/terraform-proxmox-qemu.git?ref=main"
  for_each = var.instances

  # ── Identité ─────────────────────────────────────────────────────────────
  vm_id          = each.value.vm_id
  vm_name        = each.key
  vm_description = each.value.vm_description
  node_name      = coalesce(each.value.node_name,   var.node_name)
  clone_vm_id    = coalesce(each.value.clone_vm_id, var.clone_vm_id)

  # ── Ressources ────────────────────────────────────────────────────────────
  cpu_cores    = each.value.cpu_cores
  cpu_type     = each.value.cpu_type
  memory_mb    = each.value.memory_mb
  disk_size_gb = each.value.disk_size_gb

  # ── Stockage ──────────────────────────────────────────────────────────────
  storage_pool           = coalesce(each.value.storage_pool,           var.storage_pool)
  cloudinit_storage_pool = coalesce(each.value.cloudinit_storage_pool, var.cloudinit_storage_pool)

  # ── Réseau ────────────────────────────────────────────────────────────────
  network_bridge = coalesce(each.value.network_bridge, var.network_bridge)
  ip_address     = each.value.ip_address
  gateway        = coalesce(each.value.gateway,        var.gateway)
  dns_servers    = coalesce(each.value.dns_servers,    var.dns_servers)

  # ── Accès ─────────────────────────────────────────────────────────────────
  ssh_public_key = coalesce(each.value.ssh_public_key, var.ssh_public_key)
  vm_user        = coalesce(each.value.vm_user,        var.vm_user)

  # ── Comportement ──────────────────────────────────────────────────────────
  tags          = each.value.tags
  start_on_boot = each.value.start_on_boot
  vm_state      = each.value.vm_state

  # ── LVM ───────────────────────────────────────────────────────────────────
  lvm_disk      = each.value.lvm_disk
  lvm_vg_name   = each.value.lvm_vg_name
  lvm_root_gb   = each.value.lvm_root_gb
  lvm_home_gb   = each.value.lvm_home_gb
  lvm_var_gb    = each.value.lvm_var_gb
  lvm_varlog_gb = each.value.lvm_varlog_gb
  lvm_varlib_gb = each.value.lvm_varlib_gb
  lvm_swap_gb   = each.value.lvm_swap_gb
}
