

# Default VPC
resource "aws_default_vpc" "default" {}

# Upload your key to AWS
resource "aws_key_pair" "terrakey" {
  key_name   = "terrakey"
  public_key = file("/Users/macbookpro/.ssh/terrakey.pub")
}

# Security group
resource "aws_security_group" "foodexpress_sg" {
  name        = "foodexpress-sg"
  description = "Allow SSH and app traffic"
  vpc_id      = aws_default_vpc.default.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# EC2 instance
resource "aws_instance" "foodexpress_ec2" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.terrakey.key_name
  vpc_security_group_ids = [aws_security_group.foodexpress_sg.id]

  tags = {
    Name = "FoodExpress-Server"
  }
}