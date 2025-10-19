resource "aws_ecr_repository" "fastapi" {
  name = var.app_name
}

output "ecr_url" {
  value = aws_ecr_repository.fastapi.repository_url
}
