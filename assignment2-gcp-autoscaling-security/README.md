# Assignment 2: GCP VM Auto Scaling and Security

This submission package uses the correct GCP services to satisfy the assignment:

- `Compute Engine` for VM instances
- `Managed Instance Group (MIG)` for VM lifecycle management
- `Compute Engine Autoscaler` for CPU-based scaling
- `Cloud Load Balancing` for traffic distribution and health-based routing
- `VPC Firewall Rules` for traffic control
- `IAM`, `Service Accounts`, `OS Login`, and `IAP` for restricted administrative access
- `Cloud Router` and `Cloud NAT` so private VMs can still install packages and send logs without public IPs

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
  A suggested script for the recorded demo.
- `submission-links.md`
  Placeholder file to fill in your repo and video links before submission.
- `terraform/`
  Infrastructure as code used to deploy the solution.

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
cd "/Users/ashishnathani/Documents/New project/assignment2-gcp-autoscaling-security/terraform"
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

## Submission Notes

- Put your GitHub repo link and recorded video link into `submission-links.md`.
- The report already includes the plagiarism clause and implementation steps.
