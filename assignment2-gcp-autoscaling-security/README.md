# Assignment 2: GCP Deployment of Restaurant Service and Order Service

This submission package uses the actual Java services built in earlier assignments:

- `restaurant-service` as the public gateway-facing service
- `order-service` as the private backend order processor

The GCP deployment uses the correct services to satisfy the assignment:

- `Compute Engine`
- `Managed Instance Group (MIG)`
- `Compute Engine Autoscaler`
- `Cloud Load Balancing`
- `VPC Firewall Rules`
- `IAM`, `Service Accounts`, `OS Login`, and `IAP`
- `Cloud Router` and `Cloud NAT`

## Deployment Model

- `restaurant-service`
  runs on a private autoscaled Managed Instance Group and is exposed through an external HTTP load balancer
- `order-service`
  runs on one private Compute Engine VM and is reachable only inside the VPC
- `restaurant-service`
  calls `order-service` over the internal VPC IP on port `8082`

This design uses both services in Assignment 2 while keeping the order backend protected from public traffic.

## Files

- `report.md`
  Step-by-step implementation report for the assignment.
- `architecture.md`
  Architecture design and rationale.
- `architecture.mmd`
  Mermaid source for the architecture diagram.
- `plagiarism-clause.md`
  Required plagiarism statement.
- `video-demo-script.md`
  Suggested flow for the recorded demo.
- `submission-links.md`
  Placeholder file for the repo and video links.
- `terraform/`
  Infrastructure as code for deploying the two services on GCP.

## Quick Start

1. Install:
   - `Terraform`
   - `gcloud` CLI
2. Authenticate:
   - `gcloud auth application-default login`
3. Update:
   - `terraform/terraform.tfvars.example`
4. Run:

```bash
cd "/Users/ashishnathani/Documents/New project/repo-assignment-two/assignment2-gcp-autoscaling-security/terraform"
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

## Important Outputs

After deployment, Terraform will print:

- public load balancer IP for `restaurant-service`
- managed instance group name for the autoscaled restaurant layer
- autoscaler name
- private internal IP of `order-service`

## Submission Notes

- Put your GitHub repo link and recorded video link into `submission-links.md`.
- The report and architecture are already aligned with the two-service deployment.
