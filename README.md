# terraform-proxmox-qemus

Déploiement de plusieurs VMs QEMU sur Proxmox via Terraform.

Ce dépôt est un **wrapper de configuration** : il itère sur une map d'instances et délègue la création de chaque VM au module [`terraform-proxmox-qemu`](https://github.com/Ramiyoung/terraform-proxmox-qemu).

## Prérequis

- Terraform ≥ 1.3 (support des `optional()` dans les types)
- Accès SSH au dépôt du module enfant (`git@github.com:Ramiyoung/terraform-proxmox-qemu.git`)
- Un template VM Proxmox (Cloud-Init) prêt à être cloné

## Utilisation

```bash
terraform init
terraform plan -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars
```

Pour cibler une seule VM (par sa clé dans `instances`) :

```bash
terraform apply -target='module.vm["ma-vm"]'
```

## Configuration

Créez un fichier `terraform.tfvars` en vous basant sur la structure suivante.

### Variables globales (fallback pour toutes les VMs)

| Variable | Requis | Défaut | Description |
|---|---|---|---|
| `node_name` | oui | — | Nœud Proxmox cible |
| `clone_vm_id` | oui | — | VMID du template à cloner |
| `gateway` | oui | — | Passerelle réseau par défaut |
| `ssh_public_key` | oui | — | Clé SSH publique injectée via Cloud-Init |
| `storage_pool` | non | `local-lvm` | Pool de stockage du disque principal |
| `cloudinit_storage_pool` | non | `local` | Pool pour le disque Cloud-Init |
| `network_bridge` | non | `vmbr0` | Bridge réseau |
| `dns_servers` | non | `["1.1.1.1", "8.8.8.8"]` | Serveurs DNS |
| `vm_user` | non | `debian` | Utilisateur créé par Cloud-Init |

### Variable `instances`

La clé de la map devient le `vm_name` dans Proxmox.

**Champs obligatoires par instance :**

| Champ | Type | Description |
|---|---|---|
| `vm_id` | number | VMID Proxmox unique |
| `ip_address` | string | IP statique en CIDR, ex: `"192.168.1.10/24"` |
| `cpu_cores` | number | Nombre de vCPU |
| `memory_mb` | number | RAM en MiB |
| `disk_size_gb` | number | Taille du disque en GiB |

**Champs optionnels (surchargent la valeur globale si renseignés) :**

`node_name`, `clone_vm_id`, `cpu_type` (défaut: `host`), `storage_pool`, `cloudinit_storage_pool`, `network_bridge`, `gateway`, `dns_servers`, `ssh_public_key`, `vm_user`, `tags`, `start_on_boot` (défaut: `true`), `vm_state` (défaut: `running`), `vm_description`

**Champs LVM optionnels** (partitionnement du disque via LVM) :

| Champ | Défaut |
|---|---|
| `lvm_disk` | `/dev/sda` |
| `lvm_vg_name` | `system` |
| `lvm_root_gb` | `8` |
| `lvm_home_gb` | `4` |
| `lvm_var_gb` | `4` |
| `lvm_varlog_gb` | `2` |
| `lvm_varlib_gb` | `6` |
| `lvm_swap_gb` | `2` |

### Exemple `terraform.tfvars`

```hcl
node_name      = "pve01"
clone_vm_id    = 9000
gateway        = "192.168.1.1"
ssh_public_key = "ssh-ed25519 AAAA... user@host"

instances = {
  "web-01" = {
    vm_id        = 101
    ip_address   = "192.168.1.101/24"
    cpu_cores    = 2
    memory_mb    = 2048
    disk_size_gb = 20
    tags         = ["web", "prod"]
  }

  "db-01" = {
    vm_id        = 102
    ip_address   = "192.168.1.102/24"
    cpu_cores    = 4
    memory_mb    = 8192
    disk_size_gb = 50
    # Surcharge locale : stockage différent pour cette VM
    storage_pool = "ceph-pool"
    lvm_var_gb   = 20
    lvm_varlib_gb = 15
  }
}
```

## Outputs

| Output | Description |
|---|---|
| `vms` | Map `nom → { vm_id, vm_name, ip_address }` |
| `ssh_commands` | Commandes SSH prêtes à l'emploi par VM |

```bash
terraform output ssh_commands
# web-01 = "ssh debian@192.168.1.101"
# db-01  = "ssh debian@192.168.1.102"
```
