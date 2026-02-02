# Quick Deployment Guide

## Prerequisites Checklist

- [ ] Terraform installed (version 1.0+)
- [ ] AWS CLI configured with credentials
- [ ] AWS account with appropriate permissions
- [ ] (Optional) EC2 key pair created in AWS Console

## Step-by-Step Deployment

### 1. Prepare Configuration

```bash
# Navigate to project directory
cd terraform-wordpress-project

# Copy example variables file
cp terraform.tfvars.example terraform.tfvars

# Edit terraform.tfvars with your settings
nano terraform.tfvars  # or use your preferred editor
```

**Important variables to update:**
- `key_name`: Your EC2 key pair name (optional)
- `mysql_root_password`: Change to a strong password
- `wordpress_db_password`: Change to a strong password

### 2. Initialize Terraform

```bash
terraform init
```

**Expected output:**
```
Initializing modules...
Initializing the backend...
Initializing provider plugins...
Terraform has been successfully initialized!
```

### 3. Validate Configuration

```bash
terraform validate
```

**Expected output:**
```
Success! The configuration is valid.
```

### 4. Preview Changes

```bash
terraform plan
```

**Review the output:**
- Check number of resources to be created (~37 resources)
- Verify resource types and configurations
- Ensure no errors or warnings

### 5. Deploy Infrastructure

```bash
terraform apply
```

**Steps:**
1. Review the execution plan
2. Type `yes` when prompted
3. Wait 5-10 minutes for completion

**Successful deployment output:**
```
Apply complete! Resources: 37 added, 0 changed, 0 destroyed.

Outputs:

alb_dns_name = "dev-wordpress-alb-123456789.us-east-1.elb.amazonaws.com"
wordpress_url = "http://dev-wordpress-alb-123456789.us-east-1.elb.amazonaws.com"
...
```

### 6. Access WordPress

**Wait 2-3 minutes** for instances to fully initialize, then:

1. Copy the `wordpress_url` from Terraform output
2. Open in your web browser
3. You should see WordPress installation page

### 7. Complete WordPress Setup

1. Select your language
2. Click "Let's go!"
3. Create admin account:
   - Site Title: Your choice
   - Username: Your choice
   - Password: Strong password
   - Email: Your email
4. Click "Install WordPress"
5. Log in with your credentials

## Verification Checklist

After deployment, verify:

- [ ] Can access WordPress via ALB DNS name
- [ ] WordPress installation page appears
- [ ] Can complete WordPress setup
- [ ] Can create a test post
- [ ] Load balancer distributes traffic (check AWS Console)
- [ ] MySQL is not accessible from internet

## Common Issues

### Issue: "Error configuring the backend"
**Solution:** Run `terraform init` again

### Issue: "Insufficient permissions"
**Solution:** Check AWS credentials and IAM permissions

### Issue: "Can't access WordPress URL"
**Solution:** 
- Wait 5 minutes for instances to initialize
- Check security groups in AWS Console
- Verify instances are healthy in target group

### Issue: "WordPress database connection error"
**Solution:**
- Wait 10 minutes for MySQL initialization
- Check MySQL instance is running
- Verify security group allows connection

## Getting Help

1. Check logs on instances:
   ```bash
   ssh -i your-key.pem ec2-user@<instance-ip>
   cat /var/log/wordpress-setup.log
   cat /var/log/mysql-setup.log
   ```

2. View Terraform state:
   ```bash
   terraform show
   terraform output
   ```

3. Enable debug logging:
   ```bash
   export TF_LOG=DEBUG
   terraform apply
   ```

## Cleanup

To destroy all resources:

```bash
terraform destroy
```

**WARNING:** This permanently deletes all infrastructure!

Type `yes` to confirm destruction.

## Next Steps

After successful deployment:

1. Complete WordPress setup
2. Configure WordPress settings
3. Install themes and plugins
4. Create content
5. Consider implementing:
   - HTTPS with SSL certificate
   - Automated backups
   - Monitoring and alerts
   - Additional security hardening

## Support Resources

- README.md - Comprehensive documentation
- PROJECT_REPORT.md - Detailed project report
- AWS Console - Visual infrastructure verification
- Terraform Documentation - https://www.terraform.io/docs
