# ============================================================================
# QA Environment Deployment Parameters
# Non-overlapping Hub-Spoke CIDR: 10.104.0.0/16
# ============================================================================

environment      = "qa"
project_name     = "core-platform"
location_short   = "inc"
location         = "Central India"
cost_center      = "CC-INFRA-QA-01"
data_sensitivity = "Internal"

rgs = {
  rg1 = {
    name     = "rg-core-platform-qa-inc-01"
    location = "Central India"
  }
}

vnet = {
  vnet1 = {
    name          = "vnet-spoke-qa-inc-01"
    location      = "Central India"
    rg_name       = "rg-core-platform-qa-inc-01"
    address_space = ["10.104.0.0/16"]
  }
}

subnet = {
  subnet_app = {
    name             = "snet-app-qa-01"
    rg_name          = "rg-core-platform-qa-inc-01"
    vnet_name        = "vnet-spoke-qa-inc-01"
    address_prefixes = ["10.104.10.0/24"]
  }
  subnet_db = {
    name             = "snet-db-qa-01"
    rg_name          = "rg-core-platform-qa-inc-01"
    vnet_name        = "vnet-spoke-qa-inc-01"
    address_prefixes = ["10.104.20.0/24"]
  }
}

pip = {
  pip1 = {
    name              = "pip-natgw-qa-inc-01"
    rg_name           = "rg-core-platform-qa-inc-01"
    location          = "Central India"
    allocation_method = "Static"
    sku               = "Standard"
  }
}

nsgs = {
  nsg_app = {
    name       = "nsg-app-qa-inc-01"
    location   = "Central India"
    rg_name    = "rg-core-platform-qa-inc-01"
    subnet_key = "subnet_app"
    security_rules = [
      {
        name                       = "Allow-AppGw-Inbound-HTTP-HTTPS"
        priority                   = 100
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_ranges    = ["80", "443", "8080"]
        source_address_prefix      = "10.100.0.0/16"
        destination_address_prefix = "10.104.10.0/24"
      },
      {
        name                       = "Allow-Intra-VNet"
        priority                   = 200
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "*"
        source_port_range          = "*"
        destination_port_range     = "*"
        source_address_prefix      = "VirtualNetwork"
        destination_address_prefix = "VirtualNetwork"
      },
      {
        name                       = "Allow-Azure-LoadBalancer-Probe"
        priority                   = 300
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "*"
        source_port_range          = "*"
        destination_port_range     = "*"
        source_address_prefix      = "AzureLoadBalancer"
        destination_address_prefix = "*"
      },
      {
        name                       = "Deny-All-Inbound-Internet"
        priority                   = 4096
        direction                  = "Inbound"
        access                     = "Deny"
        protocol                   = "*"
        source_port_range          = "*"
        destination_port_range     = "*"
        source_address_prefix      = "Internet"
        destination_address_prefix = "*"
      }
    ]
  }
}

route_tables = {
  rt_app = {
    name                          = "rt-spoke-qa-inc-01"
    location                      = "Central India"
    rg_name                       = "rg-core-platform-qa-inc-01"
    subnet_key                    = "subnet_app"
    bgp_route_propagation_enabled = true
    routes = [
      {
        name                   = "udr-default-to-hub-firewall"
        address_prefix         = "0.0.0.0/0"
        next_hop_type          = "VirtualAppliance"
        next_hop_in_ip_address = "10.100.1.4"
      }
    ]
  }
}

virtual_machines = {
  vm1 = {
    name                          = "vm-qa-app-01"
    rg_name                       = "rg-core-platform-qa-inc-01"
    location                      = "Central India"
    zone                          = "1"
    size                          = "Standard_D2s_v5"
    admin_username                = "azureadmin"
    subnet_name                   = "snet-app-qa-01"
    vnet_name                     = "vnet-spoke-qa-inc-01"
    pip_name                      = null
    enable_accelerated_networking = true
  }
}
