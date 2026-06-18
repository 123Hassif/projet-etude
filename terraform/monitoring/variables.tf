variable "resource_group_name" {
  description = "Nom du Resource Group"
  type        = string
  default     = "rg-stack-2vm"
}

variable "location" {
  description = "Région Azure"
  type        = string
  default     = "westeurope"
}

variable "prefix" {
  description = "Préfixe pour nommer les ressources"
  type        = string
  default     = "stack2"
}

variable "admin_username" {
  description = "Nom d'utilisateur administrateur"
  type        = string
  default     = "azureuser"
}

variable "admin_password" {
  description = "Mot de passe administrateur"
  type        = string
  sensitive   = true
}

variable "vm_size" {
  description = "Taille de la VM Azure"
  type        = string
  default     = "Standard_B2s"
}

variable "tags" {
  description = "Tags appliqués aux ressources"
  type        = map(string)
  default = {
    environment = "dev"
    managed_by  = "terraform"
    stack       = "2vm"
  }
}
