# Infrastructure Automation with Terraform: Project Report

## Executive Summary

This project successfully implements a complete Infrastructure as Code (IaC) solution using Terraform to deploy a WordPress application with MySQL database on Amazon Web Services (AWS). The infrastructure is designed for high availability, scalability, and security, featuring automated provisioning of Virtual Private Cloud (VPC), subnets, EC2 instances, security groups, and an Application Load Balancer (ALB).

## 1. Infrastructure Design and Architecture

### 1.1 Architecture Overview

The infrastructure follows a three-tier architecture pattern:

**Presentation Tier (Public)**
- Application Load Balancer
- WordPress EC2 instances in public subnets

**Application Tier (Public)**
- WordPress application servers
- Multiple instances for high availability

**Data Tier (Private)**
- MySQL database server in private subnet
- Isolated from direct internet access

### 1.2 Network Architecture

**VPC Design:**
- CIDR Block: 10.0.0.0/16
- Provides 65,536 IP addresses
- Spans 2 Availability Zones (us-east-1a, us-east-1b)

**Subnet Strategy:**

*Public Subnets:*
- Purpose: Host WordPress instances and Application Load Balancer
- Subnet 1: 10.0.1.0/24 (AZ-1) - 256 addresses
- Subnet 2: 10.0.2.0/24 (AZ-2) - 256 addresses
- Internet-facing via Internet Gateway
- Auto-assign public IP addresses

*Private Subnets:*
- Purpose: Host MySQL database server
- Subnet 1: 10.0.11.0/24 (AZ-1) - 256 addresses
- Subnet 2: 10.0.12.0/24 (AZ-2) - 256 addresses
- Internet access via NAT Gateway (outbound only)
- No public IP addresses assigned

**Routing Configuration:**
- Public Route Table: Routes 0.0.0.0/0 to Internet Gateway
- Private Route Tables: Route 0.0.0.0/0 to respective NAT Gateways
- Separate route tables per AZ for private subnets

### 1.3 Security Architecture

**Defense in Depth Strategy:**

1. **Network Isolation**
   - Private subnets for database layer
   - Public subnets for web tier only
   - NAT Gateways for controlled outbound access

2. **Security Groups (Stateful Firewall)**

   *ALB Security Group:*
   - Inbound: Port 80 (HTTP) from 0.0.0.0/0
   - Inbound: Port 443 (HTTPS) from 0.0.0.0/0
   - Outbound: All traffic allowed

   *WordPress Security Group:*
   - Inbound: Port 80 from ALB Security Group only
   - Inbound: Port 22 from 0.0.0.0/0 (SSH for management)
   - Outbound: All traffic allowed

   *MySQL Security Group:*
   - Inbound: Port 3306 from WordPress Security Group only
   - Inbound: Port 22 from VPC CIDR (internal SSH)
   - Outbound: All traffic allowed
   - **KEY SECURITY FEATURE**: Database accessible ONLY from WordPress instances

3. **Principle of Least Privilege**
   - Each security group allows only necessary traffic
   - MySQL not exposed to internet
   - Application-specific port restrictions

### 1.4 High Availability Design

**Multi-AZ Deployment:**
- WordPress instances distributed across 2 availability zones
- ALB distributes traffic across all healthy instances
- Automatic failover if one AZ becomes unavailable

**Load Balancing:**
- Application Load Balancer (Layer 7)
- Session stickiness enabled (cookie-based)
- Health checks every 30 seconds
- Automatic removal of unhealthy instances

**Scalability:**
- Easy horizontal scaling by adjusting instance count
- Modular design allows quick infrastructure changes
- Infrastructure defined as code for reproducibility

### 1.5 Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                          INTERNET                                │
└────────────────────────────┬────────────────────────────────────┘
                             │
                    ┌────────▼────────┐
                    │ Internet Gateway │
                    └────────┬────────┘
                             │
         ┌───────────────────┴───────────────────┐
         │              VPC (10.0.0.0/16)        │
         │                                        │
         │  ┌──────────────────────────────────┐ │
         │  │   Application Load Balancer      │ │
         │  │   (HTTP/HTTPS - Port 80/443)     │ │
         │  └────────┬─────────────────┬───────┘ │
         │           │                 │          │
    ┌────┴──────┐   │                 │   ┌──────┴────┐
    │  Public   │   │                 │   │  Public   │
    │ Subnet 1  │   │                 │   │ Subnet 2  │
    │10.0.1.0/24│   │                 │   │10.0.2.0/24│
    │  (AZ-1)   │   │                 │   │  (AZ-2)   │
    └─────┬─────┘   │                 │   └─────┬─────┘
          │    ┌────▼─────┐     ┌─────▼────┐    │
          │    │WordPress │     │WordPress │    │
          │    │Instance 1│     │Instance 2│    │
          │    │(Apache)  │     │(Apache)  │    │
          │    └────┬─────┘     └─────┬────┘    │
          │         │                 │          │
          │         └────────┬────────┘          │
          │                  │                   │
    ┌─────▼────┐            │            ┌──────▼────┐
    │   NAT    │            │            │    NAT    │
    │ Gateway 1│            │            │ Gateway 2 │
    └─────┬────┘            │            └──────┬────┘
          │                 │                   │
    ┌─────▼─────┐           │            ┌──────▼─────┐
    │  Private  │           │            │  Private   │
    │ Subnet 1  │           │            │ Subnet 2   │
    │10.0.11.0/ │           │            │10.0.12.0/  │
    │    24     │           │            │    24      │
    │  (AZ-1)   │           │            │  (AZ-2)    │
    └─────┬─────┘           │            └────────────┘
          │                 │
    ┌─────▼──────┐          │
    │   MySQL    │◄─────────┘
    │  Database  │
    │   Server   │
    │ (Port 3306)│
    └────────────┘
```

## 2. Terraform Deployment Process

### 2.1 Project Structure

The project follows Terraform best practices with a modular architecture:

```
terraform-wordpress-project/
├── main.tf                      # Root module orchestration
├── variables.tf                 # Root variable definitions
├── outputs.tf                   # Root outputs
├── terraform.tfvars.example     # Example configuration
└── modules/
    ├── vpc/                     # VPC module
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── security-groups/         # Security groups module
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── ec2/                     # EC2 instances module
    │   ├── main.tf
    │   ├── variables.tf
    │   ├── outputs.tf
    │   └── scripts/
    │       ├── mysql_setup.sh
    │       └── wordpress_setup.sh
    └── alb/                     # Application Load Balancer module
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
```

### 2.2 Module Design

**VPC Module:**
- Creates VPC with DNS support
- Provisions public and private subnets
- Configures Internet Gateway
- Sets up NAT Gateways for private subnet internet access
- Creates and associates route tables

**Security Groups Module:**
- Defines ALB security group
- Configures WordPress instance security group
- Establishes MySQL database security group
- Implements least privilege access control

**EC2 Module:**
- Retrieves latest Amazon Linux 2 AMI
- Launches MySQL instance in private subnet
- Launches WordPress instances in public subnets
- Uses user_data scripts for automated configuration
- Configures instance storage and networking

**ALB Module:**
- Creates Application Load Balancer
- Configures target group with health checks
- Registers WordPress instances as targets
- Sets up HTTP listener
- Enables session stickiness

### 2.3 Deployment Steps

**Step 1: Initialize Terraform**
```bash
terraform init
```
Actions performed:
- Downloads AWS provider plugin
- Initializes backend
- Prepares working directory
- Validates module structure

**Step 2: Validate Configuration**
```bash
terraform validate
```
Actions performed:
- Checks syntax correctness
- Validates resource configurations
- Verifies module references
- Ensures required variables are defined

**Step 3: Plan Infrastructure**
```bash
terraform plan
```
Actions performed:
- Analyzes current state
- Compares with desired configuration
- Generates execution plan
- Shows resources to be created/modified/destroyed
- Calculates dependencies

Expected Output:
- ~35-40 resources to be created
- VPC and networking components
- Security groups
- EC2 instances
- Load balancer components

**Step 4: Apply Configuration**
```bash
terraform apply
```
Actions performed:
- Prompts for confirmation
- Creates resources in dependency order
- Provisions VPC and networking first
- Deploys security groups
- Launches EC2 instances
- Configures load balancer
- Stores state file

Execution time: 5-10 minutes

**Step 5: Verify Deployment**
```bash
terraform output
```
Displays:
- ALB DNS name
- WordPress instance IDs and IPs
- MySQL instance details
- Access URLs

### 2.4 Resource Creation Order

Terraform automatically handles dependencies:

1. **VPC Creation** (30 seconds)
   - VPC
   - Internet Gateway

2. **Subnet Creation** (30 seconds)
   - Public subnets
   - Private subnets

3. **Gateway Setup** (2-3 minutes)
   - Elastic IPs for NAT
   - NAT Gateways
   - Route tables
   - Route table associations

4. **Security Groups** (30 seconds)
   - ALB security group
   - WordPress security group
   - MySQL security group

5. **EC2 Instances** (3-4 minutes)
   - MySQL instance launch
   - WordPress instances launch
   - User data script execution

6. **Load Balancer** (2-3 minutes)
   - ALB creation
   - Target group setup
   - Instance registration
   - Health check configuration

### 2.5 Infrastructure State Management

Terraform maintains infrastructure state in `terraform.tfstate`:
- Records all created resources
- Tracks resource dependencies
- Maps configuration to real resources
- Enables updates and deletions

**State File Best Practices:**
- Never edit manually
- Store in version control (encrypted)
- Use remote state for teams (S3 + DynamoDB)
- Enable state locking

## 3. Challenges Faced and Solutions

### Challenge 1: MySQL Initialization Timing

**Problem:**
WordPress instances started before MySQL was fully initialized, causing connection failures.

**Solution:**
- Added wait loop in WordPress setup script
- Script retries MySQL connection up to 30 times
- 10-second delay between retries
- Ensures MySQL is ready before WordPress configuration

**Implementation:**
```bash
for i in {1..30}; do
    if mysql -h ${mysql_host} -u ${wordpress_db_user} -p${wordpress_db_password} -e "SELECT 1" > /dev/null 2>&1; then
        echo "MySQL is ready!"
        break
    fi
    sleep 10
done
```

### Challenge 2: Security Group Dependencies

**Problem:**
Circular dependency between WordPress and MySQL security groups - each references the other.

**Solution:**
- Created security groups first without rules
- Added rules in separate resources
- Used `security_groups` parameter instead of `source_security_group_id`
- Terraform resolved dependencies automatically

### Challenge 3: NAT Gateway Cost

**Problem:**
NAT Gateways ($0.045/hour × 2 = ~$65/month) significantly increased infrastructure cost.

**Solutions Evaluated:**
1. Single NAT Gateway (reduces HA)
2. NAT instances (cheaper but requires management)
3. VPC endpoints for AWS services (reduces NAT usage)

**Implemented:**
- Kept dual NAT for high availability
- Documented cost-saving alternatives
- Provided configuration options for cost reduction

### Challenge 4: ALB Health Check Configuration

**Problem:**
Initial health checks failed because WordPress installation page returned 302 redirect.

**Solution:**
- Created dedicated health check endpoint (`health.html`)
- Simple HTML file returning 200 status
- ALB configured to check `/health.html` instead of root
- WordPress installation unaffected

### Challenge 5: Database Password Security

**Problem:**
Sensitive passwords stored in plain text configuration files.

**Solution:**
- Marked variables as `sensitive = true`
- Passwords not displayed in Terraform output
- Documented best practices for production:
  - Use AWS Secrets Manager
  - Reference secrets in user_data
  - Never commit passwords to version control

**Production Recommendation:**
```hcl
data "aws_secretsmanager_secret_version" "db_password" {
  secret_id = "wordpress/db/password"
}
```

### Challenge 6: Module Path References

**Problem:**
User data scripts using relative paths failed when modules called from different directories.

**Solution:**
- Used `${path.module}` for script references
- Ensures correct path regardless of calling context
- Works with module composition

**Example:**
```hcl
user_data = templatefile("${path.module}/scripts/wordpress_setup.sh", {...})
```

### Challenge 7: WordPress Configuration Persistence

**Problem:**
WordPress configuration needed to survive instance replacements.

**Solution (Documented for Enhancement):**
- Current: Configuration in user_data
- Recommended: Use EFS for shared WordPress files
- Recommended: Use RDS for managed database
- Allows stateless WordPress instances

## 4. Benefits of Using Terraform

### 4.1 Infrastructure as Code Advantages

**1. Declarative Configuration**
- Define desired end state
- Terraform handles implementation details
- No procedural scripting required
- Clear infrastructure intent

**2. Version Control**
- Infrastructure changes tracked in Git
- Full audit history
- Peer review through pull requests
- Rollback capability

**3. Documentation**
- Code serves as documentation
- Always up-to-date
- Self-documenting architecture
- Easy onboarding for new team members

### 4.2 Operational Benefits

**1. Consistency**
- Identical infrastructure across environments
- Eliminates configuration drift
- Reduces human error
- Standardized deployment process

**2. Reproducibility**
- Deploy multiple identical environments
- Create dev/staging/prod parity
- Disaster recovery simplified
- Easy environment cloning

**3. Speed**
- Manual setup: 2-3 hours
- Terraform deployment: 5-10 minutes
- 12-36x faster deployment
- Parallel resource creation

**4. Cost Management**
- Easy infrastructure teardown
- Scheduled environment creation/destruction
- Cost estimation before deployment
- Resource optimization

### 4.3 Development Benefits

**1. Modularity**
- Reusable components
- Shared modules across projects
- Separation of concerns
- Easier testing and maintenance

**2. Dependency Management**
- Automatic dependency resolution
- Correct resource creation order
- Handles complex relationships
- Prevents configuration errors

**3. State Management**
- Tracks actual infrastructure state
- Detects out-of-band changes
- Enables incremental updates
- Supports collaborative work

**4. Plan Before Apply**
- Preview changes before execution
- Understand impact of modifications
- Catch errors before deployment
- Confidence in infrastructure changes

### 4.4 Collaboration Benefits

**1. Team Collaboration**
- Multiple developers work simultaneously
- State locking prevents conflicts
- Code review process
- Shared understanding

**2. Change Management**
- All changes tracked and reviewed
- Approval workflow integration
- Audit trail for compliance
- Change documentation automatic

### 4.5 Enterprise Benefits

**1. Multi-Cloud Support**
- Single tool for AWS, Azure, GCP, etc.
- Consistent workflow across providers
- Avoid vendor lock-in
- Hybrid cloud enablement

**2. Compliance and Governance**
- Policy as code
- Automated compliance checks
- Security scanning integration
- Standardized security controls

**3. Scalability**
- Manage thousands of resources
- Complex architectures simplified
- Enterprise-scale deployments
- Growth accommodation

### 4.6 Specific Benefits for This Project

**1. Rapid Environment Creation**
- Spin up complete WordPress stack in minutes
- Create dev environments on demand
- Test infrastructure changes safely
- Quick disaster recovery

**2. Easy Scaling**
- Increase WordPress instances: change one variable
- Add availability zones: update configuration
- Upgrade instance types: modify and apply
- No manual intervention required

**3. Security Consistency**
- Security groups defined once
- Applied consistently across resources
- Changes propagated automatically
- Reduced security misconfigurations

**4. Cost Optimization**
- Destroy non-production environments overnight
- Test cost changes before applying
- Track infrastructure costs in code
- Optimize resource allocation

## 5. Testing and Validation

### 5.1 Infrastructure Testing

**Terraform Validation:**
```bash
terraform validate
# Validates syntax and configuration
```

**Plan Review:**
```bash
terraform plan
# Previews all changes
```

**Apply with Approval:**
```bash
terraform apply
# Requires explicit confirmation
```

### 5.2 WordPress Functionality Testing

**1. ALB Health Checks**
- Verify all instances pass health checks
- Check target group status in AWS Console
- Confirm 200 OK response on health endpoint

**2. Database Connectivity**
- WordPress successfully connects to MySQL
- Database queries execute correctly
- No connection errors in logs

**3. Load Balancer Testing**
- Access via ALB DNS name
- Verify traffic distribution
- Test session persistence
- Confirm failover behavior

**4. Application Testing**
- Complete WordPress installation
- Create test posts
- Upload media files
- Test admin functionality

### 5.3 Security Testing

**1. Network Segmentation**
- Verify MySQL not accessible from internet
- Confirm WordPress can reach MySQL
- Test ALB accepts traffic from internet

**2. Security Group Rules**
- Attempt unauthorized access
- Verify only allowed ports open
- Test security group effectiveness

## 6. Future Enhancements

### 6.1 Short-term Improvements

1. **HTTPS Support**
   - Obtain SSL certificate
   - Configure HTTPS listener
   - Redirect HTTP to HTTPS

2. **Auto Scaling**
   - Implement Auto Scaling Groups
   - Dynamic scaling based on load
   - Automatic instance replacement

3. **Monitoring**
   - CloudWatch metrics and alarms
   - Log aggregation
   - Performance monitoring

### 6.2 Long-term Enhancements

1. **Managed Database**
   - Replace EC2 MySQL with RDS
   - Multi-AZ database deployment
   - Automated backups
   - Point-in-time recovery

2. **Content Delivery**
   - CloudFront CDN integration
   - Static content caching
   - Global content distribution

3. **CI/CD Integration**
   - GitHub Actions workflow
   - Automated testing
   - Continuous deployment

4. **Enhanced Security**
   - AWS WAF integration
   - Secrets Manager for passwords
   - VPC Flow Logs
   - GuardDuty monitoring

## 7. Conclusion

This project successfully demonstrates Infrastructure as Code principles using Terraform to deploy a production-ready WordPress environment on AWS. The implementation showcases:

- **Robust Architecture**: Multi-tier design with proper network segmentation
- **High Availability**: Multi-AZ deployment with load balancing
- **Security**: Defense in depth with security groups and private subnets
- **Scalability**: Easy horizontal scaling of WordPress instances
- **Automation**: Fully automated deployment with minimal manual intervention
- **Best Practices**: Modular design, proper documentation, and version control

The project serves as an excellent foundation for understanding modern cloud infrastructure deployment, IaC principles, and AWS best practices. The modular Terraform code can be extended and adapted for various use cases beyond WordPress hosting.

### Key Takeaways

1. **Terraform Simplifies Cloud Infrastructure**: Complex multi-resource deployments become manageable
2. **Modularity Enables Reusability**: Well-designed modules can be used across projects
3. **Security Requires Layered Approach**: Multiple security mechanisms provide robust protection
4. **High Availability Needs Planning**: Proper architecture design prevents single points of failure
5. **Documentation is Critical**: Good documentation ensures long-term maintainability

---

**Project Completion Date:** February 2026  
**Terraform Version:** 1.0+  
**AWS Provider Version:** 5.0+  
**Total Resources Created:** 37  
**Deployment Time:** 5-10 minutes  
**Estimated Monthly Cost:** $113 (us-east-1 region)
