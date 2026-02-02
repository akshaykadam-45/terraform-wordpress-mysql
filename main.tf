terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
  
  default_tags {
    tags = {
      Project     = "WordPress-Infrastructure"
      ManagedBy   = "Terraform"
      Environment = var.environment
    }
  }
}

# VPC Module
module "vpc" {
  source = "./modules/vpc"

  vpc_cidr             = var.vpc_cidr
  environment          = var.environment
  availability_zones   = var.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
}

# Security Groups Module
module "security_groups" {
  source = "./modules/security-groups"

  vpc_id      = module.vpc.vpc_id
  environment = var.environment
  vpc_cidr    = var.vpc_cidr
}

# EC2 Instances Module
module "ec2" {
  source = "./modules/ec2"

  environment               = var.environment
  public_subnet_ids         = module.vpc.public_subnet_ids
  private_subnet_ids        = module.vpc.private_subnet_ids
  wordpress_sg_id           = module.security_groups.wordpress_sg_id
  mysql_sg_id               = module.security_groups.mysql_sg_id
  instance_type             = var.instance_type
  key_name                  = var.key_name
  mysql_root_password       = var.mysql_root_password
  wordpress_db_name         = var.wordpress_db_name
  wordpress_db_user         = var.wordpress_db_user
  wordpress_db_password     = var.wordpress_db_password
  wordpress_instance_count  = var.wordpress_instance_count
}

# Application Load Balancer Module
module "alb" {
  source = "./modules/alb"

  environment        = var.environment
  vpc_id             = module.vpc.vpc_id
  public_subnet_ids  = module.vpc.public_subnet_ids
  alb_sg_id          = module.security_groups.alb_sg_id
  wordpress_instances = module.ec2.wordpress_instance_ids
}
