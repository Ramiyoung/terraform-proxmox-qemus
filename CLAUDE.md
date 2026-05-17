# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo does

This is a **Terraform consumer/wrapper** that creates multiple Proxmox QEMU VMs using a single external module. All actual Proxmox provider logic lives in the child module at `git@github.com:Ramiyoung/terraform-proxmox-qemu.git` — this repo only defines instances and passes configuration down.

## Common commands

```bash
terraform init      # Download the external child module (required first time or after module ref changes)
terraform plan      # Preview what VMs will be created/modified/destroyed
terraform apply     # Apply changes
terraform destroy   # Remove all managed VMs
```

To target a specific VM instance (by its map key in `var.instances`):
```bash
terraform plan -target='module.vm["<instance_key>"]'
terraform apply -target='module.vm["<instance_key>"]'
```

## Architecture

`main.tf` iterates over `var.instances` with `for_each`, calling the child module once per VM. Each call passes a merged configuration: per-instance values take precedence over global defaults via `coalesce()`.

```
var.instances (map)
    │
    └─ for_each → module.vm["<key>"] → git@github.com:Ramiyoung/terraform-proxmox-qemu.git
```

The `coalesce()` pattern used throughout `main.tf` means that per-instance optional fields override global variables when set:
```hcl
node_name = coalesce(each.value.node_name, var.node_name)
```

## Variable structure

**Global variables** (required unless noted):
- `node_name` — default Proxmox node to deploy on
- `clone_vm_id` — default template VM to clone
- `gateway` — default network gateway
- `ssh_public_key` — SSH public key for all VMs
- `storage_pool` (default: `"local-lvm"`), `cloudinit_storage_pool` (default: `"local"`), `network_bridge` (default: `"vmbr0"`), `vm_user` (default: `"debian"`), `dns_servers` (default: Cloudflare + Google)

**`instances` map** — each entry requires:
- `vm_id` (number, must be unique across all instances)
- `ip_address` (string, CIDR format e.g. `"192.168.1.10/24"`)
- `cpu_cores`, `memory_mb`, `disk_size_gb`

All other per-instance fields are optional (null = fall back to the global variable): `node_name`, `clone_vm_id`, `cpu_type`, `storage_pool`, `cloudinit_storage_pool`, `network_bridge`, `gateway`, `dns_servers`, `ssh_public_key`, `vm_user`, `tags`, `start_on_boot`, `vm_state`, and LVM partitioning options (`lvm_disk`, `lvm_vg_name`, `lvm_root_gb`, `lvm_home_gb`, `lvm_var_gb`, `lvm_varlog_gb`, `lvm_varlib_gb`, `lvm_swap_gb`).

## Outputs

After apply, two outputs are available:
- `vms` — map of `{ vm_id, vm_name, ip_address }` keyed by VM name
- `ssh_commands` — ready-to-use SSH command strings (strips CIDR mask from IP)
