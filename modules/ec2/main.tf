# Get latest Amazon Linux 2 AMI
data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# MySQL Instance (Private Subnet)
resource "aws_instance" "mysql" {
  ami                    = data.aws_ami.amazon_linux_2.id
  instance_type          = var.instance_type
  subnet_id              = var.private_subnet_ids[0]
  vpc_security_group_ids = [var.mysql_sg_id]
  key_name               = var.key_name != "" ? var.key_name : null

  user_data = templatefile("${path.module}/scripts/mysql_setup.sh", {
    mysql_root_password = var.mysql_root_password
    wordpress_db_name   = var.wordpress_db_name
    wordpress_db_user   = var.wordpress_db_user
    wordpress_db_password = var.wordpress_db_password
  })

  tags = {
    Name = "${var.environment}-mysql-server"
    Role = "Database"
  }

  root_block_device {
    volume_size           = 20
    volume_type           = "gp3"
    delete_on_termination = true
  }
}

# WordPress Instances (Public Subnets)
resource "aws_instance" "wordpress" {
  count                  = var.wordpress_instance_count
  ami                    = data.aws_ami.amazon_linux_2.id
  instance_type          = var.instance_type
  subnet_id              = var.public_subnet_ids[count.index % length(var.public_subnet_ids)]
  vpc_security_group_ids = [var.wordpress_sg_id]
  key_name               = var.key_name != "" ? var.key_name : null

  user_data = templatefile("${path.module}/scripts/wordpress_setup.sh", {
    mysql_host            = aws_instance.mysql.private_ip
    wordpress_db_name     = var.wordpress_db_name
    wordpress_db_user     = var.wordpress_db_user
    wordpress_db_password = var.wordpress_db_password
  })

  tags = {
    Name = "${var.environment}-wordpress-${count.index + 1}"
    Role = "WebServer"
  }

  root_block_device {
    volume_size           = 20
    volume_type           = "gp3"
    delete_on_termination = true
  }

  depends_on = [aws_instance.mysql]
}
