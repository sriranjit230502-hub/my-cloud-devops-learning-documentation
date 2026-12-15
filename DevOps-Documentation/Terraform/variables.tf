
variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "main_subnet_cidr" {
  description = "CIDR block for the main subnet"
  type        = string
}

variable "secondary_subnet_cidr" {
  description = "CIDR block for the secondary subnet"
  type        = string
}

variable "main_availability_zone" {
  description = "Availability zone for the main subnet"
  type        = string
}

variable "secondary_availability_zone" {
  description = "Availability zone for the secondary subnet"
  type        = string
}

variable "container_image" {
  description = "Container image to run in the ECS task"
  type        = string
}

variable "container_port" {
  description = "Port the container listens on"
  type        = number
}

variable "task_cpu" {
  description = "Fargate task CPU units"
  type        = string
}

variable "task_memory" {
  description = "Fargate task memory (MiB)"
  type        = string
}

variable "desired_count" {
  description = "Number of ECS tasks to run"
  type        = number
}
