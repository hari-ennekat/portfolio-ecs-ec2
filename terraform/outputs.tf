output "alb_dns_name" {
  description = "Public DNS name for the ALB."
  value       = aws_lb.public.dns_name
}

output "alb_arn" {
  description = "ARN of the ALB."
  value       = aws_lb.public.arn
}

output "service_url" {
  description = "Friendly HTTPS URL."
  value       = "https://${var.domain_name}"
}

output "ecr_repository_url" {
  description = "ECR repository URI for the portfolio image."
  value       = aws_ecr_repository.app.repository_url
}
