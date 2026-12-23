provider "aws" {
 region = "us-east-1"
}
# ==========================================
# SECURITY GROUP
# ==========================================
resource "aws_security_group" "mi-sg-rds" {
 name        = "mi-security-group-rds"
 description = "Security Group PostgreSQL"
 vpc_id      = "vpc-0fbc4e64c8b944d42"
 tags = {
   Name = "SG-RDS"
 }
}
# Permitir conexiones PostgreSQL desde la VPC
resource "aws_vpc_security_group_ingress_rule" "postgresql" {
 security_group_id = aws_security_group.mi-sg-rds.id
 cidr_ipv4   = "172.31.0.0/16"
 from_port   = 5432
 to_port     = 5432
 ip_protocol = "tcp"
}
# ==========================================
# DB SUBNET GROUP
# ==========================================
resource "aws_db_subnet_group" "mi-subnet-group" {
 name = "mi-subnet-group-rds"
 subnet_ids = [
   "subnet-0c6f05559c22a2045",
   "subnet-06c6a8e672646a9ec",
   "subnet-094da8719fb5bc185",
   "subnet-0d45ce00ae404eda2",
   "subnet-0522af05c7948d4e5",
   "subnet-09c5221e371202e7b",
   
 ]
 tags = {
   Name = "Mi-Subnet-Group-RDS"
 }
}
# ==========================================
# RDS MULTI-AZ CLUSTER
# ==========================================
resource "aws_rds_cluster" "mi-cluster" {
 cluster_identifier = "mi-cluster-postgresql"
 engine         = "postgres"
 engine_version = "16"
 db_cluster_instance_class = "db.c6gd.medium"
 # Almacenamiento
 allocated_storage = 100
 storage_type      = "io1"
 iops              = 1000
 # Base de datos
 database_name   = "midatabase"
 master_username = "postgres"
 master_password = "postgres"
 port = 5432
 # Zonas de disponibilidad
 availability_zones = [
   "us-east-1a",
   "us-east-1b",
   "us-east-1c"
 ]
 # Configuracion de red
 db_subnet_group_name = aws_db_subnet_group.mi-subnet-group.name
 vpc_security_group_ids = [
aws_security_group.mi-sg-rds.id
 ]
 publicly_accessible = false
 # Backups y seguridad
 backup_retention_period = 1
 storage_encrypted       = true
 # Facilitar la eliminacion en el taller
 skip_final_snapshot = true
 deletion_protection = false
 tags = {
   Name = "Mi-Cluster-PostgreSQL"
 }
 
}

resource "aws_db_cluster_snapshot" "mi-bakup"{
  db_cluster_identifier = aws_rds_cluster.mi-cluster.id
  db_cluster_snapshot_identifier = "mi-snapshot-22112026"
}