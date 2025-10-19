output "ecs_service_url" {
  description = "Public URL of the FastAPI ECS service (us-east-1)"
  value       = "http://${aws_lb.use1_lb.dns_name}:8000"
}



# output "us_east_1_azs" {  
#   value = data.aws_availability_zones.use1_azs.names
# }

# output "us_east_2_azs" {
#   value = data.aws_availability_zones.use2_azs.names
# }