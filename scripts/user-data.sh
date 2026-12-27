#!/bin/bash
# EC2 User Data Bootstrap Script - High Availability Web Application
yum update -y
yum install -y httpd
systemctl start httpd
systemctl enable httpd
echo "<h1>High Availability Web App - Served from: $(hostname -f)</h1>" > /var/www/html/index.html
