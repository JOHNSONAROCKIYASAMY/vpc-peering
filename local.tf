
locals {
  primary_user_data = <<EOF
#!/bin/bash

yum update -y
yum install httpd -y

systemctl start httpd
systemctl enable httpd

# Create simple HTML page
echo "<h1>Primary VPC Instance - ${var.primary}</h1>" > /var/www/html/index.html
echo "<p>Hostname: $(hostname)</p>" >> /var/www/html/index.html
echo "<p>Private IP: $(hostname -I)</p>" >> /var/www/html/index.html
EOF
  secondary_user_data = <<EOF
#!/bin/bash

yum update -y
yum install httpd -y

systemctl start httpd
systemctl enable httpd

echo "<h1>Secondary VPC Instance - ${var.secondary}</h1>" > /var/www/html/index.html
echo "<p>Hostname: $(hostname)</p>" >> /var/www/html/index.html
echo "<p>Private IP: $(hostname -I)</p>" >> /var/www/html/index.html
EOF
}