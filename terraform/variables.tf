variable "project_name" {
  description = "Base name used for tagging and resource naming."
  type        = string
  default     = "portfolio"
}

variable "environment" {
  description = "Deployment environment (dev, staging, prod)."
  type        = string
}

variable "aws_region" {
  description = "AWS region for all resources."
  type        = string
  default     = "us-east-1"
}

variable "domain_name" {
  description = "FQDN served by the Application Load Balancer."
  type        = string
}

variable "hosted_zone_id" {
  description = "Route 53 hosted zone ID that matches domain_name."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR for the VPC."
  type        = string
  default     = "10.20.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets (ALB)."
  type        = list(string)
  default     = ["10.20.0.0/24", "10.20.1.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets (ECS)."
  type        = list(string)
  default     = ["10.20.10.0/24", "10.20.11.0/24"]
}

variable "instance_type" {
  description = "Burstable instance type for ECS capacity."
  type        = string
  default     = "t3.small"
}

variable "desired_capacity" {
  description = "Desired number of ECS instances."
  type        = number
  default     = 2
}

variable "min_capacity" {
  description = "Minimum number of ECS instances."
  type        = number
  default     = 1
}

variable "max_capacity" {
  description = "Maximum number of ECS instances."
  type        = number
  default     = 4
}

variable "service_desired_count" {
  description = "Number of ECS tasks to run."
  type        = number
  default     = 2
}

variable "container_port" {
  description = "Port that the container listens on."
  type        = number
  default     = 80
}

variable "container_cpu" {
  description = "CPU units for task definition."
  type        = number
  default     = 256
}

variable "container_memory" {
  description = "Memory in MiB for task definition."
  type        = number
  default     = 512
}

variable "container_image_tag" {
  description = "Image tag to deploy from ECR."
  type        = string
  default     = "latest"
}

variable "tags" {
  description = "Additional resource tags."
  type        = map(string)
  default     = {}
}
