resource "aws_vpc" "primary_vpc" {
    cidr_block = var.primary_cidr_block
    provider = aws.primary
    enable_dns_hostnames = true
    enable_dns_support = true
  
  tags ={
    Name = "Primary-vpc-${var.primary}"
}
}

resource "aws_vpc" "secondary_vpc" {
    cidr_block = var.secondary_cidr_block
    provider = aws.secondary
    enable_dns_hostnames = true
    enable_dns_support = true
  
  tags ={
    Name = "Secondary-vpc-${var.secondary}"
}
}

resource "aws_subnet" "primary_subnet" {
    provider = aws.primary
    vpc_id = aws_vpc.primary_vpc.id
    cidr_block = var.primary_subnet_cidr
    availability_zone = data.aws_availability_zones.primary.names[0]
    map_public_ip_on_launch = true

    tags = {
     Name = "Primary-subnet-${var.primary}"

    }
}


resource "aws_subnet" "secondary_subnet" {
    provider = aws.secondary
    vpc_id = aws_vpc.primary_vpc.id
    cidr_block = var.secondary_subnet_cidr
    availability_zone = data.aws_availability_zones.secondary.names[0]


    map_public_ip_on_launch = true
    
    tags = {
     Name = "Secondary-subnet-${var.secondary}"
     Environment = "Demo"
    }

}


resource "aws_internet_gateway" "primary_igw" {
  provider = aws.primary
  vpc_id = aws_vpc.primary_vpc.id

  tags = {
    Name = "Primary-IGW-${var.primary}"
    Environment = "Demo"
  }

}

resource "aws_internet_gateway" "secondary_igw" {
  provider = aws.secondary
  vpc_id = aws_vpc.secondary_vpc.id
  tags = {
    Name = "Secondary-IGW-${var.secondary}"
    Environment = "Demo"
  }

}

resource "aws_route_table" "primar_rt" {
  provider = aws.primary
  vpc_id = aws_vpc.primary_vpc.id
 
 route {
 cidr_block = "0.0.0.0/0"
 gateway_id = aws_internet_gateway.primary_igw.id
}
    tags = {
    Name = "Primary-rt"
    Environment = "Demo"
  }
}

resource "aws_route_table" "secondary_rt" {
  provider = aws.secondary
 vpc_id  = aws_vpc.secondary_vpc.id

route {
 cidr_block = "0.0.0.0/0"
 gateway_id = aws_internet_gateway.secondary_igw.id
}

    tags = {
    Name = "Secondary-rt"
    Environment = "Demo"
  }
}


resource "aws_route_table_association" "primary_rta" {
  provider = aws.primary
  subnet_id      = aws_subnet.primary_subnet.id
  route_table_id =  aws_route_table.primar_rt.id
}


resource "aws_route_table_association" "secondary_rta" {
  provider = aws.secondary
  subnet_id      = aws_subnet.secondary_subnet.id
  route_table_id =  aws_route_table.secondary_rt.id
}

resource "aws_vpc_peering_connection" "pri_to_sec" {
  provider    = aws.primary
  vpc_id      = aws_vpc.primary_vpc.id
  peer_vpc_id = aws_vpc.secondary_vpc.id
  peer_region = var.secondary
  auto_accept = false

  tags = {
    Name        = "Pri_to_sec_peer"
    Environment = "Demo"
    Side        = "Requester"
  }
}

resource "aws_vpc_peering_connection_accepter" "secondary_accept" {
  provider                  = aws.secondary
  vpc_peering_connection_id = aws_vpc_peering_connection.pri_to_sec.id
  auto_accept               = true

  tags = {
    Name        = "sec_to_pri_peer"
    Environment = "Demo"
    Side        = "Accepter"
  }
}



resource "aws_route" "pri_to_sec" {
  provider                  = aws.primary
  route_table_id            = aws_route_table.primar_rt.id
  destination_cidr_block   = var.secondary_cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.pri_to_sec.id

  depends_on = [
    aws_vpc_peering_connection_accepter.secondary_accept
  ]
}
resource "aws_route" "sec_to_pri" {
  provider                  = aws.secondary
  route_table_id            = aws_route_table.secondary_rt.id
  destination_cidr_block   = var.primary_cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.pri_to_sec.id

  depends_on = [
    aws_vpc_peering_connection_accepter.secondary_accept
  ]
}


resource "aws_security_group" "pri_sg" {
  provider    = aws.primary
  name        = "pri-vpc-sg"
  description = "security group for primary vpc instance"
  vpc_id      = aws_vpc.primary_vpc.id

  # SSH access
  ingress {
    description = "SSH from anywhere"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTP access (if hosting website)
  ingress {
    description = "HTTP from internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # ICMP from secondary VPC
  ingress {
    description = "ICMP from secondary VPC"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # All TCP from secondary VPC
  ingress {
    description = "All TCP from secondary VPC"
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    cidr_blocks = [var.secondary_cidr_block]

  }

  # Allow all outbound traffic
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "Primary-vpc-sg"
    Environment = "Demo"
  }
}

resource "aws_security_group" "sec_sg" {
  provider    = aws.secondary
  name        = "sec-vpc-sg"
  description = "security group for secondary vpc instance"
  vpc_id      = aws_vpc.secondary_vpc.id

  # SSH access
  ingress {
    description = "SSH from anywhere"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTP access (REQUIRED for website)
  ingress {
    description = "HTTP from internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # ICMP (ping)
  ingress {
    description = "ICMP from anywhere"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Internal traffic from primary VPC
  ingress {
    description = "All TCP from primary VPC"
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"

    cidr_blocks = [var.primary_cidr_block]
  }

  # Outbound traffic
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "Secondary-vpc-sg"
    Environment = "Demo"
  }
}

resource "aws_instance" "pri_instance" {
  provider = aws.primary
  ami = "ami-01ca13db604661046"
  instance_type = var.instance_type
  subnet_id = aws_subnet.primary_subnet.id
  vpc_security_group_ids = [ aws_security_group.pri_sg.id ]
  key_name = var.primary_key_name

  user_data = local.primary_user_data

  tags = {
   Name = "Primary-vpc-instnce"
   Environment = "Demo"
   Region = var.primary 
  }
  depends_on = [ aws_vpc_peering_connection_accepter.secondary_accept ]
}

resource "aws_instance" "sec_instance" {
  provider = aws.secondary
  ami = "ami-01ca13db604661046"
  instance_type = var.instance_type
  subnet_id = aws_subnet.secondary_subnet.id
  vpc_security_group_ids = [ aws_security_group.sec_sg.id ]
  key_name = var.secondary_key_name

  user_data = local.secondary_user_data

  tags = {
   Name = "Secondary-vpc-instnce"
   Environment = "Demo"
   Region = var.secondary 
  }
  depends_on = [ aws_vpc_peering_connection_accepter.secondary_accept ]
}