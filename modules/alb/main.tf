# Application Load Balancer
resource "aws_lb" "wordpress" {
  name               = "${var.environment}-wordpress-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.alb_sg_id]
  subnets            = var.public_subnet_ids

  enable_deletion_protection = false
  enable_http2              = true
  enable_cross_zone_load_balancing = true

  tags = {
    Name = "${var.environment}-wordpress-alb"
  }
}

# Target Group
resource "aws_lb_target_group" "wordpress" {
  name     = "${var.environment}-wordpress-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    enabled             = true
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 5
    interval            = 30
    path                = "/health.html"
    protocol            = "HTTP"
    matcher             = "200"
  }

  deregistration_delay = 30

  stickiness {
    type            = "lb_cookie"
    cookie_duration = 86400
    enabled         = true
  }

  tags = {
    Name = "${var.environment}-wordpress-tg"
  }
}

# Register WordPress instances with Target Group
resource "aws_lb_target_group_attachment" "wordpress" {
  count            = length(var.wordpress_instances)
  target_group_arn = aws_lb_target_group.wordpress.arn
  target_id        = var.wordpress_instances[count.index]
  port             = 80
}

# Listener for HTTP
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.wordpress.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.wordpress.arn
  }
}

# Optional: HTTPS Listener (requires SSL certificate)
# Uncomment and configure if you have an SSL certificate
# resource "aws_lb_listener" "https" {
#   load_balancer_arn = aws_lb.wordpress.arn
#   port              = 443
#   protocol          = "HTTPS"
#   ssl_policy        = "ELBSecurityPolicy-2016-08"
#   certificate_arn   = var.certificate_arn
#
#   default_action {
#     type             = "forward"
#     target_group_arn = aws_lb_target_group.wordpress.arn
#   }
# }
