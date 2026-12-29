# ============================================================================
# UAT Environment Deployment Parameters
# Non-overlapping Hub-Spoke CIDR: 10.102.0.0/16
# ============================================================================

environment      = "uat"
project_name     = "core-platform"
location_short   = "inc"
location         = "Central India"
cost_center      = "CC-INFRA-UAT-01"
data_sensitivity = "Internal"

rgs = {
  rg1 = {
    name     = "rg-core-platform-uat-inc-01"
    location = "Central India"
  }
}

vnet = {
  vnet1 = {
    name          = "vnet-spoke-uat-inc-01"
    location      = "Central India"
    rg_name       = "rg-core-platform-uat-inc-01"
    address_space = ["10.102.0.0/16"]
  }
}

subnet = {
  subnet_app = {
    name             = "snet-app-uat-01"
    rg_name          = "rg-core-platform-uat-inc-01"
    vnet_name        = "vnet-spoke-uat-inc-01"
    address_prefixes = ["10.102.10.0/24"]
  }
  subnet_db = {
    name             = "snet-db-uat-01"
    rg_name          = "rg-core-platform-uat-inc-01"
    vnet_name        = "vnet-spoke-uat-inc-01"
    address_prefixes = ["10.102.20.0/24"]
  }
}

pip = {
  pip1 = {
    name              = "pip-natgw-uat-inc-01"
    rg_name           = "rg-core-platform-uat-inc-01"
    location          = "Central India"
    allocation_method = "Static"
    sku               = "Standard"
  }
}

nsgs = {
  nsg_app = {
    name       = "nsg-app-uat-inc-01"
    location   = "Central India"
    rg_name    = "rg-core-platform-uat-inc-01"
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
        destination_address_prefix = "10.102.10.0/24"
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
    name                          = "rt-spoke-uat-inc-01"
    location                      = "Central India"
    rg_name                       = "rg-core-platform-uat-inc-01"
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
    name                          = "vm-uat-app-01"
    rg_name                       = "rg-core-platform-uat-inc-01"
    location                      = "Central India"
    zone                          = "1"
    size                          = "Standard_D4s_v5"
    admin_username                = "azureadmin"
    subnet_name                   = "snet-app-uat-01"
    vnet_name                     = "vnet-spoke-uat-inc-01"
    pip_name                      = null
    enable_accelerated_networking = true
  }
}
