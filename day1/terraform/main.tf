# Day 1 · Part B: ShopLab Foundation (เขียนเองทีละขั้นตามคู่มือ)
# ชื่อทุกตัวขึ้นต้นด้วย shop-<student_id>-day1 เช่น vnet-shop-user07-day1

# TODO B.1 locals: name = "shop-${var.student_id}-day1" และ cidr = "10.<student_num>.0.0/16"

# TODO B.1 data "azurerm_resource_group" "student" อ่าน RG ของเรา (var.resource_group_name)

# TODO B.2 resource "azurerm_virtual_network" "shop"   ชื่อ vnet-<name>
# TODO B.2 resource "azurerm_subnet" "public"          ชื่อ snet-public, prefix = cidrsubnet(cidr, 8, 1)

# TODO B.3 resource "azurerm_network_security_group" "web"  ชื่อ nsg-<name>-web, rule allow-http port 80

# TODO B.4 ต่อเครื่อง (for_each = toset(var.web_names)):
#   azurerm_public_ip "web", azurerm_network_interface "web",
#   azurerm_network_interface_security_group_association "web"

# TODO B.5 resource "azurerm_linux_virtual_machine" "web" (for_each) + custom_data จาก templatefile()

# TODO B.6 resource "azurerm_dev_test_global_vm_shutdown_schedule" "web" (for_each) ปิด 1800 เวลาไทย

terraform {
  required_version = ">= 1.10"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}
provider "azurerm" {
  # subscription_id = "..."   # ไม่ใส่: อ่านจาก ARM_SUBSCRIPTION_ID
  resource_provider_registrations = "none" # ไม่ให้ provider ไป register RP เอง (ผู้เรียนไม่มีสิทธิ์)
  storage_use_azuread             = true   # เข้า Storage ด้วย Entra ID แทน access key

  features {
    resource_group {
      prevent_deletion_if_contains_resources = true  # ไม่ลบ RG ถ้ายังมี resource ที่ Terraform ไม่รู้จัก
    }
    virtual_machine {
      delete_os_disk_on_deletion     = true   # ลบ VM แล้วลบ OS disk ด้วย (ไม่ทิ้ง disk ค้าง)
      skip_shutdown_and_force_delete = false  # shutdown ก่อนลบ
    }
   
  }
}
resource "azurerm_resource_group" "app" {
  name     = "rg-shop-dev"
  location = "eastus"
  tags = {
    Environment = "dev"
    ManagedBy   = "terraform"
  }
}
resource "azurerm_linux_virtual_machine" "vm" {
  name = "vm-shop-dev"
  resource_group_name = azurerm_resource_group.app.name
  location = azurerm_resource_group.app.location
  size = "Standard_B1s"
  admin_username = "azureuser"
  network_interface_ids = [azurerm_network_interface.vm_nic.id]

  os_disk {
    caching = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }
}