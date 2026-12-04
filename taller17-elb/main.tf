#configuracion del proveedor (aws)

provider "aws" {
  region = "us-east-1" #region donde se desplegaran los recursos
}

#Crear Security group EC2 
  resource "aws_security_group" "mi-sg-ec2" {
    name        = "mi-sg-windows"
    description = "Security group para la instancia de Windows"
    vpc_id      = "vpc-0d525517771575651"
  }

//Crear SG para ELB
  resource "aws_security_group" "mi-sg-elb" {
    name        = "mi-sg-elb"
    description = "Security group para el Load Balancer"
    vpc_id      = "vpc-0d525517771575651"
  }
//TAREA CREAR LAS REGLAS DE ENTRADA Y SALIDA PARA EL SG DE EC2 Y EL SG DE ELB Y LAS INSTANCIAS Y AGREGAR LAS SG A LAS INSTANCIAS
//3 instancias


