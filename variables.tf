variable "aws_region" {
  description = "AWS region to deploy the resources"
  type        = string
  default     = "me-central-1"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "m5.large"
}

variable "kraft_instance_count" {
  description = "Number of KRaft instances"
  type        = number
  default     = 3
}

variable "broker_instance_count" {
  description = "Number of broker instances"
  type        = number
  default     = 6
}

