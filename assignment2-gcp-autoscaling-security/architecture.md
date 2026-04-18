# Architecture Design

## Selected GCP Services

- Compute Engine Instance Template
- Managed Instance Group
- Compute Engine Autoscaler
- HTTP Load Balancer
- Health Check
- VPC Network and Subnet
- Cloud Router and Cloud NAT
- Firewall Rules
- IAM
- Service Account
- OS Login and IAP

## Architecture Summary

The internet sends traffic to an external HTTP load balancer.  
The load balancer sends requests to healthy VM instances inside a Managed Instance Group.  
The Managed Instance Group scales out and in automatically based on CPU utilization.  
The VMs remain private and use Cloud NAT for outbound internet access.  
Administrative access is restricted with IAM, OS Login, and IAP.

## Mermaid Diagram

```mermaid
flowchart TD
    User["Internet User"] --> LB["External HTTP Load Balancer"]
    LB --> HC["HTTP Health Check"]
    LB --> MIG["Managed Instance Group"]
    Autoscaler["CPU-based Autoscaler"] --> MIG
    MIG --> VM1["Compute Engine VM 1"]
    MIG --> VM2["Compute Engine VM 2"]
    MIG --> VMN["Compute Engine VM N"]

    subgraph VPC["Custom VPC"]
        MIG
        VM1
        VM2
        VMN
        NAT["Cloud NAT"]
        Router["Cloud Router"]
    end

    Router --> NAT
    VM1 --> NAT
    VM2 --> NAT
    VMN --> NAT

    Admin["Admin User"] --> IAP["IAP TCP Tunneling"]
    IAP --> VM1
    IAP --> VM2
    IAP --> VMN

    IAM["IAM + OS Login"] --> Admin
    FW["Firewall Rules"] --> VPC
```

## Security Policies Applied

- private VM instances with no public IP
- only load balancer and Google health check ranges can reach the web port
- only IAP source range can reach SSH
- least-privilege IAM for operators
- dedicated service account for VMs
