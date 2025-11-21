variable "network_name" {
  description = "Name of the VPC network"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
}

variable "subnets" {
  description = "Map of subnets to create"
  type = map(object({
    name                 = string
    ip_cidr_range        = string
    pods_cidr_range      = string
    services_cidr_range  = string
  }))
}
