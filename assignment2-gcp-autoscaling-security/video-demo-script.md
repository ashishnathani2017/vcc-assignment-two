# Video Demo Script

## Suggested Demo Flow

1. Introduce the objective:
   - GCP VM solution with auto scaling and security
2. Show the architecture diagram:
   - load balancer
   - managed instance group
   - autoscaler
   - firewall rules
   - IAM and IAP access
3. Open the GCP console:
   - VPC network
   - firewall rules
   - instance template
   - managed instance group
   - autoscaler
   - load balancer
4. Show IAM:
   - operator access roles
   - service account roles
5. Show Terraform files:
   - `main.tf`
   - `variables.tf`
   - `outputs.tf`
6. Show the application:
   - open the load balancer IP in browser
7. Trigger CPU load:
   - SSH through IAP
   - run `stress-ng --cpu 2 --timeout 10m --metrics-brief`
8. Show autoscaling in action:
   - instance count grows
   - CPU chart changes
9. Stop the load or wait for timeout:
   - show scale-in
10. Summarize:
   - secure access
   - firewall restrictions
   - autoscaling based on CPU

## Recommended Closing

Mention that:

- the deployment follows least privilege
- VMs are private
- scaling is automatic
- the implementation is reproducible with Terraform
