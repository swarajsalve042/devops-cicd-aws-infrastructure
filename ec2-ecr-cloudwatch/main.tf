terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

locals {
  deployment_enabled = var.enable_ec2 && var.cost_approval == "I_UNDERSTAND_AWS_CHARGES"
  name_prefix        = "ecr-ec2-demo"
  common_tags = {
    Project     = "EC2-ECR-CloudWatch-Lab"
    ManagedBy   = "Terraform"
    Environment = "Learning"
  }
}

data "aws_vpc" "default" {
  count   = local.deployment_enabled ? 1 : 0
  default = true
}

data "aws_subnets" "default" {
  count = local.deployment_enabled ? 1 : 0
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default[0].id]
  }
}

data "aws_ami" "amazon_linux" {
  count       = local.deployment_enabled ? 1 : 0
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

resource "aws_security_group" "web" {
  count       = local.deployment_enabled ? 1 : 0
  name        = "${local.name_prefix}-web"
  description = "HTTP access to the demo app; no SSH ingress"
  vpc_id      = data.aws_vpc.default[0].id

  ingress {
    description = "HTTP demo endpoint"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [var.http_ingress_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = local.common_tags
}

resource "aws_iam_role" "ec2" {
  count = local.deployment_enabled ? 1 : 0
  name  = "${local.name_prefix}-instance-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action = "sts:AssumeRole"
    }]
  })

  tags = local.common_tags
}

resource "aws_iam_role_policy" "ecr_logs" {
  count = local.deployment_enabled ? 1 : 0
  name  = "${local.name_prefix}-ecr-logs"
  role  = aws_iam_role.ec2[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "GetECRAuthorizationToken"
        Effect   = "Allow"
        Action   = ["ecr:GetAuthorizationToken"]
        Resource = "*"
      },
      {
        Sid    = "PullFromSpecificECRRepository"
        Effect = "Allow"
        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage"
        ]
        Resource = var.ecr_repository_arn
      },
      {
        Sid    = "WriteApplicationLogs"
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "${aws_cloudwatch_log_group.app[0].arn}:*"
      }
    ]
  })
}

resource "aws_iam_instance_profile" "ec2" {
  count = local.deployment_enabled ? 1 : 0
  name  = "${local.name_prefix}-instance-profile"
  role  = aws_iam_role.ec2[0].name
  tags  = local.common_tags
}

resource "aws_cloudwatch_log_group" "app" {
  count             = local.deployment_enabled ? 1 : 0
  name              = "/ec2/${local.name_prefix}/application"
  retention_in_days = 7
  tags              = local.common_tags
}

resource "aws_instance" "app" {
  count                       = local.deployment_enabled ? 1 : 0
  ami                         = data.aws_ami.amazon_linux[0].id
  instance_type               = var.instance_type
  subnet_id                   = data.aws_subnets.default[0].ids[0]
  vpc_security_group_ids      = [aws_security_group.web[0].id]
  iam_instance_profile        = aws_iam_instance_profile.ec2[0].name
  associate_public_ip_address = true
  user_data_replace_on_change = true

  user_data = templatefile("${path.module}/user_data.sh.tftpl", {
    aws_region    = var.aws_region
    image_uri     = var.image_uri
    log_group     = aws_cloudwatch_log_group.app[0].name
    container_port = var.container_port
  })

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
    encrypted   = true
  }

  metadata_options {
    http_tokens = "required"
  }

  tags = merge(local.common_tags, { Name = "${local.name_prefix}-instance" })
}

resource "aws_cloudwatch_metric_alarm" "high_cpu" {
  count               = local.deployment_enabled ? 1 : 0
  alarm_name          = "${local.name_prefix}-high-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "EC2 average CPU exceeds 80 percent for two periods."
  dimensions          = { InstanceId = aws_instance.app[0].id }
  treat_missing_data  = "notBreaching"
  tags                = local.common_tags
}

resource "aws_cloudwatch_metric_alarm" "status_check" {
  count               = local.deployment_enabled ? 1 : 0
  alarm_name          = "${local.name_prefix}-status-check"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "StatusCheckFailed"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Maximum"
  threshold           = 0
  alarm_description   = "EC2 instance status check failed."
  dimensions          = { InstanceId = aws_instance.app[0].id }
  treat_missing_data  = "notBreaching"
  tags                = local.common_tags
}
