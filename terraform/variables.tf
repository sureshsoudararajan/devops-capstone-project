variable "aws_region" {
  description = "AWS region for capstone infrastructure"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Capstone project name"
  type        = string
  default     = "devops-capstone"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}

variable "admin_ip_cidr" {
  description = "Public IPv4 CIDR allowed to access SSH"
  type        = list(string)

  validation {
    condition = alltrue([
      for cidr in var.admin_ip_cidr :
      can(cidrnetmask(cidr))
    ])
    error_message = "Every admin_ip_cidr entry must be a valid IPv4 CIDR."
  }
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}