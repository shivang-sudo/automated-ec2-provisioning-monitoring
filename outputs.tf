
# Networking Outputs
output "vpc_id" {
  description = "VPC ID"
  value       = module.networking.vpc_id
}

output "public_subnet_id" {
  description = "Public subnet ID"
  value       = module.networking.public_subnet_id
}

output "security_group_id" {
  description = "Security group ID"
  value       = module.networking.security_group_id
}

# EC2 Outputs
output "instance_id" {
  description = "EC2 instance ID"
  value       = module.ec2.instance_id
}

output "instance_public_ip" {
  description = "EC2 public IP address"
  value       = module.ec2.instance_public_ip
}

output "instance_public_dns" {
  description = "EC2 public DNS"
  value       = module.ec2.instance_public_dns
}

output "instance_private_ip" {
  description = "EC2 private IP address"
  value       = module.ec2.instance_private_ip
}

output "iam_role_name" {
  description = "EC2 IAM role name"
  value       = module.ec2.iam_role_name
}

# Monitoring Outputs
output "sns_topic_arn" {
  description = "SNS notification topic ARN"
  value       = module.monitoring.sns_topic_arn
}

output "cloudwatch_dashboard_name" {
  description = "CloudWatch dashboard name"
  value       = module.monitoring.cloudwatch_dashboard_name
}

output "cpu_alarm_name" {
  description = "CPU alarm name"
  value       = module.monitoring.cpu_alarm_name
}

output "status_check_alarm_name" {
  description = "Status check alarm name"
  value       = module.monitoring.status_check_alarm_name
}

output "disk_alarm_name" {
  description = "Disk alarm name"
  value       = module.monitoring.disk_alarm_name
}
