output "load_balancer_ip" {
  description = "Public IP address of the restaurant-service HTTP load balancer."
  value       = google_compute_global_forwarding_rule.web.ip_address
}

output "managed_instance_group" {
  description = "Managed instance group name for restaurant-service."
  value       = google_compute_instance_group_manager.restaurant.name
}

output "autoscaler_name" {
  description = "Autoscaler name for restaurant-service."
  value       = google_compute_autoscaler.web.name
}

output "vm_service_account" {
  description = "Service account used by restaurant-service and order-service VMs."
  value       = google_service_account.vm.email
}

output "order_service_internal_ip" {
  description = "Internal IP of the private order-service VM."
  value       = google_compute_address.order_internal.address
}
