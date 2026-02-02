# Terraform Execution Examples and Expected Outputs

This document shows what you should see during each step of the deployment process.

## 1. Terraform Init

### Command
```bash
terraform init
```

### Expected Output
```
Initializing the backend...

Initializing provider plugins...
- Finding hashicorp/aws versions matching "~> 5.0"...
- Installing hashicorp/aws v5.31.0...
- Installed hashicorp/aws v5.31.0 (signed by HashiCorp)

Terraform has created a lock file .terraform.lock.hcl to record the provider
selections it made above. Include this file in your version control repository
so that Terraform can guarantee to make the same selections by default when
you run "terraform init" in the future.

Terraform has been successfully initialized!

You may now begin working with Terraform. Try running "terraform plan" to see
any changes that are required for your infrastructure. All Terraform commands
should now work.

If you ever set or change modules or backend configuration for Terraform,
rerun this command to reinitialize your working directory. If you forget, other
commands will detect it and remind you to do so if necessary.
```

### What Happens
- Downloads AWS provider plugin (~150MB)
- Creates .terraform directory
- Initializes modules
- Creates .terraform.lock.hcl file

### Duration: ~30-60 seconds

---

## 2. Terraform Validate

### Command
```bash
terraform validate
```

### Expected Output
```
Success! The configuration is valid.
```

### Alternative (if errors exist)
```
Error: Missing required argument

  on main.tf line 15, in module "vpc":
  15: module "vpc" {

The argument "vpc_cidr" is required, but no definition was found.
```

### What Happens
- Checks syntax of all .tf files
- Validates module references
- Verifies variable definitions
- Does NOT check AWS credentials

### Duration: ~1-2 seconds

---

## 3. Terraform Plan

### Command
```bash
terraform plan
```

### Expected Output (Summary)
```
Terraform used the selected providers to generate the following execution plan. Resource
actions are indicated with the following symbols:
  + create

Terraform will perform the following actions:

  # module.alb.aws_lb.wordpress will be created
  + resource "aws_lb" "wordpress" {
      + arn                        = (known after apply)
      + dns_name                   = (known after apply)
      + enable_deletion_protection = false
      + id                         = (known after apply)
      + internal                   = false
      + load_balancer_type         = "application"
      + name                       = "dev-wordpress-alb"
      + security_groups            = (known after apply)
      + subnets                    = (known after apply)
      + vpc_id                     = (known after apply)
    }

  # module.alb.aws_lb_listener.http will be created
  + resource "aws_lb_listener" "http" {
      + arn               = (known after apply)
      + id                = (known after apply)
      + load_balancer_arn = (known after apply)
      + port              = 80
      + protocol          = "HTTP"
    }

  # module.alb.aws_lb_target_group.wordpress will be created
  + resource "aws_lb_target_group" "wordpress" {
      + arn                         = (known after apply)
      + deregistration_delay       = 30
      + health_check {
          + enabled             = true
          + healthy_threshold   = 2
          + interval            = 30
          + path                = "/health.html"
          + protocol            = "HTTP"
          + timeout             = 5
          + unhealthy_threshold = 2
        }
    }

  # module.ec2.aws_instance.mysql will be created
  + resource "aws_instance" "mysql" {
      + ami                          = "ami-0c55b159cbfafe1f0"
      + instance_type                = "t2.micro"
      + private_ip                   = (known after apply)
      + public_ip                    = (known after apply)
      + subnet_id                    = (known after apply)
      + vpc_security_group_ids       = (known after apply)
      + tags                         = {
          + "Name" = "dev-mysql-server"
          + "Role" = "Database"
        }
    }

  # module.ec2.aws_instance.wordpress[0] will be created
  + resource "aws_instance" "wordpress" {
      + ami                          = "ami-0c55b159cbfafe1f0"
      + instance_type                = "t2.micro"
      + public_ip                    = (known after apply)
      + subnet_id                    = (known after apply)
      + vpc_security_group_ids       = (known after apply)
      + tags                         = {
          + "Name" = "dev-wordpress-1"
          + "Role" = "WebServer"
        }
    }

  # module.ec2.aws_instance.wordpress[1] will be created
  + resource "aws_instance" "wordpress" {
      + ami                          = "ami-0c55b159cbfafe1f0"
      + instance_type                = "t2.micro"
      + public_ip                    = (known after apply)
      + subnet_id                    = (known after apply)
      + vpc_security_group_ids       = (known after apply)
      + tags                         = {
          + "Name" = "dev-wordpress-2"
          + "Role" = "WebServer"
        }
    }

  # module.security_groups.aws_security_group.alb will be created
  + resource "aws_security_group" "alb" {
      + arn         = (known after apply)
      + description = "Security group for Application Load Balancer"
      + id          = (known after apply)
      + name_prefix = "dev-alb-sg-"
      + vpc_id      = (known after apply)
      
      + ingress {
          + cidr_blocks = ["0.0.0.0/0"]
          + description = "HTTP from Internet"
          + from_port   = 80
          + protocol    = "tcp"
          + to_port     = 80
        }
    }

  # module.vpc.aws_vpc.main will be created
  + resource "aws_vpc" "main" {
      + arn                        = (known after apply)
      + cidr_block                 = "10.0.0.0/16"
      + enable_dns_hostnames       = true
      + enable_dns_support         = true
      + id                         = (known after apply)
      + tags                       = {
          + "Name" = "dev-wordpress-vpc"
        }
    }

  # module.vpc.aws_internet_gateway.main will be created
  + resource "aws_internet_gateway" "main" {
      + arn      = (known after apply)
      + id       = (known after apply)
      + vpc_id   = (known after apply)
    }

  # ... (additional resources)

Plan: 37 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + alb_dns_name         = (known after apply)
  + mysql_instance_id    = (known after apply)
  + mysql_private_ip     = (known after apply)
  + vpc_id               = (known after apply)
  + wordpress_instance_ids = (known after apply)
  + wordpress_public_ips  = (known after apply)
  + wordpress_url        = (known after apply)

───────────────────────────────────────────────────────────────────────────────

Note: You didn't use the -out option to save this plan, so Terraform can't
guarantee to take exactly these actions if you run "terraform apply" now.
```

### What Happens
- Analyzes current state (empty initially)
- Compares with desired configuration
- Shows all resources to be created
- Calculates dependencies
- Shows 37 resources will be created

### Duration: ~5-10 seconds

---

## 4. Terraform Apply

### Command
```bash
terraform apply
```

### Expected Output (Beginning)
```
Terraform used the selected providers to generate the following execution plan. Resource
actions are indicated with the following symbols:
  + create

Terraform will perform the following actions:

  # (same plan output as above)

Plan: 37 to add, 0 to change, 0 to destroy.

Do you want to perform these actions?
  Terraform will perform the actions described above.
  Only 'yes' will be accepted to approve.

  Enter a value: 
```

### User Action
Type: `yes` and press Enter

### Expected Output (During Execution)
```
module.vpc.aws_vpc.main: Creating...
module.vpc.aws_vpc.main: Creation complete after 2s [id=vpc-0a1b2c3d4e5f6g7h8]
module.vpc.aws_internet_gateway.main: Creating...
module.security_groups.aws_security_group.alb: Creating...
module.vpc.aws_subnet.public[0]: Creating...
module.vpc.aws_subnet.public[1]: Creating...
module.vpc.aws_subnet.private[0]: Creating...
module.vpc.aws_subnet.private[1]: Creating...
module.vpc.aws_internet_gateway.main: Creation complete after 1s [id=igw-0a1b2c3d4e5f6g7h8]
module.security_groups.aws_security_group.alb: Creation complete after 2s [id=sg-0a1b2c3d4e5f6g7h8]
module.vpc.aws_subnet.public[0]: Creation complete after 3s [id=subnet-0a1b2c3d4e5f6g7h8]
module.vpc.aws_subnet.public[1]: Creation complete after 3s [id=subnet-1a2b3c4d5e6f7g8h9]
module.vpc.aws_subnet.private[0]: Creation complete after 3s [id=subnet-2a3b4c5d6e7f8g9h0]
module.vpc.aws_subnet.private[1]: Creation complete after 3s [id=subnet-3a4b5c6d7e8f9g0h1]
module.vpc.aws_eip.nat[0]: Creating...
module.vpc.aws_eip.nat[1]: Creating...
module.security_groups.aws_security_group.wordpress: Creating...
module.security_groups.aws_security_group.mysql: Creating...
module.vpc.aws_eip.nat[0]: Creation complete after 1s [id=eipalloc-0a1b2c3d4e5f6g7h8]
module.vpc.aws_eip.nat[1]: Creation complete after 1s [id=eipalloc-1a2b3c4d5e6f7g8h9]
module.vpc.aws_nat_gateway.main[0]: Creating...
module.vpc.aws_nat_gateway.main[1]: Creating...
module.security_groups.aws_security_group.wordpress: Creation complete after 2s [id=sg-4a5b6c7d8e9f0g1h2]
module.security_groups.aws_security_group.mysql: Creation complete after 2s [id=sg-5a6b7c8d9e0f1g2h3]
module.vpc.aws_nat_gateway.main[0]: Still creating... [10s elapsed]
module.vpc.aws_nat_gateway.main[1]: Still creating... [10s elapsed]
module.vpc.aws_nat_gateway.main[0]: Still creating... [1m0s elapsed]
module.vpc.aws_nat_gateway.main[1]: Still creating... [1m0s elapsed]
module.vpc.aws_nat_gateway.main[0]: Creation complete after 1m28s [id=nat-0a1b2c3d4e5f6g7h8]
module.vpc.aws_nat_gateway.main[1]: Creation complete after 1m29s [id=nat-1a2b3c4d5e6f7g8h9]
module.vpc.aws_route_table.private[0]: Creating...
module.vpc.aws_route_table.private[1]: Creating...
module.vpc.aws_route_table.public: Creating...
module.vpc.aws_route_table.private[0]: Creation complete after 1s [id=rtb-0a1b2c3d4e5f6g7h8]
module.vpc.aws_route_table.private[1]: Creation complete after 1s [id=rtb-1a2b3c4d5e6f7g8h9]
module.vpc.aws_route_table.public: Creation complete after 1s [id=rtb-2a3b4c5d6e7f8g9h0]
module.vpc.aws_route_table_association.private[0]: Creating...
module.vpc.aws_route_table_association.private[1]: Creating...
module.vpc.aws_route_table_association.public[0]: Creating...
module.vpc.aws_route_table_association.public[1]: Creating...
module.vpc.aws_route_table_association.private[0]: Creation complete after 1s [id=rtbassoc-0a1b2c3d4e5f6g7h8]
module.vpc.aws_route_table_association.private[1]: Creation complete after 1s [id=rtbassoc-1a2b3c4d5e6f7g8h9]
module.vpc.aws_route_table_association.public[0]: Creation complete after 1s [id=rtbassoc-2a3b4c5d6e7f8g9h0]
module.vpc.aws_route_table_association.public[1]: Creation complete after 1s [id=rtbassoc-3a4b5c6d7e8f9g0h1]
module.ec2.aws_instance.mysql: Creating...
module.ec2.aws_instance.mysql: Still creating... [10s elapsed]
module.ec2.aws_instance.mysql: Still creating... [20s elapsed]
module.ec2.aws_instance.mysql: Creation complete after 23s [id=i-0a1b2c3d4e5f6g7h8]
module.ec2.aws_instance.wordpress[0]: Creating...
module.ec2.aws_instance.wordpress[1]: Creating...
module.ec2.aws_instance.wordpress[0]: Still creating... [10s elapsed]
module.ec2.aws_instance.wordpress[1]: Still creating... [10s elapsed]
module.ec2.aws_instance.wordpress[0]: Creation complete after 18s [id=i-1a2b3c4d5e6f7g8h9]
module.ec2.aws_instance.wordpress[1]: Creation complete after 19s [id=i-2a3b4c5d6e7f8g9h0]
module.alb.aws_lb.wordpress: Creating...
module.alb.aws_lb_target_group.wordpress: Creating...
module.alb.aws_lb_target_group.wordpress: Creation complete after 1s [id=arn:aws:elasticloadbalancing:us-east-1:123456789012:targetgroup/dev-wordpress-tg/0a1b2c3d4e5f6g7h]
module.alb.aws_lb_target_group_attachment.wordpress[0]: Creating...
module.alb.aws_lb_target_group_attachment.wordpress[1]: Creating...
module.alb.aws_lb_target_group_attachment.wordpress[0]: Creation complete after 1s [id=arn:aws:elasticloadbalancing:us-east-1:123456789012:targetgroup/dev-wordpress-tg/0a1b2c3d4e5f6g7h-i-1a2b3c4d5e6f7g8h9]
module.alb.aws_lb_target_group_attachment.wordpress[1]: Creation complete after 1s [id=arn:aws:elasticloadbalancing:us-east-1:123456789012:targetgroup/dev-wordpress-tg/0a1b2c3d4e5f6g7h-i-2a3b4c5d6e7f8g9h0]
module.alb.aws_lb.wordpress: Still creating... [10s elapsed]
module.alb.aws_lb.wordpress: Still creating... [2m0s elapsed]
module.alb.aws_lb.wordpress: Still creating... [2m10s elapsed]
module.alb.aws_lb.wordpress: Creation complete after 2m14s [id=arn:aws:elasticloadbalancing:us-east-1:123456789012:loadbalancer/app/dev-wordpress-alb/0a1b2c3d4e5f6g7h]
module.alb.aws_lb_listener.http: Creating...
module.alb.aws_lb_listener.http: Creation complete after 1s [id=arn:aws:elasticloadbalancing:us-east-1:123456789012:listener/app/dev-wordpress-alb/0a1b2c3d4e5f6g7h/0a1b2c3d4e5f6g7h]

Apply complete! Resources: 37 added, 0 changed, 0 destroyed.

Outputs:

alb_dns_name = "dev-wordpress-alb-1234567890.us-east-1.elb.amazonaws.com"
alb_zone_id = "Z35SXDOTRQ7X7K"
mysql_instance_id = "i-0a1b2c3d4e5f6g7h8"
mysql_private_ip = "10.0.11.45"
public_subnet_ids = [
  "subnet-0a1b2c3d4e5f6g7h8",
  "subnet-1a2b3c4d5e6f7g8h9",
]
private_subnet_ids = [
  "subnet-2a3b4c5d6e7f8g9h0",
  "subnet-3a4b5c6d7e8f9g0h1",
]
vpc_id = "vpc-0a1b2c3d4e5f6g7h8"
wordpress_instance_ids = [
  "i-1a2b3c4d5e6f7g8h9",
  "i-2a3b4c5d6e7f8g9h0",
]
wordpress_public_ips = [
  "54.123.45.67",
  "54.123.45.68",
]
wordpress_url = "http://dev-wordpress-alb-1234567890.us-east-1.elb.amazonaws.com"
```

### What Happens
- Creates VPC and networking (30 seconds)
- Creates NAT Gateways (1-2 minutes)
- Creates security groups (30 seconds)
- Launches EC2 instances (1-2 minutes)
- Creates and configures ALB (2-3 minutes)
- Updates state file
- Shows final outputs

### Duration: ~5-10 minutes
### Resources Created: 37

---

## 5. Terraform Output

### Command
```bash
terraform output
```

### Expected Output
```
alb_dns_name = "dev-wordpress-alb-1234567890.us-east-1.elb.amazonaws.com"
alb_zone_id = "Z35SXDOTRQ7X7K"
mysql_instance_id = "i-0a1b2c3d4e5f6g7h8"
mysql_private_ip = "10.0.11.45"
public_subnet_ids = tolist([
  "subnet-0a1b2c3d4e5f6g7h8",
  "subnet-1a2b3c4d5e6f7g8h9",
])
private_subnet_ids = tolist([
  "subnet-2a3b4c5d6e7f8g9h0",
  "subnet-3a4b5c6d7e8f9g0h1",
])
vpc_id = "vpc-0a1b2c3d4e5f6g7h8"
wordpress_instance_ids = [
  "i-1a2b3c4d5e6f7g8h9",
  "i-2a3b4c5d6e7f8g9h0",
]
wordpress_public_ips = [
  "54.123.45.67",
  "54.123.45.68",
]
wordpress_url = "http://dev-wordpress-alb-1234567890.us-east-1.elb.amazonaws.com"
```

### Get Specific Output
```bash
terraform output wordpress_url
```

Output:
```
"http://dev-wordpress-alb-1234567890.us-east-1.elb.amazonaws.com"
```

---

## 6. Accessing WordPress

### Wait Time
**Important:** Wait 5-10 minutes after `terraform apply` completes for:
- EC2 instances to fully boot
- MySQL to initialize
- WordPress to install and configure
- ALB health checks to pass

### Check Target Health
1. Go to AWS Console → EC2 → Target Groups
2. Select "dev-wordpress-tg"
3. Check "Targets" tab
4. Wait for status: **Healthy** (both targets)

### Access WordPress
1. Copy the wordpress_url from output
2. Open in web browser
3. You should see WordPress installation page

### Expected: WordPress Installation Screen
```
WordPress Installation

Welcome
Choose a language:
[English (United States) ▼]
[Continue]
```

---

## 7. WordPress Setup Process

### Step 1: Language Selection
- Select your language
- Click "Continue"

### Step 2: Database Information (Already Configured)
This step is skipped because configuration is automated via Terraform

### Step 3: Site Information
```
Welcome
Information needed
Site Title: [Your Site Name]
Username: [admin]
Password: [••••••••••••] 
Confirm use of weak password: □
Your Email: [your@email.com]
Search Engine Visibility: ☑ Discourage search engines from indexing this site

[Install WordPress]
```

### Step 4: Success
```
Success!
WordPress has been installed. Thank you, and enjoy!

[Log In]
```

---

## 8. Terraform Destroy

### Command
```bash
terraform destroy
```

### Expected Output (Beginning)
```
Terraform will perform the following actions:

  # module.alb.aws_lb.wordpress will be destroyed
  - resource "aws_lb" "wordpress" {
      - arn               = "arn:aws:elasticloadbalancing:..." → null
      - dns_name          = "dev-wordpress-alb-123..." → null
      - id                = "arn:aws:elasticloadbalancing:..." → null
    }

  # ... (all 37 resources listed)

Plan: 0 to add, 0 to change, 37 to destroy.

Do you really want to destroy all resources?
  Terraform will destroy all your managed infrastructure, as shown above.
  There is no undo. Only 'yes' will be accepted to confirm.

  Enter a value: 
```

### User Action
Type: `yes` and press Enter

### Expected Output (During Execution)
```
module.alb.aws_lb_listener.http: Destroying... [id=...]
module.alb.aws_lb_listener.http: Destruction complete after 1s
module.alb.aws_lb_target_group_attachment.wordpress[0]: Destroying... [id=...]
module.alb.aws_lb_target_group_attachment.wordpress[1]: Destroying... [id=...]
module.alb.aws_lb_target_group_attachment.wordpress[0]: Destruction complete after 1s
module.alb.aws_lb_target_group_attachment.wordpress[1]: Destruction complete after 1s
module.alb.aws_lb.wordpress: Destroying... [id=...]
module.alb.aws_lb.wordpress: Still destroying... [10s elapsed]
module.alb.aws_lb.wordpress: Destruction complete after 12s
module.alb.aws_lb_target_group.wordpress: Destroying... [id=...]
module.alb.aws_lb_target_group.wordpress: Destruction complete after 1s
module.ec2.aws_instance.wordpress[0]: Destroying... [id=i-...]
module.ec2.aws_instance.wordpress[1]: Destroying... [id=i-...]
module.ec2.aws_instance.mysql: Destroying... [id=i-...]
module.ec2.aws_instance.wordpress[0]: Still destroying... [10s elapsed]
module.ec2.aws_instance.wordpress[1]: Still destroying... [10s elapsed]
module.ec2.aws_instance.mysql: Still destroying... [10s elapsed]
module.ec2.aws_instance.wordpress[0]: Destruction complete after 32s
module.ec2.aws_instance.wordpress[1]: Destruction complete after 33s
module.ec2.aws_instance.mysql: Destruction complete after 34s
module.security_groups.aws_security_group.wordpress: Destroying... [id=sg-...]
module.security_groups.aws_security_group.mysql: Destroying... [id=sg-...]
module.security_groups.aws_security_group.alb: Destroying... [id=sg-...]
module.security_groups.aws_security_group.wordpress: Destruction complete after 1s
module.security_groups.aws_security_group.mysql: Destruction complete after 1s
module.security_groups.aws_security_group.alb: Destruction complete after 2s
module.vpc.aws_route_table_association.private[0]: Destroying... [id=rtbassoc-...]
module.vpc.aws_route_table_association.private[1]: Destroying... [id=rtbassoc-...]
module.vpc.aws_route_table_association.public[0]: Destroying... [id=rtbassoc-...]
module.vpc.aws_route_table_association.public[1]: Destroying... [id=rtbassoc-...]
module.vpc.aws_route_table_association.private[0]: Destruction complete after 1s
module.vpc.aws_route_table_association.private[1]: Destruction complete after 1s
module.vpc.aws_route_table_association.public[0]: Destruction complete after 1s
module.vpc.aws_route_table_association.public[1]: Destruction complete after 1s
module.vpc.aws_route_table.private[0]: Destroying... [id=rtb-...]
module.vpc.aws_route_table.private[1]: Destroying... [id=rtb-...]
module.vpc.aws_route_table.public: Destroying... [id=rtb-...]
module.vpc.aws_route_table.private[0]: Destruction complete after 1s
module.vpc.aws_route_table.private[1]: Destruction complete after 1s
module.vpc.aws_route_table.public: Destruction complete after 1s
module.vpc.aws_nat_gateway.main[0]: Destroying... [id=nat-...]
module.vpc.aws_nat_gateway.main[1]: Destroying... [id=nat-...]
module.vpc.aws_nat_gateway.main[0]: Still destroying... [10s elapsed]
module.vpc.aws_nat_gateway.main[1]: Still destroying... [10s elapsed]
module.vpc.aws_nat_gateway.main[0]: Destruction complete after 15s
module.vpc.aws_nat_gateway.main[1]: Destruction complete after 16s
module.vpc.aws_eip.nat[0]: Destroying... [id=eipalloc-...]
module.vpc.aws_eip.nat[1]: Destroying... [id=eipalloc-...]
module.vpc.aws_subnet.public[0]: Destroying... [id=subnet-...]
module.vpc.aws_subnet.public[1]: Destroying... [id=subnet-...]
module.vpc.aws_subnet.private[0]: Destroying... [id=subnet-...]
module.vpc.aws_subnet.private[1]: Destroying... [id=subnet-...]
module.vpc.aws_eip.nat[0]: Destruction complete after 1s
module.vpc.aws_eip.nat[1]: Destruction complete after 1s
module.vpc.aws_subnet.public[0]: Destruction complete after 1s
module.vpc.aws_subnet.public[1]: Destruction complete after 1s
module.vpc.aws_subnet.private[0]: Destruction complete after 1s
module.vpc.aws_subnet.private[1]: Destruction complete after 1s
module.vpc.aws_internet_gateway.main: Destroying... [id=igw-...]
module.vpc.aws_internet_gateway.main: Destruction complete after 1s
module.vpc.aws_vpc.main: Destroying... [id=vpc-...]
module.vpc.aws_vpc.main: Destruction complete after 1s

Destroy complete! Resources: 37 destroyed.
```

### What Happens
- Destroys resources in reverse dependency order
- Removes ALB and listeners first
- Terminates EC2 instances
- Deletes security groups
- Removes NAT Gateways (slow - 15s each)
- Deletes networking components
- Removes VPC last
- Updates state file (now empty)

### Duration: ~3-5 minutes

---

## Common Error Messages

### Error: VPC Already Exists
```
Error: Error creating VPC: VpcLimitExceeded: The maximum number of VPCs has been reached.
```
**Solution:** Delete unused VPCs or request limit increase

### Error: Insufficient Instance Capacity
```
Error: Error launching instance: InsufficientInstanceCapacity: We currently do not have sufficient t2.micro capacity in the Availability Zone you requested
```
**Solution:** Try different AZ or instance type

### Error: Invalid Credentials
```
Error: error configuring Terraform AWS Provider: error validating provider credentials: error calling sts:GetCallerIdentity: InvalidClientTokenId
```
**Solution:** Run `aws configure` and verify credentials

### Error: State Lock
```
Error: Error locking state: Error acquiring the state lock
```
**Solution:** Wait for other operation to complete or use `terraform force-unlock`

---

## Success Indicators

### After terraform apply:
✓ "Apply complete! Resources: 37 added"
✓ Outputs displayed with ALB DNS name
✓ No error messages

### After waiting 5-10 minutes:
✓ Can access ALB DNS in browser
✓ WordPress installation page appears
✓ No database connection errors

### In AWS Console:
✓ VPC created with correct CIDR
✓ 2 public subnets, 2 private subnets
✓ 3 EC2 instances running
✓ ALB active and healthy
✓ Target group shows 2/2 healthy targets

### After WordPress setup:
✓ Can log into WordPress admin
✓ Can create posts
✓ Pages load correctly
✓ Database queries work

---

## Monitoring Progress

### View Real-time Logs
```bash
# Enable detailed logging
export TF_LOG=DEBUG
export TF_LOG_PATH=terraform.log

# Run apply
terraform apply

# Monitor in another terminal
tail -f terraform.log
```

### Check AWS Console During Deployment
- EC2 Dashboard → Instances (watch instances launch)
- VPC Dashboard → Your VPCs (see network creation)
- EC2 → Load Balancers (see ALB creation)
- EC2 → Target Groups (monitor health checks)

### SSH into Instances
```bash
# WordPress instance
ssh -i your-key.pem ec2-user@<wordpress-public-ip>
cat /var/log/wordpress-setup.log

# MySQL instance (via bastion or VPN)
ssh -i your-key.pem ec2-user@<mysql-private-ip>
cat /var/log/mysql-setup.log
```

---

This completes the execution examples and expected outputs documentation. Use this as a reference during deployment to verify everything is working correctly!
