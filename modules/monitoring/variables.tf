variable "project_name" {
  description = "Project name"
  type        = string
}

variable "instance_id" {
  description = "EC2 instance ID to monitor"
  type        = string
}

variable "notification_email" {
  description = "Email address for CloudWatch alarm notifications"
  type        = string
}

variable "aws_region" {
  description = "AWS region for CloudWatch monitoring"
  type        = string
}
