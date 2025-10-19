# resource "aws_ecs_cluster" "ecs" {
#   name = "${var.app_name}-cluster"
# }

# resource "aws_iam_role" "ecs_task_execution_role" {
#   name = "${var.app_name}-task-execution-role"
#   assume_role_policy = jsonencode({
#     Version = "2012-10-17"
#     Statement = [{
#       Action    = "sts:AssumeRole"
#       Effect    = "Allow"
#       Principal = { Service = "ecs-tasks.amazonaws.com" }
#     }]
#   })

# }


# resource "aws_iam_role_policy_attachment" "ecs_task_execution_role_policy" {
#   role       = aws_iam_role.ecs_task_execution_role.name
#   policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
# }

# resource "aws_lb" "lb" {
#   name               = "${var.app_name}-lb"
#   internal           = false
#   load_balancer_type = "application"
#   security_groups    = [aws_security_group.ecs_sg.id]
#   subnets            = aws_subnet.public[*].id
# }

# resource "aws_lb_target_group" "tg" {
#   name     = "${var.app_name}-tg"
#   port     = 8000
#   protocol = "HTTP"
#   vpc_id   = aws_vpc.main.id
#   target_type = "ip"
# }

# resource "aws_lb_listener" "http" {
#   load_balancer_arn = aws_lb.lb.arn
#   port              = 8000
#   protocol          = "HTTP"

#   default_action {
#     type             = "forward"
#     target_group_arn = aws_lb_target_group.tg.arn
#   }
# }

# resource "aws_ecs_task_definition" "task" {
#   family                   = var.app_name
#   network_mode             = "awsvpc"
#   requires_compatibilities = ["FARGATE"]
#   cpu                      = "256"
#   memory                   = "512"
#   execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn

#   container_definitions = jsonencode([
#     {
#       name      = var.app_name
#       image     = aws_ecr_repository.fastapi.repository_url
#       essential = true
#       portMappings = [{ containerPort = 8000, protocol = "tcp" }]
#     }
#   ])
# }

# resource "aws_ecs_service" "service" {
#   name            = "${var.app_name}-service"
#   cluster         = aws_ecs_cluster.ecs.id
#   task_definition = aws_ecs_task_definition.task.arn
#   desired_count   = 1
#   launch_type     = "FARGATE"
#   force_new_deployment = true

#   network_configuration {
#     subnets         = aws_subnet.public[*].id
#     security_groups = [aws_security_group.ecs_sg.id]
#     assign_public_ip = true
#   }

#   load_balancer {
#     target_group_arn = aws_lb_target_group.tg.arn
#     container_name   = var.app_name
#     container_port   = 8000
#   }
#   depends_on = [aws_lb_listener.http]
# }

# resource "aws_appautoscaling_target" "ecs_target" {
#   max_capacity       = 3
#   min_capacity       = 1
#   resource_id        = "service/${aws_ecs_cluster.ecs.name}/${aws_ecs_service.service.name}"
#   scalable_dimension = "ecs:service:DesiredCount"
#   service_namespace  = "ecs"
# }

# resource "aws_appautoscaling_policy" "cpu_policy" {
#   name               = "${var.app_name}-cpu-scaling"
#   policy_type        = "TargetTrackingScaling"
#   resource_id        = aws_appautoscaling_target.ecs_target.resource_id
#   scalable_dimension = aws_appautoscaling_target.ecs_target.scalable_dimension
#   service_namespace  = aws_appautoscaling_target.ecs_target.service_namespace

#   target_tracking_scaling_policy_configuration {
#     target_value       = 50.0
#     predefined_metric_specification {
#       predefined_metric_type = "ECSServiceAverageCPUUtilization"
#     }
#     scale_in_cooldown  = 60
#     scale_out_cooldown = 60
#   }
# }

# ---------------------------------------------------
# ECS Cluster
# ---------------------------------------------------
resource "aws_ecs_cluster" "use1_ecs" {
  provider = aws.use1
  name     = "${var.app_name}-use1-cluster"
}

# ---------------------------------------------------
# IAM Role for ECS Task Execution
# ---------------------------------------------------
resource "aws_iam_role" "use1_ecs_task_execution_role" {
  provider = aws.use1
  name     = "${var.app_name}-use1-task-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = { Service = "ecs-tasks.amazonaws.com" }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "use1_ecs_task_execution_role_policy" {
  provider   = aws.use1
  role       = aws_iam_role.use1_ecs_task_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# ---------------------------------------------------
# Load Balancer
# ---------------------------------------------------
resource "aws_lb" "use1_lb" {
  provider           = aws.use1
  name               = "${var.app_name}-use1-lb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.use1_ecs_sg.id]
  subnets            = aws_subnet.use1_public[*].id

  tags = { Name = "${var.app_name}-use1-lb" }
}

# ---------------------------------------------------
# Target Group
# ---------------------------------------------------
resource "aws_lb_target_group" "use1_tg" {
  provider     = aws.use1
  name         = "${var.app_name}-use1-tg"
  port         = 8000
  protocol     = "HTTP"
  target_type  = "ip"
  vpc_id       = aws_vpc.use1_vpc.id

  health_check {
    path                = "/"
    healthy_threshold   = 3
    unhealthy_threshold = 2
    timeout             = 5
    interval            = 30
    matcher             = "200-299"
  }

  tags = { Name = "${var.app_name}-use1-tg" }
}

# ---------------------------------------------------
# Listener
# ---------------------------------------------------
resource "aws_lb_listener" "use1_http" {
  provider          = aws.use1
  load_balancer_arn = aws_lb.use1_lb.arn
  port              = 8000
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.use1_tg.arn
  }
}

# ---------------------------------------------------
# ECS Task Definition
# ---------------------------------------------------
resource "aws_ecs_task_definition" "use1_task" {
  provider                 = aws.use1
  family                   = "${var.app_name}-use1-task"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "256"
  memory                   = "512"
  execution_role_arn       = aws_iam_role.use1_ecs_task_execution_role.arn

  container_definitions = jsonencode([
    {
      name      = var.app_name
      image     = "${aws_ecr_repository.fastapi.repository_url}:${var.image_tag}"
      essential = true
      portMappings = [
        {
          containerPort = 8000  
          protocol      = "tcp"
        }
      ]
    }
  ])
}

# ---------------------------------------------------
# ECS Service
# ---------------------------------------------------
resource "aws_ecs_service" "use1_service" {
  provider           = aws.use1
  name               = "${var.app_name}-use1-service"
  cluster            = aws_ecs_cluster.use1_ecs.id
  task_definition    = aws_ecs_task_definition.use1_task.arn
  desired_count      = 1
  launch_type        = "FARGATE"
  force_new_deployment = true

  network_configuration {
    subnets         = aws_subnet.use1_public[*].id
    security_groups = [aws_security_group.use1_ecs_sg.id]
    assign_public_ip = true
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.use1_tg.arn
    container_name   = var.app_name
    container_port   = 8000
  }

  depends_on = [aws_lb_listener.use1_http]
}

# ---------------------------------------------------
# Auto Scaling
# ---------------------------------------------------
resource "aws_appautoscaling_target" "use1_ecs_target" {
  provider          = aws.use1
  max_capacity       = 3
  min_capacity       = 1
  resource_id        = "service/${aws_ecs_cluster.use1_ecs.name}/${aws_ecs_service.use1_service.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"
}

resource "aws_appautoscaling_policy" "use1_cpu_policy" {
  provider           = aws.use1
  name               = "${var.app_name}-use1-cpu-scaling"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.use1_ecs_target.resource_id
  scalable_dimension = aws_appautoscaling_target.use1_ecs_target.scalable_dimension
  service_namespace  = aws_appautoscaling_target.use1_ecs_target.service_namespace

  target_tracking_scaling_policy_configuration {
    target_value       = 50.0
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
    scale_in_cooldown  = 60
    scale_out_cooldown = 60
  }
}
