# resource "aws_security_group" "ecs_sg" {
#   name        = "${var.app_name}-sg"
#   description = "Allow HTTP traffic"
#   vpc_id      = aws_vpc.main.id

#   ingress {
#     from_port   = 8000
#     to_port     = 8000
#     protocol    = "tcp"
#     cidr_blocks = ["0.0.0.0/0"]
#   }

#   egress {
#     from_port   = 0
#     to_port     = 0
#     protocol    = "-1"
#     cidr_blocks = ["0.0.0.0/0"]
#   }
# }

# ---------------------------------------------------
# Security Groups (us-east-1)
# ---------------------------------------------------
resource "aws_security_group" "use1_ecs_sg" {
  provider    = aws.use1
  name        = "${var.app_name}-use1-sg"
  description = "Allow HTTP (8000) traffic"
  vpc_id      = aws_vpc.use1_vpc.id

  ingress {
    from_port   = 8000
    to_port     = 8000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow inbound HTTP"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound"
  }

  tags = {
    Name = "${var.app_name}-use1-sg"
  }
}

# ---------------------------------------------------
# Security Groups (us-east-2)
# ---------------------------------------------------
resource "aws_security_group" "use2_ecs_sg" {
  provider    = aws.use2
  name        = "${var.app_name}-use2-sg"
  description = "Allow HTTP (8000) traffic"
  vpc_id      = aws_vpc.use2_vpc.id

  ingress {
    from_port   = 8000
    to_port     = 8000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow inbound HTTP"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound"
  }

  tags = {
    Name = "${var.app_name}-use2-sg"
  }
}
