data "aws_availability_zones" "primary" {
    provider = aws.primary
    state = "available"
  
}
data "aws_availability_zones" "secondary" {
    provider = aws.secondary
    state = "available"
  
}
data "aws_ami" "primary_ami" {
  provider    = aws.primary
  most_recent = true
  owners      = ["137112412989"] # Amazon Linux

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}
