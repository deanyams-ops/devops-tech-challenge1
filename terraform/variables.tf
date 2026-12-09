variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-2"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "devops-challenge"
}

variable "vpc_cidr" {
  description = "VPC network range"
  type        = string
  default     = "10.0.0.0/16"
}
