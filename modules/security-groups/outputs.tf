output "alb_sg_id" {
  description = "ID of ALB security group"
  value       = aws_security_group.alb.id
}

output "wordpress_sg_id" {
  description = "ID of WordPress security group"
  value       = aws_security_group.wordpress.id
}

output "mysql_sg_id" {
  description = "ID of MySQL security group"
  value       = aws_security_group.mysql.id
}
