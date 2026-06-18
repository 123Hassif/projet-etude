# ============================================================
# MODULE: vm-stack — Ressources principales
# ============================================================

locals {
  prefix = "${var.project_name}-${var.environment}"

  common_tags = merge({
    project     = var.project_name
    environment = var.environment
    managed_by  = "terraform"
  }, var.tags)
}

# ── Resource Group ──────────────────────────────────────────
resource "azurerm_resource_group" "main" {
  name     = "rg-${local.prefix}"
  location = var.location
  tags     = local.common_tags
}

# ── Réseau virtuel & subnets ────────────────────────────────
resource "azurerm_virtual_network" "main" {
  name                = "vnet-${local.prefix}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  address_space       = var.vnet_address_space
  tags                = local.common_tags
}

resource "azurerm_subnet" "main" {
  name                 = "snet-${local.prefix}"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = [var.subnet_address_prefix]
}

resource "azurerm_subnet" "bastion" {
  count                = var.enable_bastion ? 1 : 0
  name                 = "AzureBastionSubnet"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = [var.bastion_address_prefix]
}

# ── Azure Bastion (optionnel) ────────────────────────────────
resource "azurerm_public_ip" "bastion" {
  count               = var.enable_bastion ? 1 : 0
  name                = "pip-bastion-${local.prefix}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.common_tags
}

resource "azurerm_bastion_host" "main" {
  count               = var.enable_bastion ? 1 : 0
  name                = "bastion-${local.prefix}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  tags                = local.common_tags

  ip_configuration {
    name                 = "configuration"
    subnet_id            = azurerm_subnet.bastion[0].id
    public_ip_address_id = azurerm_public_ip.bastion[0].id
  }
}

# ── Network Security Group ───────────────────────────────────
resource "azurerm_network_security_group" "main" {
  name                = "nsg-${local.prefix}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  tags                = local.common_tags
}

resource "azurerm_network_security_rule" "ssh" {
  count                       = var.os_type == "linux" && length(var.allowed_ssh_cidrs) > 0 ? 1 : 0
  name                        = "AllowSSHInbound"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefixes     = var.allowed_ssh_cidrs
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.main.name
  network_security_group_name = azurerm_network_security_group.main.name
}

resource "azurerm_network_security_rule" "rdp" {
  count                       = var.os_type == "windows" && length(var.allowed_ssh_cidrs) > 0 ? 1 : 0
  name                        = "AllowRDPInbound"
  priority                    = 101
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "3389"
  source_address_prefixes     = var.allowed_ssh_cidrs
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.main.name
  network_security_group_name = azurerm_network_security_group.main.name
}

resource "azurerm_network_security_rule" "additional" {
  count                       = length(var.nsg_inbound_rules)
  name                        = var.nsg_inbound_rules[count.index].name
  priority                    = var.nsg_inbound_rules[count.index].priority
  direction                   = "Inbound"
  access                      = var.nsg_inbound_rules[count.index].access
  protocol                    = var.nsg_inbound_rules[count.index].protocol
  source_port_range           = var.nsg_inbound_rules[count.index].source_port_range
  destination_port_range      = var.nsg_inbound_rules[count.index].destination_port_range
  source_address_prefix       = var.nsg_inbound_rules[count.index].source_address_prefix
  destination_address_prefix  = var.nsg_inbound_rules[count.index].destination_address_prefix
  resource_group_name         = azurerm_resource_group.main.name
  network_security_group_name = azurerm_network_security_group.main.name
}

resource "azurerm_subnet_network_security_group_association" "main" {
  subnet_id                 = azurerm_subnet.main.id
  network_security_group_id = azurerm_network_security_group.main.id
}

# ── IPs publiques des VMs (optionnel) ───────────────────────
resource "azurerm_public_ip" "vm" {
  count               = var.enable_public_ip ? var.vm_count : 0
  name                = "pip-${local.prefix}-${count.index}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  allocation_method   = "Static"
  sku                 = var.public_ip_sku
  tags                = local.common_tags
}

# ── Interfaces réseau ────────────────────────────────────────
resource "azurerm_network_interface" "vm" {
  count               = var.vm_count
  name                = "nic-${local.prefix}-${count.index}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  tags                = local.common_tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.main.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = var.enable_public_ip ? azurerm_public_ip.vm[count.index].id : null
  }
}

# ── VMs Linux ────────────────────────────────────────────────
resource "azurerm_linux_virtual_machine" "vm" {
  count               = var.os_type == "linux" ? var.vm_count : 0
  name                = "vm-${local.prefix}-${count.index}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  size                = var.vm_size
  admin_username      = var.admin_username
  tags                = local.common_tags

  network_interface_ids = [
    azurerm_network_interface.vm[count.index].id,
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.admin_ssh_public_key
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = var.os_disk_type
    disk_size_gb         = var.os_disk_size_gb
  }

  source_image_reference {
    publisher = var.os_image.publisher
    offer     = var.os_image.offer
    sku       = var.os_image.sku
    version   = var.os_image.version
  }
}

# ── Disques de données ───────────────────────────────────────
resource "azurerm_managed_disk" "data" {
  count                = length(var.data_disks) * var.vm_count
  name                 = "disk-${local.prefix}-data-${count.index}"
  location             = azurerm_resource_group.main.location
  resource_group_name  = azurerm_resource_group.main.name
  storage_account_type = var.data_disks[floor(count.index / var.vm_count)].storage_type
  create_option        = "Empty"
  disk_size_gb         = var.data_disks[floor(count.index / var.vm_count)].size_gb
  tags                 = local.common_tags
}

resource "azurerm_virtual_machine_data_disk_attachment" "linux" {
  count              = var.os_type == "linux" ? length(var.data_disks) * var.vm_count : 0
  managed_disk_id    = azurerm_managed_disk.data[count.index].id
  virtual_machine_id = azurerm_linux_virtual_machine.vm[count.index % var.vm_count].id
  lun                = var.data_disks[floor(count.index / var.vm_count)].lun
  caching            = var.data_disks[floor(count.index / var.vm_count)].caching
}

# ── Extension monitoring Azure (optionnel) ────────────────────
resource "azurerm_virtual_machine_extension" "monitor_linux" {
  count = var.os_type == "linux" && var.enable_monitoring ? var.vm_count : 0

  name                       = "AzureMonitorLinuxAgent"
  virtual_machine_id         = azurerm_linux_virtual_machine.vm[count.index].id
  publisher                  = "Microsoft.Azure.Monitor"
  type                       = "AzureMonitorLinuxAgent"
  type_handler_version       = "1.0"
  auto_upgrade_minor_version = true

  tags = local.common_tags
}
