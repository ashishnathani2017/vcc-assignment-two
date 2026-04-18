output "load_balancer_ip" {
  description = "Public IP address of the HTTP load balancer."
  value       = google_compute_global_forwarding_rule.web.ip_address
}

output "managed_instance_group" {
  description = "Managed instance group name."
  value       = google_compute_instance_group_manager.web.name
}

output "autoscaler_name" {
  description = "Autoscaler name."
  value       = google_compute_autoscaler.web.name
}

output "vm_service_account" {
  description = "Service account used by VM instances."
  value       = google_service_account.vm.email
}
