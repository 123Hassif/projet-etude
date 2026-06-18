# ── Stack 1 ──────────────────────────────────
variable "rg_stack1_name" {
  description = "Nom du Resource Group de la stack 1"
  type        = string
  default     = "rg-stack-1vm"
}

variable "vnet_stack1_name" {
  description = "Nom du VNet de la stack 1"
  type        = string
  default     = "stack1-vnet"
}

# ── Stack 2 ──────────────────────────────────
variable "rg_stack2_name" {
  description = "Nom du Resource Group de la stack 2"
  type        = string
  default     = "rg-stack-2vm"
}

variable "vnet_stack2_name" {
  description = "Nom du VNet de la stack 2"
  type        = string
  default     = "stack2-vnet"
}
