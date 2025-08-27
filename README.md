## Terraform and Flask Deployment
This repository contains the infrastructure as code (IaC) for deploying a simple Flask web application to an AWS EC2 instance using Terraform. The setup uses Apache as a reverse proxy with mod_wsgi to serve the Flask application.

#### 🚀 Application Overview
The Flask application is a simple tracking website. It is a Python-based web server that renders a basic HTML page displaying the message "Welcome to Samendez Tracking Website". This application is designed to be a foundational starting point for a more complex web service.

#### 🛠️ Prerequisites
To deploy this infrastructure, you will need the following tools and resources:

 **Terraform :** An IaC tool to provision and manage your AWS resources.

**AWS Account :** An Amazon Web Services account with the necessary permissions to create EC2 instances, VPCs, subnets, and security groups.

**SSH Key Pair :** An SSH key pair in your AWS account to securely connect to the EC2 instance. The main.tf file is configured to use a key named linux-key.pem located in your local ~/Downloads folder.

#### 📂 Repository Files
  : This project consists of the following key files:

**main.tf :** The core Terraform configuration file. It defines the entire AWS infrastructure, including the VPC, subnet, internet gateway, security group, and the EC2 instance itself. It also handles the provisioning by uploading the necessary files and executing the shell script on the instance.

**app.sh :** A shell script that is executed on the EC2 instance by Terraform. It automates the entire software setup process, including:

Installing Apache, Python, and mod_wsgi.

Creating a Python virtual environment.

Installing Flask and Gunicorn.

Moving the application files to their correct locations on the server.

Configuring Apache to serve the Flask application using mod_wsgi.

**app.py :** The main Flask application file. It defines the web application and its routes.

index.html: The HTML template for the website.

#### 🚀 Deployment
Follow these steps to deploy the application to your AWS account.

Initialize Terraform: Open your terminal in the repository directory and run the following command to download the necessary plugins:

terraform init

Review the plan: To see exactly what resources Terraform will create, run:

terraform plan

Apply the configuration: To create the infrastructure and deploy the application, run:

terraform apply

Type yes when prompted to confirm the deployment.

Access the Website: Once the deployment is complete, Terraform will output the public IP address of your EC2 instance. Navigate to this IP address in your web browser to view your website.

#### 🐛 Troubleshooting the Deployment
This project faced several common but difficult deployment errors. This section documents the challenges encountered and the solutions that led to a successful deployment.

***1 .. Port Conflict and Permissions***
Problem: Initially, we attempted to run the Flask application directly on port 80.

Symptom: The web page was not accessible, and the server was down.

Cause: Ports below 1024, such as port 80, are considered privileged ports on Linux systems. Our initial attempt to run the app as the ubuntu user failed due to a lack of permissions.

Solution: We adopted the reverse proxy pattern. Apache, which runs as root, listens on port 80 and forwards requests to the Flask app, which runs on an unexposed port (e.g., 5000) under the non-root ubuntu user.

***2 .. Permissions and User Mismatch***
Problem: The Python virtual environment was not created correctly, causing subsequent installation commands to fail.

Symptom: When trying to manually activate the virtual environment via SSH, the error .../bin/activate: No such file or directory was shown.

Cause: The remote-exec provisioner in main.tf was initially configured to run the app.sh script with sudo (sudo bash /home/ubuntu/app.sh). This caused the virtual environment to be created in the root user's home directory (/root/my-venv) instead of the ubuntu user's (/home/ubuntu/my-venv).

Solution: The remote-exec provisioner was changed to run the script as the ubuntu user without sudo (bash /home/ubuntu/app.sh). This ensured the virtual environment was created in the correct location with the right ownership.

**3 .. ModuleNotFoundError**
Problem: After resolving the permissions issues, the Apache server returned an Internal Server Error even though it was running.

Symptom: The Apache error logs showed ModuleNotFoundError: No module named 'app'.

Cause: The mod_wsgi module, which connects Apache to your Python app, could not find your Flask application file (app.py). It was not correctly configured to look for Python modules within the virtual environment.

Solution: We updated the app.sh script to explicitly tell mod_wsgi the path to the virtual environment's site-packages directory using the python-home directive in the Apache VirtualHost configuration. This ensures that all Python packages, including Flask, are discoverable by the web server.

### 🖼️ View the Architectural Diagram

For a detailed, interactive view of the project's architecture, please open the diagram in your browser.

[**Click here to view the live diagram**](index.html)