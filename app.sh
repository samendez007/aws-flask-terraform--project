#!/bin/bash

# Update package lists and install dependencies
sudo apt-get update -y
sudo apt-get install -y python3-pip python3-venv apache2 libapache2-mod-wsgi-py3

# Create a virtual environment and activate it
python3 -m venv ~/my-venv
source ~/my-venv/bin/activate

# Install Flask and Gunicorn in the virtual environment
pip install Flask gunicorn

# Create the directory structure for the Flask app
sudo mkdir -p /var/www/myflaskapp/templates

# Move the uploaded files to the app directory
sudo mv /home/ubuntu/index.html /var/www/myflaskapp/templates/index.html
sudo mv /home/ubuntu/app.py /var/www/myflaskapp/app.py

# Change ownership of the app directory to the ubuntu user
sudo chown -R ubuntu:ubuntu /var/www/myflaskapp
sudo chmod -R 755 /var/www/myflaskapp

# Create the WSGI file for Apache to use
echo "
import sys
import os

# Set the path to the virtual environment's site-packages
sys.path.insert(0, '/var/www/myflaskapp')
sys.path.insert(0, '/home/ubuntu/my-venv/lib/python3.10/site-packages')

from app import app as application
" | sudo tee /var/www/myflaskapp/app.wsgi

# Create the Apache Virtual Host configuration for the Flask app
echo "
<VirtualHost *:80>
    ServerName localhost
    
    # Set the path to the virtual environment's site-packages
    WSGIDaemonProcess myflaskapp user=ubuntu group=ubuntu threads=5 python-home=/home/ubuntu/my-venv

    WSGIProcessGroup myflaskapp
    WSGIScriptAlias / /var/www/myflaskapp/app.wsgi

    <Directory /var/www/myflaskapp>
        WSGIProcessGroup myflaskapp
        WSGIApplicationGroup %{GLOBAL}
        Require all granted
    </Directory>

    ErrorLog \${APACHE_LOG_DIR}/error.log
    CustomLog \${APACHE_LOG_DIR}/access.log combined
</VirtualHost>
" | sudo tee /etc/apache2/sites-available/myflaskapp.conf

# Enable Apache modules and your Flask configuration
sudo a2enmod proxy proxy_http
sudo a2ensite myflaskapp.conf
sudo a2dissite 000-default.conf

# Restart Apache to apply the new configuration
sudo systemctl restart apache2