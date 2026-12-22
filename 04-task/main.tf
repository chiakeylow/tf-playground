terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "ap-southeast-1"
}

resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "terraform-practice-vpc"
  }
}


resource "aws_subnet" "main" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "ap-southeast-1a"
  tags = {
    Name = "terraform-public-subnet"
  }
}
resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "terraform-igw"
  }
}



resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }

  tags = {
    Name = "terraform-public-rt"
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.main.id
  route_table_id = aws_route_table.public.id
}
data "aws_ec2_managed_prefix_list" "eic" {
  name = "com.amazonaws.ap-southeast-1.ec2-instance-connect"
}

resource "aws_security_group" "web_sg" {
  name        = "terraform-web-sg"
  description = "Allow SSH and HTTP traffic"
  vpc_id      = aws_vpc.main.id

  # Allow SSH from anywhere
  ingress {
    description     = "Allow SSH from EC2 Instance Connect"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    prefix_list_ids = [data.aws_ec2_managed_prefix_list.eic.id]
  }

  # Allow HTTP from anywhere
  ingress {
    description = "Allow HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow all outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "terraform-web-sg"
  }
}


data "aws_ssm_parameter" "amazon_linux" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-6.1-x86_64"
}
resource "aws_instance" "web" {
  #   ami           = data.aws_ami.amazon_linux.id #
  ami           = data.aws_ssm_parameter.amazon_linux.value
  instance_type = "t3.micro"

  associate_public_ip_address = true
  user_data_replace_on_change = true

  subnet_id              = aws_subnet.main.id
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  # Install Nginx automatically
  user_data = <<-EOF
    #!/bin/bash

    # Stop execution if any command fails
    set -euxo pipefail

    # Save installation logs
    exec > >(tee /var/log/user-data.log) 2>&1

    echo "Starting Nginx installation..."

    # Update packages
    dnf update -y

    # Install Nginx
    dnf install -y nginx

    # Enable and start Nginx
    systemctl enable --now nginx

    # Create website homepage
    cat > /usr/share/nginx/html/index.html <<'HTML'
    <h1>Hello! Nginx deployed using Terraform!</h1>
    HTML

    echo "Nginx installation completed successfully!"
  EOF

  tags = {
    Name = "terraform-web-server"
  }
}