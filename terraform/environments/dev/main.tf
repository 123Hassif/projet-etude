# ============================================================
# ENVIRONNEMENT: dev
# ============================================================

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.100"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-terraform-state"
    storage_account_name = "staterraformstate1"
    container_name       = "tfstate"
    key                  = "dev/vm-stack.tfstate"
  }
}

provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
    virtual_machine {
      delete_os_disk_on_deletion     = true
      graceful_shutdown              = false
      skip_shutdown_and_force_delete = false
    }
  }
}

module "vm_stack" {
  source = "../../modules/vm-stack"

  project_name = "devsecops"
  environment  = "dev"
  location     = "SwitzerlandNorth"

  tags = {
    owner = "equipe-devops"
  }

  # Réseau
  vnet_address_space    = ["10.0.0.0/16"]
  subnet_address_prefix = "10.0.1.0/24"

  # SSH ouvert depuis GitHub Actions (IPs dynamiques)
  allowed_ssh_cidrs = ["0.0.0.0/0"]

  nsg_inbound_rules = [
    {
      name                       = "AllowHTTP"
      priority                   = 200
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "80"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
      access                     = "Allow"
    },
    {
      name                       = "AllowHTTPS"
      priority                   = 210
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "443"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
      access                     = "Allow"
    },
    {
      name                       = "AllowK3sAPI"
      priority                   = 220
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "6443"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
      access                     = "Allow"
    },
    {
      name                       = "AllowNodePorts"
      priority                   = 230
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "30000-32767"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
      access                     = "Allow"
    },
    {
      name                       = "AllowPrometheus"
      priority                   = 240
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "9090"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
      access                     = "Allow"
    },
    {
      name                       = "AllowGrafana"
      priority                   = 250
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "3000"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
      access                     = "Allow"
    }
  ]

  # VM — 1 machine Ubuntu 22.04 LTS
  vm_count       = var.vm_count
  vm_size        = var.vm_size
  os_type        = "linux"
  admin_username = "azureadmin"

  admin_ssh_public_key = var.ssh_public_key

  os_image = {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  os_disk_size_gb   = 30
  os_disk_type      = "StandardSSD_LRS"
  enable_public_ip  = true
  enable_monitoring = false
}

# ── Variables passées par la pipeline ───────────────────────
variable "ssh_public_key" {
  description = "Clé SSH publique (GitHub Secret TF_VAR_SSH_PUBLIC_KEY)"
  type        = string
  sensitive   = true
}

variable "vm_size" {
  description = "Taille de la VM Azure"
  type        = string
  default     = "Standard_B2s"
}

variable "vm_count" {
  description = "Nombre de VMs à provisionner"
  type        = number
  default     = 1
}

# ── Outputs utilisés par la pipeline ────────────────────────
output "resource_group_name" { value = module.vm_stack.resource_group_name }
output "vm_names" { value = module.vm_stack.vm_names }
output "vm_public_ips" { value = module.vm_stack.vm_public_ips }
output "vm_private_ips" { value = module.vm_stack.vm_private_ips }
