# VM module (lab scaffold)

Purpose

This module is a small, intentionally minimal scaffold for creating one or more Azure VMs used in the lab. It contains commented example resources (network interface + Linux VM) so you can enable them quickly for testing. It's not production-ready — treat it as a starting point.

Inputs (declared in `main.tf`)

- `resource_group_name` (string) — resource group to create VM resources into
- `location` (string) — Azure region (for example `eastus`)
- `vm_admin_user` (string) — username for the admin account created on the VM
- `ssh_public_key_path` (string) — path to an SSH public key file to install for the admin user
`ssh_public_key_path` (string) — path to an SSH public key file to install for the admin user
`vm_size` (string) — VM size to use, default `Standard_D2s_v3` (override if you need larger/smaller VMs)

Note: the example VM resource in `main.tf` references `var.vm_subnet_id` for the NIC. The `vm_subnet_id` variable is not declared in this scaffold to avoid accidental resource creation; if you want to enable the example VM, add a `variable "vm_subnet_id" { type = string }` to `variables.tf` and pass the subnet id from your network module (for example `module.network.vm_subnet_id`).

Quick example (how to use this module from root code)

```terraform
module "lab_vm" {
  source = "./modules/vm"

  resource_group_name  = var.resource_group_name
  location             = var.location
  vm_admin_user        = "azureuser"
  ssh_public_key_path  = "~/.ssh/id_rsa.pub"
  # vm_subnet_id       = module.network.vm_subnet_id  # enable if you uncomment the VM resources
}
```

Per-line notes and tips

- `resource_group_name` / `location`: point these to the same RG/location used by the rest of your lab resources to keep networking and policies consistent.
- `ssh_public_key_path`: create a keypair first on your machine (`ssh-keygen -t rsa -b 4096 -f ~/.ssh/lab_key`) and pass the public key path. The file is read with Terraform's `file()` function in the commented example.
- `vm_subnet_id`: when you enable the NIC/VM resources you must provide a subnet id that exists and is delegated/authorized for VMs. For AKS/VM coexistence, separate subnets and NSGs are recommended.
- The example VM uses `azurerm_linux_virtual_machine` and `azurerm_network_interface`. If you prefer Windows VMs use `azurerm_windows_virtual_machine` and provide an admin password (remember to secure it via Key Vault or variables files).

Edge cases and safety

- The VM block is commented by default to avoid accidental charges. Only uncomment resources after reviewing and supplying required inputs (subnet id, SSH key or admin password).
- Consider using `count` or `for_each` to create multiple VMs from this module; add variables to control instance count and names.
- Add managed identity, extensions, and bootstrapping scripts (`custom_data`) if you need to join them to configuration management systems.

Outputs

- This scaffold currently provides a placeholder output. Add outputs you need (for example `private_ip`, `nic_id`, `vm_id`) after you enable the resources.
This scaffold exposes outputs `vm_ids` and `nic_ids` when `vm_count` &gt; 0. Each is a list of created resource ids.

Where to go next

- If you want, I can:
  - Add an example `variables.tf` and `outputs.tf` for the VM module (with `vm_subnet_id` declared) and a minimal `example.tf` that demonstrates creating one VM.
  - Provide a Terratest skeleton to smoke-test an instance after creation.
