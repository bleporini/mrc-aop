resource "aws_vpc" "confluent_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "confluent-vpc-poc-art"
  }
}

resource "aws_subnet" "confluent_public_subnet" {
  vpc_id                  = aws_vpc.confluent_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "confluent-public-subnet"
  }
}

resource "aws_subnet" "confluent_private_subnet" {
  vpc_id                  = aws_vpc.confluent_vpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = false

  tags = {
    Name = "confluent-private-subnet"
  }
}

resource "aws_internet_gateway" "confluent_igw" {
  vpc_id = aws_vpc.confluent_vpc.id

  tags = {
    Name = "confluent-igw"
  }
}

resource "aws_route_table" "confluent_public_rt" {
  vpc_id = aws_vpc.confluent_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.confluent_igw.id
  }

  tags = {
    Name = "confluent-public-rt"
  }
}

resource "aws_route_table_association" "confluent_public_rta" {
  subnet_id      = aws_subnet.confluent_public_subnet.id
  route_table_id = aws_route_table.confluent_public_rt.id
}

resource "aws_eip" "nat_eip" {
  domain = "vpc"
}

resource "aws_nat_gateway" "confluent_nat" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.confluent_public_subnet.id
}

resource "aws_route_table" "confluent_private_rt" {
  vpc_id = aws_vpc.confluent_vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.confluent_nat.id
  }

  tags = { Name = "confluent-private-rt" }
}

resource "aws_route_table_association" "confluent_private_rta" {
  subnet_id      = aws_subnet.confluent_private_subnet.id
  route_table_id = aws_route_table.confluent_private_rt.id
}


resource "aws_security_group" "bastion_sg" {
  name        = "bastion-sg"
  description = "Allow SSH from anywhere"
  vpc_id      = aws_vpc.confluent_vpc.id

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
    Name = "bastion-sg"
  }
}

resource "aws_security_group" "confluent_sg" {
  name        = "confluent-sg"
  description = "Allow Confluent traffic"
  vpc_id      = aws_vpc.confluent_vpc.id

  ingress {
    from_port = 1
    to_port   = 65535
    protocol  = "tcp"
    self      = true
    security_groups = [aws_security_group.bastion_sg.id]
  }

  /*ingress {
    from_port = 2888
    to_port   = 2888
    protocol  = "tcp"
    self      = true
  }

  ingress {
    from_port = 3888
    to_port   = 3888
    protocol  = "tcp"
    self      = true
  }

  ingress {
    from_port = 8090
    to_port   = 8090
    protocol  = "tcp"
    self      = true
    security_groups = [aws_security_group.c3_sg.id]

  }

  ingress {
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion_sg.id]
  }
*/
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "confluent-sg"
  }
}

/*
resource "aws_security_group" "c3_sg" {
  name        = "c3-sg"
  description = "Allow C3 traffic"
  vpc_id      = aws_vpc.confluent_vpc.id

  ingress {
    from_port   = 9021
    to_port     = 9021
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port = 9090
    to_port   = 9090
    protocol  = "tcp"
    self      = true
  }

  ingress {
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "c3-sg"
  }
}
*/
