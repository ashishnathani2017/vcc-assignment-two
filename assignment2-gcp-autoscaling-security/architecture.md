# Architecture Design

## Selected GCP Services

- Compute Engine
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
The load balancer sends requests to healthy `restaurant-service` instances inside a Managed Instance Group.  
The Managed Instance Group scales in and out automatically based on CPU utilization.  
Each `restaurant-service` instance communicates with a private `order-service` VM over the internal VPC network.  
Administrative access is restricted with IAM, OS Login, and IAP.  
Only `restaurant-service` is publicly reachable. `order-service` stays private.

## Mermaid Diagram

```mermaid
flowchart TD
    User["Internet User"] --> LB["External HTTP Load Balancer"]
    LB --> HC["Restaurant Health Check"]
    LB --> MIG["Restaurant Managed Instance Group"]
    Autoscaler["CPU-based Autoscaler"] --> MIG

    subgraph VPC["Custom VPC"]
        MIG
        R1["Restaurant Service VM 1"]
        R2["Restaurant Service VM 2"]
        RN["Restaurant Service VM N"]
        Order["Private Order Service VM"]
        NAT["Cloud NAT"]
        Router["Cloud Router"]
    end

    MIG --> R1
    MIG --> R2
    MIG --> RN

    R1 --> Order
    R2 --> Order
    RN --> Order

    Router --> NAT
    R1 --> NAT
    R2 --> NAT
    RN --> NAT
    Order --> NAT

    Admin["Admin User"] --> IAP["IAP TCP Tunneling"]
    IAP --> R1
    IAP --> R2
    IAP --> RN
    IAP --> Order

    IAM["IAM + OS Login"] --> Admin
    FW["Firewall Rules"] --> VPC
```

## Security Policies Applied

- `restaurant-service` VMs have no public IPs
- `order-service` VM has no public IP
- only Google load balancer and health check ranges can reach `restaurant-service` on port `8081`
- only `restaurant-service` instances can reach `order-service` on port `8082`
- only IAP source range can reach SSH
- least-privilege IAM for operators
- dedicated service account for the deployed VMs
