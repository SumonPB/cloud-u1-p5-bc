provider "aws" {
  region = "us-east-1" 
}
# Security Groups
# Security Group para las instancias EC2
resource "aws_security_group" "mi-sg-ec2" {
  name        = "mi-sg-ec2"
  description = "Security group para las instancias EC2"
  vpc_id      = "vpc-0d525517771575651"

  tags = {
    Name = "mi-sg-ec2"
  }
}
# Security Group para el ELB / Load Balancer
resource "aws_security_group" "mi-sg-elb" {
  name        = "mi-sg-elb"
  description = "Security group para el Load Balancer"
  vpc_id      = "vpc-0d525517771575651"

  tags = {
    Name = "mi-sg-elb"
  }
}
# Reglas de entrada y salida - mi-sg-ec2

# Entrada SSH (puerto 22)
resource "aws_vpc_security_group_ingress_rule" "ec2_ssh" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  description       = "Permitir SSH por puerto 22"
  cidr_ipv4         = "0.0.0.0/0" 
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}
# Entrada HTTP (puerto 80) vinculada al Security Group del ELB
resource "aws_vpc_security_group_ingress_rule" "ec2_http_desde_elb" {
  security_group_id          = aws_security_group.mi-sg-ec2.id
  description                = "Permitir HTTP puerto 80 solo desde el ELB"
  referenced_security_group_id = aws_security_group.mi-sg-elb.id
  from_port                  = 80
  to_port                    = 80
  ip_protocol                = "tcp"
}
# Salida a todo el tráfico
resource "aws_vpc_security_group_egress_rule" "ec2_all_traffic" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  description       = "Permitir todo el trafico de salida"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" 
}
# Reglas de entrada y salida - mi-sg-elb
# Entrada HTTP (puerto 80)
resource "aws_vpc_security_group_ingress_rule" "elb_http_in" {
  security_group_id = aws_security_group.mi-sg-elb.id
  description       = "Permitir entrada HTTP puerto 80"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}
# Salida HTTP (puerto 80)
resource "aws_vpc_security_group_egress_rule" "elb_http_out" {
  security_group_id = aws_security_group.mi-sg-elb.id
  description       = "Permitir salida HTTP puerto 80"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

# Instancias EC2 asociadas a mi-sg-ec2
resource "aws_instance" "instancias_ec2" {
  count                  = 3
  ami                    = "ami-00f43ee0e98d52529"
  instance_type          = "t2.micro"
  key_name               = "mi-primera-llaves-bc"
  vpc_security_group_ids = [aws_security_group.mi-sg-ec2.id]
  tags = {
    Name = "instancia-ec2-${count.index + 1}"
  }
}