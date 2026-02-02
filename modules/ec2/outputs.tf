output "wordpress_instance_ids" {
  description = "IDs of WordPress EC2 instances"
  value       = aws_instance.wordpress[*].id
}

output "wordpress_public_ips" {
  description = "Public IPs of WordPress instances"
  value       = aws_instance.wordpress[*].public_ip
}

output "wordpress_private_ips" {
  description = "Private IPs of WordPress instances"
  value       = aws_instance.wordpress[*].private_ip
}

output "mysql_instance_id" {
  description = "ID of MySQL EC2 instance"
  value       = aws_instance.mysql.id
}

output "mysql_private_ip" {
  description = "Private IP of MySQL instance"
  value       = aws_instance.mysql.private_ip
}
