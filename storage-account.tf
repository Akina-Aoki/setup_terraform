# ============================================================
# 1. AZURE STORAGE ACCOUNT
# ============================================================

# "azurerm_storage_account" is the Azure resource type.
# "my_storage" is Terraform's internal name for this resource.
# Terraform uses it to reference the storage account elsewhere.
resource "azurerm_storage_account" "my_storage" {

  # Creates the Azure storage account's actual name.
  # Azure storage account names must be globally unique.
  # The random suffix helps prevent the name from already being taken.
  name = "mystorage${random_string.suffix.result}"

  # Uses Microsoft's Standard performance tier.
  # Standard storage is suitable for most general-purpose workloads.
  account_tier = "Standard"

  # Uses the Azure region stored in the "location" variable.
  # The value is normally defined in variables.tf or terraform.tfvars.
  location = var.location

  # Places this storage account inside the resource group
  # represented by "storage_rg".
  resource_group_name = azurerm_resource_group.storage_rg.name

  # LRS means Locally Redundant Storage.
  # Azure keeps multiple copies of the data within one Azure location.
  account_replication_type = "LRS"

  # Adds metadata to help identify and organize the Azure resource.
  tags = {
    environment = "staging"
  }
}


# ============================================================
# 2. PRIVATE STORAGE CONTAINER
# ============================================================

# Creates a container inside the storage account.
# A container works like a top-level folder for storing blobs/files.
resource "azurerm_storage_container" "csv_container" {

  # The container's name as it will appear in Azure.
  name = "youtube-analytics-csv"

  # Connects the container to the storage account created above.
  # This reference also tells Terraform to create the storage
  # account before creating the container.
  storage_account_name = azurerm_storage_account.my_storage.name

  # Prevents anonymous public access to the container and its files.
  container_access_type = "private"
}


# ============================================================
# 3. UPLOAD ALL CSV FILES
# ============================================================

# Creates one Azure blob for every CSV file inside the local "data" folder.
resource "azurerm_storage_blob" "upload_csv" {

  # Searches the local "data" folder for files ending in .csv.
  #
  # Example:
  # data/sales.csv
  # data/customers.csv
  #
  # Terraform will create one blob resource for each matching file.
  for_each = fileset("data", "*.csv")

  # "each.value" represents the current CSV filename in the loop.
  # For example: "sales.csv"
  name = each.value

  # Specifies which Azure storage account will hold the file.
  storage_account_name = azurerm_storage_account.my_storage.name

  # Specifies which container inside the storage account will hold the file.
  storage_container_name = azurerm_storage_container.csv_container.name

  # Block blobs are commonly used for ordinary files such as CSV,
  # JSON, images and documents.
  type = "Block"

  # Provides the local path of the CSV file Terraform should upload.
  # For example: data/sales.csv
  source = "data/${each.value}"
}


# ============================================================
# ALTERNATIVE: UPLOAD ONLY ONE SPECIFIC CSV FILE
# ============================================================

# Everything below is commented out, so Terraform ignores it.
#
# This alternative uploads only "Totalt.csv" instead of automatically
# uploading every CSV file in the data folder.
#
# Do not enable this block while the active "upload_csv" block above
# uses the same Terraform resource name. Disable the active block first.

# resource "azurerm_storage_blob" "upload_csv" {
#   name                   = "Totalt.csv"
#   storage_account_name   = azurerm_storage_account.my_storage.name
#   storage_container_name = azurerm_storage_container.csv_container.name
#   type                   = "Block"
#   source                 = "data/Totalt.csv"
# }