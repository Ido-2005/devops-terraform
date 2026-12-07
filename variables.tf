variable "aws_region" {
  description = "AWS region for infrastructure deployment"
  type        = string
  default     = "eu-north-1"
}

variable "instance_type" {
  description = "EC2 instance type for the builder server"
  type        = string
  default     = "m7i-flex.large"
}

variable "instance_name" {
  description = "Name of the EC2 builder instance"
  type        = string
  default     = "builder"
}

variable "vpc_id" {
  description = "Existing AWS VPC ID"
  type        = string
  default     = "vpc-0ad02994a10f8ec7b"
}

variable "subnet_id" {
  description = "Existing subnet for the builder instance"
  type        = string
  default     = "subnet-014f271d0fd1ee085"
}

variable "allowed_ip" {
  description = "Allowed public IP address in CIDR notation"
  type        = string
}