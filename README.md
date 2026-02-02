# WordPress Infrastructure on AWS with Terraform

## Project Overview

This project automates the deployment of a complete WordPress infrastructure on AWS using Terraform. It provisions a highly available, scalable environment with proper networking, security, and load balancing.

## Architecture

### Infrastructure Components

1. **VPC (Virtual Private Cloud)**
   - CIDR: 10.0.0.0/16
   - 2 Availability Zones for high availability
   - DNS hostnames and DNS support enabled

2. **Subnets**
   - **Public Subnets** (2): Host WordPress instances and ALB
     - 10.0.1.0/24 (AZ-1)
     - 10.0.2.0/24 (AZ-2)
   - **Private Subnets** (2): Host MySQL database
     - 10.0.11.0/24 (AZ-1)
     - 10.0.12.0/24 (AZ-2)

3. **Internet Gateway & NAT Gateways**
   - Internet Gateway: Provides internet access for public subnets
   - NAT Gateways (2): Enable private subnets to access the internet

4. **EC2 Instances**
   - **WordPress Servers** (2+): Deployed in public subnets
     - Amazon Linux 2
     - Apache HTTP Server
     - PHP 7.4
     - WordPress (latest version)
   - **MySQL Server** (1): Deployed in private subnet
     - MySQL Server
     - Only accessible from WordPress instances

5. **Application Load Balancer (ALB)**
   - Distributes traffic across WordPress instances
   - Health checks on WordPress instances
   - Session stickiness enabled

6. **Security Groups**
   - **ALB Security Group**: Allows HTTP/HTTPS from internet
   - **WordPress Security Group**: Allows HTTP from ALB, SSH for management
   - **MySQL Security Group**: Allows MySQL (3306) only from WordPress instances

## Architecture Diagram

```
                                    Internet
                                       |
                         [Internet Gateway]
                                       |
                    +------------------+------------------+
                    |                                     |
            [Public Subnet 1]                    [Public Subnet 2]
                    |                                     |
            [WordPress-1] <----+            +-----> [WordPress-2]
                    |          |            |             |
                    +----------+------------+-------------+
                               |
                    [Application Load Balancer]
                               |
                    +----------+------------+
                    |                       |
            [NAT Gateway 1]         [NAT Gateway 2]
                    |                       |
            [Private Subnet 1]      [Private Subnet 2]
                    |
              [MySQL Server]
```

## Prerequisites

Before you begin, ensure you have:

1. **Terraform Installed**
   - Version 1.0 or higher
   - Download from: https://www.terraform.io/downloads

2. **AWS Account**
   - Active AWS account with appropriate permissions
   - IAM user with programmatic access

3. **AWS CLI Configured**
   ```bash
   aws configure
   ```
   Provide:
   - AWS Access Key ID
   - AWS Secret Access Key
   - Default region (e.g., us-east-1)
   - Default output format (json)

4. **EC2 Key Pair** (Optional but recommended)
   - Create an EC2 key pair in AWS Console for SSH access
   - Download the private key (.pem file)

## Project Structure

```
terraform-wordpress-project/
├── main.tf                 # Main configuration file
├── variables.tf            # Variable definitions
├── outputs.tf              # Output definitions
├── terraform.tfvars.example # Example variables file
├── README.md               # This file
├── modules/
│   ├── vpc/
│   │   ├── main.tf        # VPC resources
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── security-groups/
│   │   ├── main.tf        # Security group resources
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── ec2/
│   │   ├── main.tf        # EC2 instances
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── scripts/
│   │       ├── mysql_setup.sh     # MySQL installation script
│   │       └── wordpress_setup.sh # WordPress installation script
│   └── alb/
│       ├── main.tf        # Application Load Balancer
│       ├── variables.tf
│       └── outputs.tf
```

## Deployment Instructions

### Step 1: Clone/Download the Project

```bash
cd terraform-wordpress-project
```

### Step 2: Configure Variables

1. Copy the example variables file:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```

2. Edit `terraform.tfvars` and update:
   - `key_name`: Your EC2 key pair name (optional)
   - `mysql_root_password`: Strong password for MySQL root
   - `wordpress_db_password`: Strong password for WordPress database user
   - Other settings as needed

### Step 3: Initialize Terraform

Initialize the Terraform working directory:

```bash
terraform init
```

This command:
- Downloads required providers (AWS)
- Initializes backend
- Prepares modules

### Step 4: Validate Configuration

Validate the Terraform configuration:

```bash
terraform validate
```

### Step 5: Preview Changes

See what Terraform will create:

```bash
terraform plan
```

Review the output to ensure everything looks correct.

### Step 6: Apply Configuration

Deploy the infrastructure:

```bash
terraform apply
```

- Review the planned changes
- Type `yes` to confirm
- Wait 5-10 minutes for deployment

### Step 7: Access WordPress

After deployment completes, Terraform will output:
- ALB DNS name
- WordPress URL

Access WordPress via:
```
http://<alb-dns-name>
```

Example output:
```
wordpress_url = "http://dev-wordpress-alb-1234567890.us-east-1.elb.amazonaws.com"
```

### Step 8: Complete WordPress Setup

1. Open the WordPress URL in your browser
2. Select language
3. Create admin account
4. Complete WordPress installation wizard

## Terraform Workflow Commands

### Initialize
```bash
terraform init
```
Downloads providers and initializes modules.

### Format Code
```bash
terraform fmt -recursive
```
Formats Terraform files to canonical style.

### Validate
```bash
terraform validate
```
Validates configuration syntax.

### Plan
```bash
terraform plan
```
Shows execution plan without making changes.

### Apply
```bash
terraform apply
```
Creates or updates infrastructure.

### Show
```bash
terraform show
```
Displays current state or saved plan.

### Output
```bash
terraform output
```
Shows output values.

### Destroy
```bash
terraform destroy
```
**⚠️ WARNING**: Destroys all infrastructure created by Terraform.

## Security Considerations

### Current Configuration (Development)

- SSH access allowed from anywhere (0.0.0.0/0)
- HTTP only (no HTTPS)
- Database passwords in configuration files

### Production Recommendations

1. **Restrict SSH Access**
   - Update security group to allow SSH only from your IP
   - Use bastion host for private instance access

2. **Enable HTTPS**
   - Obtain SSL certificate (AWS Certificate Manager)
   - Configure HTTPS listener on ALB
   - Redirect HTTP to HTTPS

3. **Secrets Management**
   - Use AWS Secrets Manager or Parameter Store
   - Never commit passwords to version control
   - Use environment variables or encrypted files

4. **Database Security**
   - Use RDS instead of EC2-hosted MySQL
   - Enable encryption at rest
   - Automated backups

5. **Network ACLs**
   - Add network ACLs for additional security layer

6. **Monitoring & Logging**
   - Enable CloudWatch logs
   - Set up alarms for critical metrics
   - Enable VPC Flow Logs

## Cost Optimization

### Current Resources & Estimated Costs

**Monthly estimates (US East 1):**
- VPC, Subnets, IGW: Free
- NAT Gateways (2): ~$65/month
- EC2 Instances (3 × t2.micro): ~$25/month
- ALB: ~$23/month
- Data transfer: Variable

**Total: ~$113/month**

### Cost Reduction Tips

1. **Use Single NAT Gateway**
   - Reduces cost by ~$32/month
   - Reduces high availability

2. **Use AWS Free Tier**
   - 750 hours/month of t2.micro (first 12 months)
   - 750 hours/month of ALB

3. **Stop Instances When Not Needed**
   - Stop dev/test environments overnight
   - Use Auto Scaling for production

4. **Use Reserved Instances**
   - 30-70% savings for long-term usage

## Troubleshooting

### Common Issues

**1. Terraform Init Fails**
- Ensure Terraform is properly installed
- Check internet connectivity
- Verify AWS credentials

**2. Authentication Errors**
- Run `aws configure` to set up credentials
- Verify IAM permissions
- Check AWS_PROFILE environment variable

**3. WordPress Can't Connect to MySQL**
- Wait 5-10 minutes for MySQL to initialize
- Check security group rules
- Verify MySQL instance is running
- SSH into WordPress instance and check logs:
  ```bash
  cat /var/log/wordpress-setup.log
  ```

**4. ALB Health Check Failing**
- Wait for instances to complete initialization
- Check target group health in AWS Console
- Verify Apache is running on WordPress instances

**5. Can't SSH into Instances**
- Verify key_name is set in terraform.tfvars
- Check security group allows SSH from your IP
- Use correct username: `ec2-user` for Amazon Linux 2

### Debugging Commands

**View Terraform state:**
```bash
terraform state list
terraform state show <resource>
```

**Check specific module:**
```bash
terraform plan -target=module.vpc
```

**Enable detailed logging:**
```bash
export TF_LOG=DEBUG
terraform apply
```

## Cleanup

To destroy all infrastructure:

```bash
terraform destroy
```

⚠️ **WARNING**: This will permanently delete:
- All EC2 instances
- Load balancer
- VPC and all networking components
- NAT Gateways and Elastic IPs

Make sure to backup any important data before destroying!

## Advanced Customization

### Scaling WordPress Instances

Edit `terraform.tfvars`:
```hcl
wordpress_instance_count = 4  # Increase number of instances
```

Apply changes:
```bash
terraform apply
```

### Changing Instance Types

For better performance:
```hcl
instance_type = "t3.medium"
```

### Adding More Availability Zones

Update in `terraform.tfvars`:
```hcl
availability_zones   = ["us-east-1a", "us-east-1b", "us-east-1c"]
public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
private_subnet_cidrs = ["10.0.11.0/24", "10.0.12.0/24", "10.0.13.0/24"]
```

## Best Practices Implemented

1. **Modular Design**: Separate modules for VPC, security, compute, and load balancing
2. **High Availability**: Multi-AZ deployment
3. **Security**: Defense in depth with security groups and private subnets
4. **Scalability**: Easy to add more WordPress instances
5. **Infrastructure as Code**: Version controlled, repeatable deployments
6. **Proper Tagging**: All resources tagged for management
7. **State Management**: Terraform state tracks infrastructure

## Benefits of Using Terraform

1. **Declarative Configuration**: Define desired state, Terraform handles implementation
2. **Version Control**: Infrastructure changes tracked in Git
3. **Reusability**: Modules can be reused across projects
4. **Plan Before Apply**: Preview changes before execution
5. **Dependency Management**: Automatic resource dependency resolution
6. **Multi-Provider Support**: Works with AWS, Azure, GCP, etc.
7. **State Management**: Tracks infrastructure state
8. **Team Collaboration**: Shared state and review process

## Additional Resources

- [Terraform Documentation](https://www.terraform.io/docs)
- [AWS Provider Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [WordPress Documentation](https://wordpress.org/support/)
- [MySQL Documentation](https://dev.mysql.com/doc/)

## Support & Contributing

For issues or questions:
1. Check troubleshooting section
2. Review Terraform and AWS documentation
3. Examine log files on EC2 instances

## License

This project is provided as-is for educational purposes.

---

**Created for Infrastructure Automation Learning Project**
