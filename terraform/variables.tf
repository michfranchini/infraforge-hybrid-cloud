

variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
  sensitive   = true
}

variable "location" {
  description = "Azure deployment region"
  type        = string
  default     = "swedencentral"
}

variable "project_name" {
  description = "Infrastructure project name"
  type        = string
  default     = "infraforge"
}

variable "vm_size" {
  description = "Azure virtual machine size"
  type        = string
  default     = "Standard_B2ls_v2"
}

variable "admin_username" {
  description = "Linux VM administrator"
  type        = string
  default     = "azureadmin"
}

variable "ssh_public_key_path" {
  description = "Path to the SSH public key"
  type        = string
  default     = "~/.ssh/infraforge_azure.pub"
}

variable "allowed_ssh_cidr" {
  description = "Trusted public IP range for SSH access"
  type        = string
}

variable "availability_zone" {
  description = "Azure availability zone"
  type        = string
  default     = "2"
}
