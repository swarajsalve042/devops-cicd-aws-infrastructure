variable "aws_region" {
  description = "AWS region containing the existing ECR repository."
  type        = string
  default     = "ap-south-1"
}

variable "image_uri" {
  description = "Existing image URI in ECR, including tag."
  type        = string
  default     = "079131597175.dkr.ecr.ap-south-1.amazonaws.com/nodejs-app:latest"
}

variable "ecr_repository_arn" {
  description = "ARN of the existing ECR repository that contains the application image."
  type        = string
  default     = "arn:aws:ecr:ap-south-1:079131597175:repository/nodejs-app"
}

variable "enable_ec2" {
  description = "Must be true, together with the explicit cost approval string, to create billable AWS resources."
  type        = bool
  default     = false
}

variable "cost_approval" {
  description = "Set exactly to I_UNDERSTAND_AWS_CHARGES only after reviewing current AWS prices."
  type        = string
  default     = ""
}

variable "instance_type" {
  description = "EC2 instance type. Check current regional pricing before enabling deployment."
  type        = string
  default     = "t3.micro"
}

variable "http_ingress_cidr" {
  description = "CIDR allowed to access the demo over HTTP. Restrict this to your own public IP/32 where possible."
  type        = string
  default     = "127.0.0.1/32"
}

variable "container_port" {
  description = "Port exposed by the Node.js container."
  type        = number
  default     = 3000
}
