variable "subscription_id" {
  description = "Azure subscription ID (az account show --query id -o tsv)"
  type        = string
}

variable "location" {
  description = "Azure region to deploy into"
  type        = string
  default     = "southafricanorth"
}

variable "project" {
  description = "Short name used in every resource name"
  type        = string
  default     = "cloudlab"
}

variable "my_ip_cidr" {
  description = "Your public IP in CIDR form, e.g. 102.89.10.20/32. Only this IP can SSH in."
  type        = string
}

variable "admin_username" {
  description = "Linux admin user on the VM"
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key_path" {
  description = "Path to your SSH public key"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

variable "vm_size" {
  description = "VM size. Standard_B1s is in the Azure free services list."
  type        = string
  default     = "Standard_B1s"
}

variable "shutdown_time" {
  description = "Daily auto-shutdown time (HHMM, 24h) to save credit"
  type        = string
  default     = "2300"
}
