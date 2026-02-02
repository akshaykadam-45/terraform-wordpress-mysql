#!/bin/bash
set -e

# Update system
yum update -y

# Install MySQL Server
yum install -y mysql-server

# Start and enable MySQL
systemctl start mysqld
systemctl enable mysqld

# Wait for MySQL to be ready
sleep 10

# Secure MySQL installation and create database
mysql -u root <<-EOF
-- Set root password
ALTER USER 'root'@'localhost' IDENTIFIED BY '${mysql_root_password}';
FLUSH PRIVILEGES;

-- Create WordPress database
CREATE DATABASE IF NOT EXISTS ${wordpress_db_name};

-- Create WordPress user and grant privileges
CREATE USER IF NOT EXISTS '${wordpress_db_user}'@'%' IDENTIFIED BY '${wordpress_db_password}';
GRANT ALL PRIVILEGES ON ${wordpress_db_name}.* TO '${wordpress_db_user}'@'%';
FLUSH PRIVILEGES;

-- Remove anonymous users
DELETE FROM mysql.user WHERE User='';

-- Remove test database
DROP DATABASE IF EXISTS test;
DELETE FROM mysql.db WHERE Db='test' OR Db='test\\_%';

FLUSH PRIVILEGES;
EOF

# Configure MySQL to listen on all interfaces
cat > /etc/my.cnf <<-EOF
[mysqld]
bind-address = 0.0.0.0
datadir=/var/lib/mysql
socket=/var/lib/mysql/mysql.sock
log-error=/var/log/mysqld.log
pid-file=/var/run/mysqld/mysqld.pid

# Performance settings
max_connections = 200
innodb_buffer_pool_size = 256M
EOF

# Restart MySQL to apply configuration
systemctl restart mysqld

# Log completion
echo "MySQL setup completed successfully" > /var/log/mysql-setup.log
