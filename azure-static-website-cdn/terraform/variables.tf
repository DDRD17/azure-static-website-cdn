variable "prefix" {
  type    = string
  default = "staticsite"
}

variable "location" {
  type    = string
  default = "eastus"
}

variable "tags" {
  type = map(string)
  default = {
    Project   = "static-website-cdn"
    ManagedBy = "Terraform"
  }
}
