variable "project_id" {
  description = "GCP project ID."
  type        = string
}

variable "region" {
  description = "GCP region for networking resources."
  type        = string
  default     = "asia-south1"
}

variable "zone" {
  description = "GCP zone for the managed instance group."
  type        = string
  default     = "asia-south1-a"
}

variable "network_name" {
  description = "VPC network name."
  type        = string
  default     = "assignment2-vpc"
}

variable "subnetwork_name" {
  description = "Subnet name."
  type        = string
  default     = "assignment2-subnet"
}

variable "subnet_cidr" {
  description = "Subnet CIDR range."
  type        = string
  default     = "10.10.0.0/24"
}

variable "machine_type" {
  description = "Machine type for VM instances."
  type        = string
  default     = "e2-medium"
}

variable "app_port" {
  description = "Application port exposed by the VM."
  type        = number
  default     = 80
}

variable "min_replicas" {
  description = "Minimum number of instances in the MIG."
  type        = number
  default     = 1
}

variable "max_replicas" {
  description = "Maximum number of instances in the MIG."
  type        = number
  default     = 4
}

variable "target_cpu_utilization" {
  description = "Target CPU utilization for autoscaling."
  type        = number
  default     = 0.60
}

variable "cooldown_period" {
  description = "Autoscaler cooldown in seconds."
  type        = number
  default     = 60
}

variable "operator_principal" {
  description = "Principal granted restricted access, for example user:student@example.com."
  type        = string
  default     = ""
}

variable "instance_tags" {
  description = "Network tags applied to VM instances."
  type        = list(string)
  default     = ["assignment2-web", "assignment2-ssh"]
}
