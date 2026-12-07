variable "region" {
  description = "AWS region"
  type        = string
  default     = "eu-west-3"
}

variable "project" {
  description = "Project name"
  type        = string
  default     = "aws-devops-platform"
}

variable "availability_zones" {
  description = "Availability zones for the subnets"
  type        = string
  default     = "eu-west-3a"
}

variable "vpc_cidr" {
  description = "IP range for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "IP range for the public subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  description = "IP range for the private subnet"
  type        = string
  default     = "10.0.11.0/24"
}

variable "my_ip_cidr" {
  description = "Your public IP in CIDR form (x.x.x.x/32), allowed to SSH into the web server"
  type        = string
}

variable "ssh_public_key_path" {
  description = "Path to the SSH public key file"
  type        = string
  default     = "~/.ssh/aws-devops-platform.pub"
}

variable "instance_type" {
  description = "EC2 instance type for each server"
  type        = map(string)
  default = {
    web     = "t3.small"
    db      = "t3.micro"
    elastic = "m7i-flex.large"
  }
}
