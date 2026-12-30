output "sns_topic_arn" {
  description = "SNS topic ARN for alarm notifications"
  value       = aws_sns_topic.alerts.arn
}

output "cloudwatch_dashboard_name" {
  description = "CloudWatch dashboard name"
  value       = aws_cloudwatch_dashboard.main.dashboard_name
}

output "cpu_alarm_name" {
  description = "High CPU alarm name"
  value       = aws_cloudwatch_metric_alarm.high_cpu.alarm_name
}

output "status_check_alarm_name" {
  description = "EC2 status check alarm name"
  value       = aws_cloudwatch_metric_alarm.status_check.alarm_name
}

output "disk_alarm_name" {
  description = "High disk utilization alarm name"
  value       = aws_cloudwatch_metric_alarm.high_disk.alarm_name
}
