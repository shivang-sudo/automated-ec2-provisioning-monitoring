
variable "aws_region" {
  description = "AWS region for project resources"
  type        = string
  default     = "us-east-2"
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "automated-ec2-monitoring"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}


variable "notification_email" {
  description = "Email address for CloudWatch alarm notifications"
  type        = string
}
