variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "List of availability zones"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets"
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "key_name" {
  description = "SSH key pair name"
  type        = string
  default     = ""  # You'll need to create this in AWS console
}

variable "wordpress_instance_count" {
  description = "Number of WordPress instances"
  type        = number
  default     = 2
}

variable "mysql_root_password" {
  description = "MySQL root password"
  type        = string
  sensitive   = true
  default     = "RootPass123!"  # Change this in production
}

variable "wordpress_db_name" {
  description = "WordPress database name"
  type        = string
  default     = "wordpress_db"
}

variable "wordpress_db_user" {
  description = "WordPress database user"
  type        = string
  default     = "wp_user"
}

variable "wordpress_db_password" {
  description = "WordPress database password"
  type        = string
  sensitive   = true
  default     = "WpPass123!"  # Change this in production
}
