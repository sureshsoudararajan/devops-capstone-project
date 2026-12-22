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