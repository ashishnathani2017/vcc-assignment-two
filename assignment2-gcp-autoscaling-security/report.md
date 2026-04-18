# Assignment 2 Report: GCP Deployment of Restaurant Service and Order Service

## Objective

The goal of this assignment is to create a virtual machine solution on a public cloud platform, implement auto scaling based on workload, and secure the deployment using firewall rules and IAM.  
This solution uses the two Java Spring Boot applications developed earlier:

- `restaurant-service`
- `order-service`

The deployment is implemented on Google Cloud Platform using:

- Compute Engine
- Managed Instance Group
- Autoscaler
- Cloud Load Balancing
- VPC Firewall Rules
- IAM
- Service Accounts
- OS Login
- IAP TCP Tunneling
- Cloud NAT

## Why These Are the Correct Services

This assignment asks for VM-based deployment with auto scaling and security.  
The correct GCP pattern is:

1. use Compute Engine VMs
2. use an instance template and Managed Instance Group for the public layer
3. use a Compute Engine autoscaler based on CPU
4. secure access with IAM, OS Login, IAP, and firewall rules
5. place internal-only services on private VM instances

To use both assignment services meaningfully:

- `restaurant-service` is deployed as the public gateway-facing layer
- `order-service` is deployed as the private backend service

This separation is realistic because the restaurant service handles incoming traffic while the order service is an internal dependency.

## Step-by-Step Implementation

### 1. Create the base network and subnet

The deployment creates:

- a dedicated VPC
- a subnet in the chosen region

This isolates the assignment resources and allows explicit firewall configuration.

### 2. Create a service account for the VM layer

A dedicated VM service account is created for both service tiers.

Least-privilege roles granted:

- `roles/logging.logWriter`
- `roles/monitoring.metricWriter`

This allows application logs and metrics to reach GCP observability services without granting broader project administration.

### 3. Enable secure administration

The deployment enables:

- `OS Login`
- `IAP-based SSH access`

This removes the need for open public SSH access to the VMs.

Recommended operator roles:

- `roles/compute.viewer`
- `roles/compute.osLogin`
- `roles/iap.tunnelResourceAccessor`

### 4. Deploy the private order-service VM

The `order-service` is deployed to a private Compute Engine VM.

Its startup script:

- installs Java 17, Maven, and Git
- clones the GitHub repository for `order-service`
- builds the project with Maven
- runs the application using `systemd`

The service listens on:

- port `8082`

It is not exposed publicly.

### 5. Deploy the restaurant-service Managed Instance Group

The `restaurant-service` is deployed through:

- an instance template
- a zonal Managed Instance Group
- a CPU-based autoscaler

Its startup script:

- installs Java 17, Maven, and Git
- clones the GitHub repository for `restaurant-service`
- builds the project with Maven
- configures `ORDER_SERVICE_BASE_URL` to point to the private internal IP of `order-service`
- runs the application using `systemd`

The service listens on:

- port `8081`

### 6. Configure load balancing and health checks

An external HTTP load balancer is attached to the `restaurant-service` MIG.

The health check uses:

- port `8081`
- path `/actuator/health/readiness`

Only healthy restaurant-service instances receive traffic.

### 7. Configure auto scaling

The autoscaler is attached to the restaurant-service Managed Instance Group.

It uses:

- minimum replica count
- maximum replica count
- cooldown period
- target CPU utilization

Behavior:

- when CPU usage increases, more restaurant-service instances are created
- when CPU usage drops, extra restaurant-service instances are removed

This is the correct scaling boundary because `restaurant-service` handles the public incoming workload.

### 8. Keep the VMs private and still allow outbound access

The VMs are created without public IPs.

To allow package installation and outbound internet access, the deployment uses:

- Cloud Router
- Cloud NAT

This is a safer approach than exposing each VM directly to the internet.

### 9. Configure firewall rules

Firewall rules are configured with least privilege.

Rules applied:

- allow load balancer and health check traffic only to `restaurant-service` on port `8081`
- allow SSH only from the Google IAP IP range `35.235.240.0/20`
- allow traffic to `order-service` on port `8082` only from `restaurant-service` instances

Security result:

- public internet can only reach the load balancer
- `order-service` is private
- SSH is restricted to IAP
- direct internet access to either VM layer is blocked

## Testing the Two-Service Deployment

### Validate public access

Open the public load balancer IP in a browser and call:

- `restaurant-service` APIs

Since `restaurant-service` forwards order requests internally, successful order-related requests prove the two services are integrated.

### Validate autoscaling

To demonstrate scale-out:

1. SSH into a restaurant-service instance using IAP
2. Run CPU load:

```bash
stress-ng --cpu 2 --timeout 10m --metrics-brief
```

3. Observe:
   - CPU utilization increases
   - the Managed Instance Group adds more restaurant-service instances

To demonstrate scale-in:

1. wait for the stress command to end
2. observe CPU dropping
3. observe the autoscaler removing unneeded restaurant-service instances

## Security Measures Implemented

### IAM

Restricted access is implemented through IAM roles instead of full ownership.

The deployment also uses a dedicated VM service account instead of relying on broad default permissions.

### Firewall Rules

Firewall rules provide layered security:

- only health checks and load balancer traffic reach the public service tier
- only restaurant-service can call the private order-service backend
- only IAP can reach SSH

### Private Service Segmentation

This architecture uses service segmentation:

- `restaurant-service` is the public layer
- `order-service` is the internal layer

That is safer and more realistic than exposing both services publicly.

## Terraform Commands Used

### Initialize Terraform

```bash
terraform init
```

### Preview changes

```bash
terraform plan
```

### Apply deployment

```bash
terraform apply
```

### Destroy deployment after demo

```bash
terraform destroy
```

## Deliverables Mapping

1. Document report:
   - provided in `report.md`
2. Architecture design:
   - provided in `architecture.md` and `architecture.mmd`
3. Source code repo:
   - add your GitHub link in `submission-links.md`
4. Recorded video demo:
   - add your video link in `submission-links.md`

## Plagiarism Clause

This submission is my own original work. Any plagiarism or unauthorized copying should result in the submission being voided.
