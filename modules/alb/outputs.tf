output "alb_id" {
  description = "ID of the Application Load Balancer"
  value       = aws_lb.wordpress.id
}

output "alb_arn" {
  description = "ARN of the Application Load Balancer"
  value       = aws_lb.wordpress.arn
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = aws_lb.wordpress.dns_name
}

output "alb_zone_id" {
  description = "Zone ID of the Application Load Balancer"
  value       = aws_lb.wordpress.zone_id
}

output "target_group_arn" {
  description = "ARN of the target group"
  value       = aws_lb_target_group.wordpress.arn
}
