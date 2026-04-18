# Assignment 2 Report: GCP VM Auto Scaling and Security

## Objective

The goal of this assignment is to create a virtual machine solution on a public cloud platform, implement auto scaling based on workload, and secure the deployment using firewall rules and IAM.  
This solution uses Google Cloud Platform and the following core services:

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

Using a single standalone VM would not satisfy true auto scaling. In GCP, the correct pattern is:

1. Create an `instance template`
2. Attach it to a `Managed Instance Group`
3. Apply a `Compute Engine autoscaler`
4. Route traffic using a load balancer
5. Secure access through IAM, firewall rules, OS Login, and IAP

This pattern is production-aligned and directly supports CPU-based scale-out and scale-in.

## Step-by-Step Implementation

### 1. Create the base network and subnet

The deployment first creates:

- a dedicated VPC
- a subnet in the selected region

This isolates the assignment environment from default networking and allows explicit firewall management.

### 2. Create a service account for VM instances

A dedicated VM service account is created for the instances in the Managed Instance Group.

Least-privilege roles assigned:

- `roles/logging.logWriter`
- `roles/monitoring.metricWriter`

This allows instances to send logs and metrics without granting unnecessary admin access.

### 3. Enable secure VM administration

To avoid opening SSH to the public internet, the deployment enables:

- `OS Login`
- `IAP-based SSH access`

Restricted user access is configured through IAM roles such as:

- `roles/compute.viewer`
- `roles/compute.osLogin`
- `roles/iap.tunnelResourceAccessor`

This means administrators can connect securely through Google Identity and Access Proxy instead of exposing port 22 broadly.

### 4. Create the VM instance template

The instance template defines:

- Debian 12 image
- machine type
- startup script
- tags for firewall targeting
- private VM networking
- the dedicated service account

The startup script:

- installs `nginx`
- installs `stress-ng`
- creates a simple web page for load balancer testing

### 5. Keep VMs private but allow outbound internet access

The VMs are created without public IP addresses.  
To allow package installation and normal outbound internet access, the solution uses:

- `Cloud Router`
- `Cloud NAT`

This improves security because instances are not directly exposed to the internet.

### 6. Create health checks and the Managed Instance Group

The deployment creates:

- an HTTP health check on `/`
- a zonal Managed Instance Group
- auto-healing so unhealthy VMs are replaced automatically

The MIG is initialized with:

- `min_replicas`
- `max_replicas`

This ensures the VM fleet is controlled centrally instead of managing individual machines manually.

### 7. Configure auto scaling

The autoscaler is attached to the Managed Instance Group and uses:

- target CPU utilization, for example `0.60`
- minimum and maximum replica counts
- cooldown period

Behavior:

- if CPU utilization rises above the target, GCP adds more instances
- if CPU utilization drops, GCP removes unnecessary instances

This satisfies the assignment requirement to scale based on workload.

### 8. Create the load balancer

An external HTTP load balancer is configured using:

- backend service
- URL map
- target HTTP proxy
- global forwarding rule

The load balancer distributes traffic only to healthy VM instances inside the Managed Instance Group.

### 9. Configure firewall rules

Firewall rules are implemented with least privilege:

- allow HTTP traffic only to the application port for Google load balancer and health check ranges
- allow SSH only from Google IAP IP range `35.235.240.0/20`

Examples of secure traffic behavior:

- public users reach the application through the load balancer
- health checks can validate instances
- administrators can SSH through IAP
- direct open SSH from the internet is not allowed

## Testing Auto Scaling

To demonstrate scale-out:

1. SSH into one or more instances using IAP:
   - `gcloud compute ssh <instance-name> --zone <zone> --tunnel-through-iap`
2. Run CPU load:

```bash
stress-ng --cpu 2 --timeout 10m --metrics-brief
```

3. Observe:
   - CPU utilization increase in GCP console
   - autoscaler creating additional instances

To demonstrate scale-in:

1. Stop the stress process or wait for timeout
2. Watch CPU utilization drop
3. Observe extra instances being removed after the cooldown period

## Security Measures Implemented

### IAM

Restricted access is implemented using IAM roles rather than full project ownership.

Recommended role assignment for an operator:

- `roles/compute.viewer`
- `roles/compute.osLogin`
- `roles/iap.tunnelResourceAccessor`

This lets the user inspect resources and log in to instances without broader network or IAM administration privileges.

### Firewall Rules

Firewall rules protect the environment by:

- denying unsolicited inbound traffic by default
- allowing only Google load balancer and health check ranges to the application
- allowing SSH only via IAP

### Private VM Design

The VMs do not need public IPs because:

- application traffic flows through the load balancer
- admin access uses IAP
- outbound package access uses Cloud NAT

This is a more secure design than exposing every VM publicly.

## Commands Used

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
