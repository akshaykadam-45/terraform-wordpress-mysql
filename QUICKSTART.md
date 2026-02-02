# Quick Start Guide - 5 Minutes to Deployment

## Prerequisites (One-time Setup)
```bash
# Install Terraform
# macOS: brew install terraform
# Windows: choco install terraform
# Linux: Download from terraform.io

# Configure AWS CLI
aws configure
# Enter: Access Key, Secret Key, Region (us-east-1), Format (json)

# Optional: Create EC2 Key Pair in AWS Console
# EC2 → Key Pairs → Create Key Pair → Download .pem file
```

## Quick Deploy (5 Steps)

### 1. Configure Variables (1 minute)
```bash
cp terraform.tfvars.example terraform.tfvars
nano terraform.tfvars  # Update passwords
```

### 2. Initialize (30 seconds)
```bash
terraform init
```

### 3. Deploy (5-10 minutes)
```bash
terraform apply
# Type: yes
# Wait...
```

### 4. Get WordPress URL (immediate)
```bash
terraform output wordpress_url
```

### 5. Access WordPress (after 5-10 minutes wait)
- Copy URL from output
- Open in browser
- Complete WordPress setup

## That's It! 🎉

Your WordPress site is now running on AWS with:
- High availability (2 instances)
- Load balancing (ALB)
- Secure database (private subnet)
- Auto-configured networking

## Clean Up When Done
```bash
terraform destroy  # Type: yes
```

## Need Help?
- **Full Documentation:** See README.md
- **Detailed Steps:** See DEPLOYMENT_GUIDE.md
- **Commands Reference:** See COMMANDS.md
- **Troubleshooting:** Check EXECUTION_EXAMPLES.md

## File Overview
```
terraform-wordpress-project/
├── README.md              ← Start here
├── DEPLOYMENT_GUIDE.md    ← Step-by-step deployment
├── PROJECT_REPORT.md      ← Comprehensive report (3-5 pages)
├── ARCHITECTURE.md        ← Architecture diagrams
├── COMMANDS.md            ← All Terraform commands
├── EXECUTION_EXAMPLES.md  ← What to expect
├── main.tf               ← Root configuration
├── variables.tf          ← Variable definitions
├── outputs.tf            ← Output definitions
├── terraform.tfvars.example ← Configuration template
└── modules/              ← Modular components
    ├── vpc/              ← Network infrastructure
    ├── security-groups/  ← Security rules
    ├── ec2/              ← Compute instances
    └── alb/              ← Load balancer
```

## Cost Estimate
- Development: ~$113/month (with free tier: ~$0-25/month)
- Can destroy when not in use to save costs

## Security Notes
- Change default passwords in terraform.tfvars
- Restrict SSH access in production
- Consider using AWS Secrets Manager

## What Gets Created?
- 1 VPC with public/private subnets
- 2 NAT Gateways
- 3 EC2 instances (2 WordPress, 1 MySQL)
- 1 Application Load Balancer
- Security groups and networking

**Total: 37 AWS resources**

---

**Ready? Run:** `terraform init` then `terraform apply`
