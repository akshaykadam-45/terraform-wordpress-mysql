#!/bin/bash
set -e

# Update system
yum update -y

# Install Apache, PHP, and required extensions
yum install -y httpd
amazon-linux-extras install -y php7.4

yum install -y \
    php-mysqlnd \
    php-gd \
    php-xml \
    php-mbstring \
    php-json \
    mysql

# Start and enable Apache
systemctl start httpd
systemctl enable httpd

# Download and install WordPress
cd /tmp
wget https://wordpress.org/latest.tar.gz
tar -xzf latest.tar.gz
cp -r wordpress/* /var/www/html/

# Set proper permissions
chown -R apache:apache /var/www/html
chmod -R 755 /var/www/html

# Wait for MySQL to be available
echo "Waiting for MySQL server to be ready..."
for i in {1..30}; do
    if mysql -h ${mysql_host} -u ${wordpress_db_user} -p${wordpress_db_password} -e "SELECT 1" > /dev/null 2>&1; then
        echo "MySQL is ready!"
        break
    fi
    echo "Attempt $i: MySQL not ready yet, waiting..."
    sleep 10
done

# Create WordPress configuration
cat > /var/www/html/wp-config.php <<-'EOF'
<?php
define('DB_NAME', '${wordpress_db_name}');
define('DB_USER', '${wordpress_db_user}');
define('DB_PASSWORD', '${wordpress_db_password}');
define('DB_HOST', '${mysql_host}');
define('DB_CHARSET', 'utf8mb4');
define('DB_COLLATE', '');

define('AUTH_KEY',         'put your unique phrase here');
define('SECURE_AUTH_KEY',  'put your unique phrase here');
define('LOGGED_IN_KEY',    'put your unique phrase here');
define('NONCE_KEY',        'put your unique phrase here');
define('AUTH_SALT',        'put your unique phrase here');
define('SECURE_AUTH_SALT', 'put your unique phrase here');
define('LOGGED_IN_SALT',   'put your unique phrase here');
define('NONCE_SALT',       'put your unique phrase here');

$table_prefix = 'wp_';

define('WP_DEBUG', false);

if ( ! defined( 'ABSPATH' ) ) {
    define( 'ABSPATH', __DIR__ . '/' );
}

require_once ABSPATH . 'wp-settings.php';
EOF

# Set proper permissions for wp-config.php
chown apache:apache /var/www/html/wp-config.php
chmod 640 /var/www/html/wp-config.php

# Configure Apache for WordPress
cat > /etc/httpd/conf.d/wordpress.conf <<-'EOF'
<Directory /var/www/html>
    Options Indexes FollowSymLinks
    AllowOverride All
    Require all granted
</Directory>
EOF

# Enable mod_rewrite
sed -i 's/AllowOverride None/AllowOverride All/g' /etc/httpd/conf/httpd.conf

# Restart Apache
systemctl restart httpd

# Create a simple health check page
cat > /var/www/html/health.html <<-'EOF'
<!DOCTYPE html>
<html>
<head><title>Health Check</title></head>
<body><h1>OK</h1></body>
</html>
EOF

# Log completion
echo "WordPress setup completed successfully" > /var/log/wordpress-setup.log
echo "MySQL Host: ${mysql_host}" >> /var/log/wordpress-setup.log
