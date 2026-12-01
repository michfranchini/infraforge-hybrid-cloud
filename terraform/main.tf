
resource "azurerm_resource_group" "main" {
  name     = "rg-${var.project_name}"
  location = var.location

  tags = {
    Project     = "InfraForge"
    Environment = "Lab"
    ManagedBy   = "Terraform"
  }
}
