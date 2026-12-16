variable "scheduler_role_name" {
  description = "Name of the IAM role shared by the schedulers, it must be known at plan time"
  type        = string
  default     = "shared-scheduler-role"
}
