# AWS VPC + Load Balancer + Auto Scaling (Terraform)

A highly available AWS infrastructure built with Terraform: a custom VPC, an Application Load Balancer, and an Auto Scaling Group that spreads traffic across EC2 instances in two Availability Zones and scales based on CPU load.

## Tech Stack
Terraform (v1.x), AWS (us-east-1), EC2, ALB, Auto Scaling, CloudWatch, Nginx, Bootstrap

## What Was Deployed
| Component | Details |
|-----------|---------|
| VPC | Custom VPC, CIDR 10.0.0.0/16 |
| Subnets | 2 public subnets across 2 Availability Zones |
| Internet Gateway + Route Table | Public internet access |
| Security Groups | ALB SG (port 80), Instance SG (port 80 from ALB, SSH only from my IP) |
| Launch Template | Amazon Linux 2023, Nginx and a Bootstrap page installed via `user_data.sh` |
| Auto Scaling Group | Min 1, Desired 2, Max 3 |
| Application Load Balancer | Target group with health checks |
| CloudWatch Alarms | Scale out at CPU > 70%, scale in at CPU < 20% |

## Project Structure
```
.
├── main.tf                    # VPC, subnets, ALB, ASG, launch template, scaling
├── variables.tf               # Input variables
├── outputs.tf                 # ALB URL, VPC ID, ASG name
├── user_data.sh               # Installs Nginx and the Bootstrap page
├── terraform.tfvars.example   # Example values (copy to terraform.tfvars)
├── screenshots/
└── .gitignore
```

## How to Run
```bash
cp terraform.tfvars.example terraform.tfvars   # set ssh_cidr to your IP, e.g. 1.2.3.4/32
terraform init
terraform plan
terraform apply
```
Open the `alb_dns_name` output in a browser. Refresh a few times to see the load balancer send requests to different instances.

To clean up:
```bash
terraform destroy
```

## Screenshots
![Terraform Apply](screenshots/01-terraform-apply.png)
![ALB Page 1](screenshots/02-alb-page-1.png)
![ALB Page 2](screenshots/03-alb-page-2.png)
![Auto Scaling Group](screenshots/04-asg.png)
![Target Group](screenshots/05-target-group.png)
![CloudWatch Alarms](screenshots/06-cloudwatch-alarms.png)
![VPC Resource Map](screenshots/07-vpc-map.png)
![Terraform Destroy](screenshots/08-terraform-destroy.png)

## What I Learned
- VPC networking: subnets, route tables, internet gateway
- Application Load Balancer with target groups and health checks
- Auto Scaling Groups and launch templates
- CPU-based scaling with CloudWatch alarms
- Restricting SSH access with a variable, keeping state and secrets out of Git

## Next Steps
- Private subnets with a NAT Gateway
- RDS database in a private subnet
- HTTPS with ACM and Route 53
- EKS cluster with Helm (EKS code is kept in the `eks-backup` branch)

**Author:** Lokendra Pandit
