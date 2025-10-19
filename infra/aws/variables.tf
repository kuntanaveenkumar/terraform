variable "aws_region1" {
  default = "us-east-1"
}

variable "aws_region2" {
  default = "us-east-2"
}

variable "app_name" {
  default = "fastapi-app"
}

variable "image_tag" {
  description = "Docker image tag to deploy"
  type        = string
}
