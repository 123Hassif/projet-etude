# ============================================================
# MODULE: vm-stack — Variables
# ============================================================

variable "project_name" {
  description = "Nom du projet"
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9-]{3,20}$", var.project_name))
    error_message = "project_name doit contenir uniquement des lettres minuscules, chiffres et tirets (3-20 caractères)."
  }
}

variable "environment" {
  description = "Environnement (dev, staging, prod)"
  type        = string
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment doit être 'dev', 'staging' ou 'prod'."
  }
}

variable "location" {
  type    = string
  default = "SwitzerlandNorth"
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "vnet_address_space" {
  type    = list(string)
  default = ["10.0.0.0/16"]
}

variable "subnet_address_prefix" {
  type    = string
  default = "10.0.1.0/24"
}

variable "enable_bastion" {
  type    = bool
  default = false
}

variable "bastion_address_prefix" {
  type    = string
  default = "10.0.2.0/24"
}

variable "allowed_ssh_cidrs" {
  type    = list(string)
  default = []
}

variable "nsg_inbound_rules" {
  type = list(object({
    name                       = string
    priority                   = number
    protocol                   = string
    source_port_range          = string
    destination_port_range     = string
    source_address_prefix      = string
    destination_address_prefix = string
    access                     = string
  }))
  default = []
}

variable "vm_count" {
  type    = number
  default = 1
}

variable "vm_size" {
  type    = string
  default = "Standard_B2s"
}

variable "os_type" {
  type    = string
  default = "linux"
  validation {
    condition     = contains(["linux", "windows"], var.os_type)
    error_message = "os_type doit être 'linux' ou 'windows'."
  }
}

variable "admin_username" {
  type    = string
  default = "azureadmin"
}

variable "admin_ssh_public_key" {
  type    = string
  default = ""
}

variable "admin_password" {
  type      = string
  default   = null
  sensitive = true
}

variable "os_image" {
  type = object({
    publisher = string
    offer     = string
    sku       = string
    version   = string
  })
  default = {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }
}

variable "os_disk_size_gb" {
  type    = number
  default = 30
}

variable "os_disk_type" {
  type    = string
  default = "StandardSSD_LRS"
}

variable "data_disks" {
  type = list(object({
    name         = string
    size_gb      = number
    storage_type = string
    lun          = number
    caching      = string
  }))
  default = []
}

variable "enable_public_ip" {
  type    = bool
  default = false
}

variable "public_ip_sku" {
  type    = string
  default = "Standard"
}

variable "custom_script" {
  type    = string
  default = ""
}

variable "enable_monitoring" {
  type    = bool
  default = false
}

variable "log_analytics_workspace_id" {
  type    = string
  default = ""
}
