locals {
  vm_service_account_name = "assignment2-vm-sa"
  operator_roles = toset([
    "roles/compute.viewer",
    "roles/compute.osLogin",
    "roles/iap.tunnelResourceAccessor"
  ])
}

resource "google_compute_network" "vpc" {
  name                    = var.network_name
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "subnet" {
  name          = var.subnetwork_name
  ip_cidr_range = var.subnet_cidr
  region        = var.region
  network       = google_compute_network.vpc.id
}

resource "google_compute_router" "router" {
  name    = "assignment2-router"
  region  = var.region
  network = google_compute_network.vpc.id
}

resource "google_compute_router_nat" "nat" {
  name                               = "assignment2-nat"
  router                             = google_compute_router.router.name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  subnetwork {
    name                    = google_compute_subnetwork.subnet.id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }
}

resource "google_compute_project_metadata_item" "oslogin" {
  key   = "enable-oslogin"
  value = "TRUE"
}

resource "google_service_account" "vm" {
  account_id   = local.vm_service_account_name
  display_name = "Assignment 2 VM service account"
}

resource "google_project_iam_member" "vm_logging" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.vm.email}"
}

resource "google_project_iam_member" "vm_monitoring" {
  project = var.project_id
  role    = "roles/monitoring.metricWriter"
  member  = "serviceAccount:${google_service_account.vm.email}"
}

resource "google_project_iam_member" "operator_access" {
  for_each = var.operator_principal == "" ? toset([]) : local.operator_roles
  project  = var.project_id
  role     = each.value
  member   = var.operator_principal
}

resource "google_compute_firewall" "allow_lb_and_health_checks" {
  name    = "assignment2-allow-lb-healthcheck"
  network = google_compute_network.vpc.name

  allow {
    protocol = "tcp"
    ports    = [var.restaurant_service_port]
  }

  source_ranges = [
    "130.211.0.0/22",
    "35.191.0.0/16"
  ]

  target_tags = var.restaurant_instance_tags
}

resource "google_compute_firewall" "allow_iap_ssh" {
  name    = "assignment2-allow-iap-ssh"
  network = google_compute_network.vpc.name

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = ["35.235.240.0/20"]
  target_tags   = concat(var.restaurant_instance_tags, var.order_instance_tags)
}

resource "google_compute_firewall" "allow_restaurant_to_order" {
  name    = "assignment2-allow-restaurant-to-order"
  network = google_compute_network.vpc.name

  allow {
    protocol = "tcp"
    ports    = [var.order_service_port]
  }

  source_tags = var.restaurant_instance_tags
  target_tags = var.order_instance_tags
}

resource "google_compute_address" "order_internal" {
  name         = "assignment2-order-internal-ip"
  region       = var.region
  address_type = "INTERNAL"
  subnetwork   = google_compute_subnetwork.subnet.id
  address      = var.order_internal_ip
}

resource "google_compute_health_check" "restaurant" {
  name = "assignment2-restaurant-health-check"

  http_health_check {
    port         = var.restaurant_service_port
    request_path = "/actuator/health/readiness"
  }
}

resource "google_compute_instance" "order" {
  name         = "assignment2-order-vm"
  machine_type = var.order_machine_type
  zone         = var.zone
  tags         = var.order_instance_tags

  boot_disk {
    initialize_params {
      image = "projects/debian-cloud/global/images/family/debian-12"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.subnet.id
    network_ip = google_compute_address.order_internal.address
  }

  metadata_startup_script = templatefile("${path.module}/order-startup.sh.tftpl", {
    order_repo_url = var.order_repo_url
  })

  service_account {
    email  = google_service_account.vm.email
    scopes = ["https://www.googleapis.com/auth/cloud-platform"]
  }
}

resource "google_compute_instance_template" "restaurant" {
  name_prefix  = "assignment2-restaurant-template-"
  machine_type = var.restaurant_machine_type
  tags         = var.restaurant_instance_tags

  disk {
    source_image = "projects/debian-cloud/global/images/family/debian-12"
    auto_delete  = true
    boot         = true
  }

  network_interface {
    subnetwork = google_compute_subnetwork.subnet.id
  }

  metadata_startup_script = templatefile("${path.module}/restaurant-startup.sh.tftpl", {
    restaurant_repo_url    = var.restaurant_repo_url
    order_service_base_url = "http://${google_compute_address.order_internal.address}:${var.order_service_port}"
  })

  service_account {
    email  = google_service_account.vm.email
    scopes = ["https://www.googleapis.com/auth/cloud-platform"]
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "google_compute_instance_group_manager" "restaurant" {
  name               = "assignment2-restaurant-mig"
  zone               = var.zone
  base_instance_name = "assignment2-restaurant"

  version {
    instance_template = google_compute_instance_template.restaurant.id
  }

  target_size = var.min_replicas

  named_port {
    name = "http"
    port = var.restaurant_service_port
  }

  auto_healing_policies {
    health_check      = google_compute_health_check.restaurant.id
    initial_delay_sec = 240
  }
}

resource "google_compute_autoscaler" "web" {
  name   = "assignment2-autoscaler"
  zone   = var.zone
  target = google_compute_instance_group_manager.restaurant.id

  autoscaling_policy {
    max_replicas    = var.max_replicas
    min_replicas    = var.min_replicas
    cooldown_period = var.cooldown_period

    cpu_utilization {
      target = var.target_cpu_utilization
    }
  }
}

resource "google_compute_backend_service" "web" {
  name                  = "assignment2-backend-service"
  protocol              = "HTTP"
  port_name             = "http"
  load_balancing_scheme = "EXTERNAL"
  timeout_sec           = 30
  health_checks         = [google_compute_health_check.restaurant.id]

  backend {
    group = google_compute_instance_group_manager.restaurant.instance_group
  }
}

resource "google_compute_url_map" "web" {
  name            = "assignment2-url-map"
  default_service = google_compute_backend_service.web.id
}

resource "google_compute_target_http_proxy" "web" {
  name    = "assignment2-http-proxy"
  url_map = google_compute_url_map.web.id
}

resource "google_compute_global_forwarding_rule" "web" {
  name                  = "assignment2-http-forwarding-rule"
  target                = google_compute_target_http_proxy.web.id
  port_range            = "80"
  load_balancing_scheme = "EXTERNAL"
}
