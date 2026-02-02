output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of public subnets"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of private subnets"
  value       = module.vpc.private_subnet_ids
}

output "wordpress_instance_ids" {
  description = "IDs of WordPress EC2 instances"
  value       = module.ec2.wordpress_instance_ids
}

output "wordpress_public_ips" {
  description = "Public IPs of WordPress instances"
  value       = module.ec2.wordpress_public_ips
}

output "mysql_instance_id" {
  description = "ID of MySQL EC2 instance"
  value       = module.ec2.mysql_instance_id
}

output "mysql_private_ip" {
  description = "Private IP of MySQL instance"
  value       = module.ec2.mysql_private_ip
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = module.alb.alb_dns_name
}

output "alb_zone_id" {
  description = "Zone ID of the Application Load Balancer"
  value       = module.alb.alb_zone_id
}

output "wordpress_url" {
  description = "URL to access WordPress application"
  value       = "http://${module.alb.alb_dns_name}"
}
