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
  description = "GCP zone for the managed instance group and order VM."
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

variable "restaurant_machine_type" {
  description = "Machine type for restaurant-service instances."
  type        = string
  default     = "e2-medium"
}

variable "order_machine_type" {
  description = "Machine type for the order-service instance."
  type        = string
  default     = "e2-medium"
}

variable "restaurant_service_port" {
  description = "Port exposed by the restaurant service."
  type        = number
  default     = 8081
}

variable "order_service_port" {
  description = "Port exposed by the order service."
  type        = number
  default     = 8082
}

variable "min_replicas" {
  description = "Minimum number of restaurant-service instances in the MIG."
  type        = number
  default     = 1
}

variable "max_replicas" {
  description = "Maximum number of restaurant-service instances in the MIG."
  type        = number
  default     = 4
}

variable "target_cpu_utilization" {
  description = "Target CPU utilization for restaurant-service autoscaling."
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

variable "restaurant_instance_tags" {
  description = "Network tags applied to restaurant-service instances."
  type        = list(string)
  default     = ["assignment2-restaurant", "assignment2-ssh"]
}

variable "order_instance_tags" {
  description = "Network tags applied to the order-service instance."
  type        = list(string)
  default     = ["assignment2-order", "assignment2-ssh"]
}

variable "order_internal_ip" {
  description = "Reserved internal IP for the order-service VM."
  type        = string
  default     = "10.10.0.10"
}

variable "restaurant_repo_url" {
  description = "Git repository URL for restaurant-service."
  type        = string
  default     = "https://github.com/ashishnathani2017/vcc-assignment-restaurant-service.git"
}

variable "order_repo_url" {
  description = "Git repository URL for order-service."
  type        = string
  default     = "https://github.com/ashishnathani2017/vcc-assignment-order-service.git"
}
