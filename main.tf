resource "aws_vpc" "myvpc" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "mysb1" {
  vpc_id     = aws_vpc.myvpc.id
  cidr_block = "10.0.0.0/24"
  availability_zone = "us-east-1a"
  map_public_ip_on_launch = true
}

resource "aws_subnet" "mysb2" {
  vpc_id     = aws_vpc.myvpc.id
  cidr_block = "10.0.1.0/24"
  availability_zone = "us-east-1b"
  map_public_ip_on_launch = true

}

resource "aws_internet_gateway" "mygw" {
  vpc_id = aws_vpc.myvpc.id
}

resource "aws_route_table" "myRT" {
vpc_id = aws_vpc.myvpc.id


route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.mygw.id
  }
}

resource "aws_route_table_association" "myrta1" {
  subnet_id      = aws_subnet.mysb1.id
  route_table_id = aws_route_table.myRT.id
}

resource "aws_route_table_association" "myrta2" {
  subnet_id      = aws_subnet.mysb2.id
  route_table_id = aws_route_table.myRT.id
}

resource "aws_security_group" "mysg" {
  name        = "mywebserver"
  description = "Allow TLS inbound traffic and all outbound traffic"
  vpc_id      = aws_vpc.myvpc.id

  tags = {
    Name = "securityg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_ssh_ipv4" {
  security_group_id = aws_security_group.mysg.id
  cidr_ipv4          = "0.0.0.0/0"
  from_port          = 22
  to_port             = 22
  ip_protocol        = "tcp"
}

# HTTP (80) - IPv4
resource "aws_vpc_security_group_ingress_rule" "allow_http_ipv4" {
  security_group_id = aws_security_group.mysg.id
  cidr_ipv4          = "0.0.0.0/0"
  from_port          = 80
  to_port             = 80
  ip_protocol        = "tcp"
}


resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4" {
  security_group_id = aws_security_group.mysg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv6" {
  security_group_id = aws_security_group.mysg.id
  cidr_ipv6         = "::/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}

resource "aws_s3_bucket" "mys3" {
  bucket = "mybucketforproject249143"
}

resource "aws_instance" "myinstance1" {
ami = "ami-0b6d9d3d33ba97d99"
instance_type = "t2.micro"
vpc_security_group_ids = [aws_security_group.mysg.id]
subnet_id = aws_subnet.mysb1.id
user_data_base64 = base64encode (file("userdata.sh"))
}

resource "aws_instance" "myinstance2" {
ami = "ami-0b6d9d3d33ba97d99"
instance_type = "t2.micro"
vpc_security_group_ids = [aws_security_group.mysg.id]
subnet_id = aws_subnet.mysb2.id
user_data_base64 = base64encode (file("userdata1.sh"))
}