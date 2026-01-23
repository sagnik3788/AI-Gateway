# ============================================
# OpenTofu Demo - EC2 Instance
# ============================================
# Simple demo for GitOps drift detection on EC2

terraform {
  required_version = ">= 1.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "eu-central-1"
}

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# ============================================
# EC2 INSTANCE
# ============================================
resource "aws_instance" "demo" {
  ami           = "ami-0c7217cdde317cfec" # Amazon Linux 2 in us-east-1
  instance_type = "t2.micro"
  subnet_id     = data.aws_subnets.default.ids[0]

  tags = {
    Name        = "PipeCD Demo EC2"
    ManagedBy   = "OpenTofu-GitOps"
    Environment = "demo"
  }
}

# ============================================
# EC2 INSTANCE
# ============================================
resource "aws_instance" "demo" {
  ami           = "ami-0c7217cdde317cfec" # Amazon Linux 2 in us-east-1
  instance_type = "t2.micro"

  tags = {
    Name        = "PipeCD Demo EC2"
    ManagedBy   = "OpenTofu-GitOps"
    Environment = "demo"
  }
}

# ============================================
# OUTPUTS
# ============================================
output "instance_id" {
  value       = aws_instance.demo.id
  description = "EC2 instance ID"
}

output "instance_public_ip" {
  value       = aws_instance.demo.public_ip
  description = "Public IP of the EC2 instance"
}
