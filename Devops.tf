terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.32.1"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

# VPC 

resource "aws_vpc" "Devops_VPC" {
  cidr_block           = "171.0.0.0/16"
  instance_tenancy     = "default"
  enable_dns_hostnames = true

  tags = {
    Name = "Devops_VPC"
  }
}

# Subnets 

resource "aws_subnet" "Devops_SUB1" {
  vpc_id                  = aws_vpc.Devops_VPC.id
  cidr_block              = "171.0.0.0/17"
  availability_zone       = "ap-south-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "Devops_SUB1"
  }
}

resource "aws_subnet" "Devops_SUB2" {
  vpc_id            = aws_vpc.Devops_VPC.id
  cidr_block        = "171.0.128.0/18"
  availability_zone = "ap-south-1b"

  tags = {
    Name = "Devops_SUB2"
  }
}

resource "aws_subnet" "Devops_SUB3" {
  vpc_id            = aws_vpc.Devops_VPC.id
  cidr_block        = "171.0.192.0/27"
  availability_zone = "ap-south-1c"

  tags = {
    Name = "Devops_SUB3"
  }
}

# Internet Gateway

resource "aws_internet_gateway" "Devops_IGW" {
  vpc_id = aws_vpc.Devops_VPC.id

  tags = {
    Name = "Devops_IGW"
  }
}

# Route Table

resource "aws_route_table" "Devops_RT" {
  vpc_id = aws_vpc.Devops_VPC.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.Devops_IGW.id
  }

  tags = {
    Name = "Devops_RT"
  }
}

resource "aws_route_table_association" "Devops_RTA" {
  subnet_id      = aws_subnet.Devops_SUB1.id
  route_table_id = aws_route_table.Devops_RT.id
}

# Security Group 

resource "aws_security_group" "Devops_SG" {
  name   = "Devops_SG"
  vpc_id = aws_vpc.Devops_VPC.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "Devops_SG"
  }
}

# Key Pair

resource "aws_key_pair" "Devops_KEY" {
  key_name   = "Devops_key"
  public_key = file("ashpak.pub")
}

# EC2 Instance

resource "aws_instance" "Devops_Instance" {
  ami                    = "ami-019715e0d74f695be"
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.Devops_SUB1.id
  vpc_security_group_ids = [aws_security_group.Devops_SG.id]
  key_name               = aws_key_pair.Devops_KEY.key_name
  user_data              = file("web.sh")

  tags = {
    Name = "Devops_Instance"
  }
}

# Outputs 

output "Public_IP" {
  value = aws_instance.Devops_Instance.public_ip
}

output "Public_DNS" {
  value = aws_instance.Devops_Instance.public_dns
}
