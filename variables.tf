variable "instances" {
  description = <<-EOT
    Map des VMs à créer. La clé devient le vm_name dans Proxmox.

    Champs obligatoires :
      vm_id        — VMID Proxmox unique (number)
      ip_address   — IP statique avec masque CIDR, ex: "192.168.1.10/24"
      cpu_cores    — Nombre de vCPU (number)
      memory_mb    — RAM en MiB (number)
      disk_size_gb — Taille totale du disque en GiB (number)

    Tous les autres champs sont optionnels.
    Si absent, la valeur globale du module (var.X) est utilisée.
  EOT

  type = map(object({
    # ── Obligatoires ──────────────────────────────────────────────────────────
    vm_id        = number
    ip_address   = string
    cpu_cores    = number
    memory_mb    = number
    disk_size_gb = number

    # ── Optionnels — null = utiliser la valeur globale ────────────────────────
    vm_description         = optional(string, "")
    node_name              = optional(string, null)
    clone_vm_id            = optional(number, null)
    cpu_type               = optional(string, "host")
    tags                   = optional(list(string), [])
    start_on_boot          = optional(bool, true)
    vm_state               = optional(string, "running")
    storage_pool           = optional(string, null)
    cloudinit_storage_pool = optional(string, null)
    network_bridge         = optional(string, null)
    gateway                = optional(string, null)
    dns_servers            = optional(list(string), null)
    ssh_public_key         = optional(string, null)
    vm_user                = optional(string, null)
    lvm_disk               = optional(string, "/dev/sda")
    lvm_vg_name            = optional(string, "system")
    lvm_root_gb            = optional(number, 8)
    lvm_home_gb            = optional(number, 4)
    lvm_var_gb             = optional(number, 4)
    lvm_varlog_gb          = optional(number, 2)
    lvm_varlib_gb          = optional(number, 6)
    lvm_swap_gb            = optional(number, 2)
  }))

  validation {
    condition     = length(distinct([for k, v in var.instances : v.vm_id])) == length(var.instances)
    error_message = "Chaque instance doit avoir un vm_id unique."
  }

  validation {
    condition     = alltrue([for k, v in var.instances : can(regex("^[0-9.]+/[0-9]+$", v.ip_address))])
    error_message = "ip_address doit être au format CIDR, ex: \"192.168.1.10/24\"."
  }
}

# ── Valeurs globales (fallback quand non surchargées par instance) ─────────────

variable "node_name" {
  description = "Nœud Proxmox par défaut"
  type        = string
}

variable "clone_vm_id" {
  description = "VMID du template à cloner par défaut"
  type        = number
}

variable "storage_pool" {
  type    = string
  default = "local-lvm"
}

variable "cloudinit_storage_pool" {
  type    = string
  default = "local"
}

variable "network_bridge" {
  type    = string
  default = "vmbr0"
}

variable "gateway" {
  type = string
}

variable "dns_servers" {
  type    = list(string)
  default = ["1.1.1.1", "8.8.8.8"]
}

variable "ssh_public_key" {
  type = string
}

variable "vm_user" {
  type    = string
  default = "debian"
}
