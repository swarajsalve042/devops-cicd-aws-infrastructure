output "deployment_enabled" {
  description = "Whether the explicit opt-in gate enabled infrastructure creation."
  value       = local.deployment_enabled
}

output "instance_id" {
  description = "EC2 instance ID; null when deployment is disabled."
  value       = try(aws_instance.app[0].id, null)
}

output "application_url" {
  description = "HTTP URL; null when deployment is disabled."
  value       = try("http://${aws_instance.app[0].public_dns}", null)
}

output "cloudwatch_log_group" {
  description = "Application log group; null when deployment is disabled."
  value       = try(aws_cloudwatch_log_group.app[0].name, null)
}

output "cloudwatch_alarms" {
  description = "Names of the EC2 monitoring alarms."
  value = local.deployment_enabled ? [
    aws_cloudwatch_metric_alarm.high_cpu[0].alarm_name,
    aws_cloudwatch_metric_alarm.status_check[0].alarm_name
  ] : []
}
