provider "aws" {
  region = "eu-west-1"
}

# VPC configuration
resource "aws_vpc" "samendez_vpc" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "samendez_vpc"
  }
}

# Subnet configuration
resource "aws_subnet" "samendez_public_subnet" {
  vpc_id                  = aws_vpc.samendez_vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true

  tags = {
    Name = "samendez_public_Subnet"
  }
}

# Internet Gateway configuration
resource "aws_internet_gateway" "samendez_igw" {
  vpc_id = aws_vpc.samendez_vpc.id

  tags = {
    Name = "samendez_igw"
  }
}

# Route table configuration
resource "aws_route_table" "samendez_public_RT" {
  vpc_id = aws_vpc.samendez_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.samendez_igw.id
  }

  tags = {
    Name = "samendez_public_RT"
  }
}

# Association of the subnet with the route table
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.samendez_public_subnet.id
  route_table_id = aws_route_table.samendez_public_RT.id
}

# Security group for web and SSH access
resource "aws_security_group" "web_and_ssh_access" {
  name   = "web-and-ssh-access-sg"
  vpc_id = aws_vpc.samendez_vpc.id

  # Ingress rule for HTTP
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Ingress rule for SSH
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Egress rule to allow all outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "samendez_webserver" {
  ami                    = "ami-0bc691261a82b32bc" 
  instance_type          = "t2.micro"
  subnet_id              = aws_subnet.samendez_public_subnet.id
  vpc_security_group_ids = [aws_security_group.web_and_ssh_access.id]
  key_name               = data.aws_key_pair.selected_key_pair.key_name

  depends_on = [
    aws_security_group.web_and_ssh_access,
  ]

  connection {
    type        = "ssh"
    user        = "ubuntu"
    private_key = file("~/Downloads/linux-key.pem")
    host        = self.public_ip
  }
  
  # Step 1: Upload the app and HTML files
  provisioner "file" {
    source      = "index.html"
    destination = "/home/ubuntu/index.html"
  }
  
  provisioner "file" {
    source      = "app.py"
    destination = "/home/ubuntu/app.py"
  }

  provisioner "file" {
    source      = "app.sh"
    destination = "/home/ubuntu/app.sh"
  }

  # Step 2: Run the script as the 'ubuntu' user
  provisioner "remote-exec" {
    inline = [
      "bash /home/ubuntu/app.sh",
    ]
  }

  tags = {
    Name = "samendez-WebServer"
  }
}