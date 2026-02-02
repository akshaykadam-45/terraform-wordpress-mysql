# Terraform Commands Reference

## Essential Commands

### Initialize Working Directory
```bash
terraform init
```
**Purpose:** Prepare working directory for Terraform operations
**Actions:**
- Download provider plugins (AWS)
- Initialize backend configuration
- Install required modules
- Create .terraform directory

**When to use:** 
- First time setting up project
- After adding new providers or modules
- After cloning repository

---

### Validate Configuration
```bash
terraform validate
```
**Purpose:** Check configuration syntax and validity
**Actions:**
- Validates Terraform files syntax
- Checks for configuration errors
- Verifies resource references
- Does NOT check credentials or API access

**When to use:**
- Before planning or applying
- During development
- In CI/CD pipelines

---

### Format Code
```bash
terraform fmt
```
**Purpose:** Reformat Terraform files to canonical style
**Options:**
```bash
terraform fmt -recursive    # Format all files in subdirectories
terraform fmt -check        # Check if files need formatting
terraform fmt -diff         # Show formatting differences
```

---

### Preview Changes (Plan)
```bash
terraform plan
```
**Purpose:** Show execution plan without making changes
**Actions:**
- Compares current state with configuration
- Shows resources to be created/modified/destroyed
- Calculates dependencies
- Validates provider credentials

**Options:**
```bash
terraform plan -out=plan.tfplan    # Save plan to file
terraform plan -target=module.vpc  # Plan specific resource
terraform plan -var="key=value"    # Override variable
```

**When to use:**
- Before applying changes
- To review infrastructure changes
- In approval workflows

---

### Apply Changes
```bash
terraform apply
```
**Purpose:** Create or update infrastructure
**Actions:**
- Shows execution plan
- Prompts for confirmation
- Creates/modifies/destroys resources
- Updates state file

**Options:**
```bash
terraform apply -auto-approve              # Skip confirmation
terraform apply plan.tfplan                # Apply saved plan
terraform apply -target=module.ec2         # Apply specific resource
terraform apply -var-file="custom.tfvars"  # Use specific variables file
```

**When to use:**
- To deploy infrastructure
- To update existing resources
- After reviewing plan

---

### Show Current State
```bash
terraform show
```
**Purpose:** Display current state or saved plan
**Actions:**
- Shows all resources in state
- Displays resource attributes
- Can show saved plan files

**Options:**
```bash
terraform show plan.tfplan         # Show saved plan
terraform show -json              # Output as JSON
```

---

### Destroy Infrastructure
```bash
terraform destroy
```
**Purpose:** Destroy all managed infrastructure
**Actions:**
- Shows destruction plan
- Prompts for confirmation
- Deletes all resources in reverse dependency order
- Updates state file

**Options:**
```bash
terraform destroy -auto-approve           # Skip confirmation
terraform destroy -target=module.ec2      # Destroy specific resource
```

**⚠️ WARNING:** This permanently deletes all infrastructure!

---

## State Management Commands

### List Resources in State
```bash
terraform state list
```
**Output example:**
```
module.vpc.aws_vpc.main
module.vpc.aws_subnet.public[0]
module.ec2.aws_instance.wordpress[0]
```

---

### Show Resource Details
```bash
terraform state show <resource-address>
```
**Example:**
```bash
terraform state show module.ec2.aws_instance.wordpress[0]
```

---

### Remove Resource from State
```bash
terraform state rm <resource-address>
```
**Purpose:** Remove resource from state without destroying it
**Use case:** Resource managed manually or moved to different state

---

### Move Resource in State
```bash
terraform state mv <source> <destination>
```
**Example:**
```bash
terraform state mv module.old.aws_instance.web module.new.aws_instance.web
```

---

### Refresh State
```bash
terraform refresh
```
**Purpose:** Update state file with real infrastructure
**Note:** Deprecated in favor of `terraform apply -refresh-only`

---

## Output Commands

### Show All Outputs
```bash
terraform output
```
**Purpose:** Display all output values

---

### Show Specific Output
```bash
terraform output <output-name>
```
**Example:**
```bash
terraform output alb_dns_name
```

---

### Output as JSON
```bash
terraform output -json
```
**Purpose:** Get outputs in JSON format for scripting

---

## Workspace Commands

### List Workspaces
```bash
terraform workspace list
```

---

### Create New Workspace
```bash
terraform workspace new <name>
```
**Example:**
```bash
terraform workspace new staging
```

---

### Switch Workspace
```bash
terraform workspace select <name>
```
**Example:**
```bash
terraform workspace select production
```

---

### Delete Workspace
```bash
terraform workspace delete <name>
```

---

## Advanced Commands

### Import Existing Resources
```bash
terraform import <resource-address> <resource-id>
```
**Example:**
```bash
terraform import aws_instance.wordpress i-1234567890abcdef0
```
**Purpose:** Bring existing infrastructure under Terraform management

---

### Taint Resource (Mark for Replacement)
```bash
terraform taint <resource-address>
```
**Example:**
```bash
terraform taint module.ec2.aws_instance.wordpress[0]
```
**Purpose:** Force resource recreation on next apply

---

### Untaint Resource
```bash
terraform untaint <resource-address>
```

---

### Get Provider Information
```bash
terraform providers
```
**Purpose:** Show required providers and their versions

---

### Lock Provider Versions
```bash
terraform providers lock
```
**Purpose:** Generate dependency lock file

---

### Create Dependency Graph
```bash
terraform graph | dot -Tpng > graph.png
```
**Requirements:** Graphviz installed
**Purpose:** Visualize resource dependencies

---

## Debugging Commands

### Enable Debug Logging
```bash
export TF_LOG=DEBUG
terraform apply
```

**Log levels:**
- `TRACE` - Most verbose
- `DEBUG` - Detailed information
- `INFO` - General information
- `WARN` - Warnings
- `ERROR` - Errors only

---

### Log to File
```bash
export TF_LOG=DEBUG
export TF_LOG_PATH=./terraform.log
terraform apply
```

---

### Disable Logging
```bash
unset TF_LOG
unset TF_LOG_PATH
```

---

## Project-Specific Commands

### Full Deployment Workflow
```bash
# 1. Initialize
terraform init

# 2. Validate
terraform validate

# 3. Format (optional)
terraform fmt -recursive

# 4. Plan
terraform plan -out=plan.tfplan

# 5. Review plan, then apply
terraform apply plan.tfplan

# 6. View outputs
terraform output
```

---

### Deployment with Custom Variables
```bash
# Create custom tfvars file
cp terraform.tfvars.example terraform.tfvars
nano terraform.tfvars

# Apply with custom file
terraform apply -var-file="terraform.tfvars"
```

---

### Update Specific Module
```bash
# Plan changes for specific module
terraform plan -target=module.ec2

# Apply changes to specific module
terraform apply -target=module.ec2
```

---

### Scale WordPress Instances
```bash
# Update terraform.tfvars
# wordpress_instance_count = 4

# Apply changes
terraform apply
```

---

### Quick Destruction (Development Only)
```bash
terraform destroy -auto-approve
```
**⚠️ Use only in development environments!**

---

## Troubleshooting Commands

### Check Resource Status
```bash
# List all resources
terraform state list

# Show specific resource
terraform state show module.ec2.aws_instance.wordpress[0]
```

---

### Verify Configuration
```bash
# Validate syntax
terraform validate

# Check formatting
terraform fmt -check -recursive

# Plan without applying
terraform plan
```

---

### Fix State Issues
```bash
# Refresh state from actual infrastructure
terraform apply -refresh-only

# Remove problematic resource
terraform state rm <resource>

# Re-import if needed
terraform import <resource> <id>
```

---

### Check Provider Credentials
```bash
# Test AWS credentials
aws sts get-caller-identity

# Verify Terraform can access AWS
terraform plan
```

---

## Best Practices

### Before Making Changes
1. Always run `terraform plan` first
2. Review the execution plan carefully
3. Understand what will change
4. Have backups of critical data

### Version Control
```bash
# Format code before committing
terraform fmt -recursive

# Validate before pushing
terraform validate

# Don't commit sensitive files
# (already in .gitignore)
```

### State File Management
- Never edit state files manually
- Use state commands for modifications
- Consider remote state for teams
- Enable state locking

### Variable Management
- Use terraform.tfvars for customization
- Don't commit sensitive variables
- Use environment variables for secrets
- Consider using Terraform Cloud for variables

---

## Quick Reference Table

| Command | Purpose | Destructive? |
|---------|---------|--------------|
| `init` | Initialize project | No |
| `validate` | Check syntax | No |
| `fmt` | Format code | No |
| `plan` | Preview changes | No |
| `apply` | Create/update resources | Yes |
| `destroy` | Delete all resources | Yes |
| `output` | Show outputs | No |
| `show` | Display state/plan | No |
| `state list` | List resources | No |
| `state show` | Show resource details | No |
| `state rm` | Remove from state | Yes |
| `import` | Add existing resource | No |
| `taint` | Mark for recreation | Yes |

---

## Common Workflows

### Deploy New Infrastructure
```bash
terraform init
terraform plan
terraform apply
```

### Update Existing Infrastructure
```bash
terraform plan
terraform apply
```

### Add New Resources
```bash
# Edit .tf files
terraform plan
terraform apply
```

### Scale Resources
```bash
# Update variables
terraform plan
terraform apply
```

### Troubleshoot Issues
```bash
terraform validate
terraform plan
export TF_LOG=DEBUG
terraform apply
```

### Clean Up
```bash
terraform destroy
```

---

## Environment Variables

### AWS Credentials
```bash
export AWS_ACCESS_KEY_ID="your-access-key"
export AWS_SECRET_ACCESS_KEY="your-secret-key"
export AWS_DEFAULT_REGION="us-east-1"
```

### Terraform Variables
```bash
export TF_VAR_instance_type="t2.medium"
export TF_VAR_environment="production"
```

### Logging
```bash
export TF_LOG=DEBUG
export TF_LOG_PATH="./terraform.log"
```

---

## Tips and Tricks

### Speed Up Plans
```bash
terraform plan -target=module.specific_module
```

### Save Plan for Later
```bash
terraform plan -out=changes.tfplan
terraform apply changes.tfplan
```

### Output as JSON for Scripts
```bash
terraform output -json | jq '.alb_dns_name.value'
```

### Parallel Resource Creation
```bash
terraform apply -parallelism=20  # Default is 10
```

### Dry Run Destroy
```bash
terraform plan -destroy
```

---

## Help Commands

### General Help
```bash
terraform help
terraform -help
terraform --help
```

### Command-Specific Help
```bash
terraform apply -help
terraform plan --help
```

### Version Information
```bash
terraform version
terraform -version
```

---

## Integration with Other Tools

### With Git Hooks
```bash
# pre-commit hook
#!/bin/bash
terraform fmt -check -recursive
terraform validate
```

### With CI/CD
```bash
# In CI pipeline
terraform init -input=false
terraform plan -input=false -out=plan.tfplan
terraform apply -input=false plan.tfplan
```

### With Makefiles
```makefile
.PHONY: init plan apply destroy

init:
    terraform init

plan:
    terraform plan

apply:
    terraform apply -auto-approve

destroy:
    terraform destroy -auto-approve
```

---

**Remember:** Always test in development before applying to production!
