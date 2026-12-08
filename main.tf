provider "aws" {
  region = var.region
}

//SG para ec2 
resource "aws_security_group" "mi-sg-ec2" {
  name        = "mi-security-group-terraform-kc2"
  description = "SG para instancias"
  vpc_id      = "vpc-0e8eef941e0d368ae"
}

//SG para ELB 
resource "aws_security_group" "mi-sg-elb" {
  name        = "mi-security-group-terraform-elb"
  description = "SG para elb"
  vpc_id      = "vpc-0e8eef941e0d368ae"
}

//REGLAS PARA EL SG DEL BALANCEADOR
//Entrada HTTP desde cualquier IP
resource "aws_vpc_security_group_ingress_rule" "elb_http" {
  security_group_id = aws_security_group.mi-sg-elb.id
  description       = "sg del balanceador"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

//Salida todo el trafico
resource "aws_vpc_security_group_egress_rule" "elb_salida_todo" {
  security_group_id = aws_security_group.mi-sg-elb.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

//REGLAS PARA EL SG DE LAS INSTANCIAS EC2
//Entrada HTTP solo desde el SG del balanceador
resource "aws_vpc_security_group_ingress_rule" "ec2_http_desde_elb" {
  security_group_id            = aws_security_group.mi-sg-ec2.id
  referenced_security_group_id = aws_security_group.mi-sg-elb.id
  from_port                    = 80
  ip_protocol                  = "tcp"
  to_port                      = 80
}

//Entrada TCP personalizado puerto 0 desde cualquier IP
resource "aws_vpc_security_group_ingress_rule" "ec2_tcp_0" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 0
  ip_protocol       = "tcp"
  to_port           = 0
}

//Salida todo el trafico
resource "aws_vpc_security_group_egress_rule" "ec2_salida_todo" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

//INSTANCIAS EC2 CON EL SG DE INSTANCIAS
resource "aws_instance" "mis_instancias-kc-para-elb" {
  count                  = var.cantidad_instancias
  ami                    = var.ami_id
  instance_type          = var.tipo_instancia
  key_name               = var.nombre_llave
  vpc_security_group_ids = [aws_security_group.mi-sg-ec2.id]

  tags = {
    Name = "instancia-ec2-${count.index + 1}"
  }
}