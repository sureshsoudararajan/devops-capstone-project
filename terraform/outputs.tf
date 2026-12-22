output "aws_region" {
  description = "AWS deployment region"
  value       = var.aws_region
}

output "project_name" {
  description = "Project name"
  value       = var.project_name
}

output "storage_bucket_name" {
  description = "Project storage bucket"
  value       = aws_s3_bucket.project_storage.bucket
}

output "vpc_id" {
  description = "ID of the capstone VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_id" {
  description = "ID of the public subnet"
  value       = aws_subnet.public.id
}

output "private_subnet_id" {
  description = "ID of the private subnet"
  value       = aws_subnet.private.id
}

output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = aws_internet_gateway.main.id
}

output "public_route_table_id" {
  description = "ID of the public route table"
  value       = aws_route_table.public.id
}

output "private_route_table_id" {
  description = "ID of the private route table"
  value       = aws_route_table.private.id
}

output "app_security_group_id" {
  description = "Application Security Group ID"
  value       = aws_security_group.app.id
}

output "ec2_iam_role_arn" {
  description = "EC2 IAM Role ARN"
  value       = aws_iam_role.ec2_role.arn
}

output "ec2_instance_profile_name" {
  description = "EC2 IAM Instance Profile Name"
  value       = aws_iam_instance_profile.ec2_profile.name
}

output "ec2_instance_id" {
  description = "Application EC2 instance ID"
  value       = aws_instance.app_server.id
}

output "ec2_public_ip" {
  description = "Application EC2 public IPv4 address"
  value       = aws_instance.app_server.public_ip
}

output "ec2_private_ip" {
  description = "Application EC2 private IPv4 address"
  value       = aws_instance.app_server.private_ip
}

output "ec2_public_dns" {
  description = "Application EC2 public DNS"
  value       = aws_instance.app_server.public_dns
}

output "ubuntu_ami_id" {
  description = "Ubuntu AMI used by EC2"
  value       = data.aws_ami.ubuntu.id
}